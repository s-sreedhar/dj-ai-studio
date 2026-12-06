#!/usr/bin/env python3
"""
dj_prep.py - batch prep tracks for DJ sets and Logic Pro
Runs on macOS (Apple GPU), Windows/Linux (NVIDIA CUDA) or plain CPU.

For every audio file in an input folder it:
  1. Detects BPM, musical key and Camelot code (for harmonic mixing)
  2. Makes a Logic-ready WAV (24-bit, 48 kHz)
  3. Makes an MP3 at 320 kbps CBR
  4. Splits stems (vocals / drums / bass / other) with Demucs htdemucs_ft
     on the best available GPU, saved as 24-bit WAV
  5. Writes everything to a CSV you can sort by BPM / key

Usage (from the repo folder, with the venv active):
  python scripts/dj_prep.py                          # incoming/ -> output/
  python scripts/dj_prep.py ~/Music/Incoming -o "/Volumes/MyDrive/DJ Output"
  python scripts/dj_prep.py --no-stems               # fast: analysis + exports only
"""

import argparse
import csv
import os
import shutil
import subprocess
import sys
from pathlib import Path

AUDIO_EXT = {".mp3", ".wav", ".aiff", ".aif", ".flac", ".m4a", ".ogg"}

# Krumhansl-Schmuckler key profiles
MAJOR = [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88]
MINOR = [6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17]
NOTES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

# Camelot wheel
CAMELOT_MAJOR = {"B": "1B", "F#": "2B", "C#": "3B", "G#": "4B", "D#": "5B", "A#": "6B",
                 "F": "7B", "C": "8B", "G": "9B", "D": "10B", "A": "11B", "E": "12B"}
CAMELOT_MINOR = {"G#": "1A", "D#": "2A", "A#": "3A", "F": "4A", "C": "5A", "G": "6A",
                 "D": "7A", "A": "8A", "E": "9A", "B": "10A", "F#": "11A", "C#": "12A"}


def run(cmd, env=None):
    r = subprocess.run(cmd, capture_output=True, text=True, env=env)
    if r.returncode != 0:
        raise RuntimeError(f"{cmd[0]} failed:\n{r.stderr[-1500:]}")


def analyze(path):
    """Return (bpm, key_name, camelot)."""
    import numpy as np
    import librosa

    y, sr = librosa.load(str(path), sr=22050, mono=True, duration=240)
    tempo, _ = librosa.beat.beat_track(y=y, sr=sr)
    bpm = float(np.atleast_1d(tempo)[0])
    # fold into a DJ-friendly range (avoid half/double-time readings)
    while bpm < 70:
        bpm *= 2
    while bpm > 180:
        bpm /= 2

    y_harm = librosa.effects.harmonic(y)
    chroma = librosa.feature.chroma_cqt(y=y_harm, sr=sr).mean(axis=1)
    best = (-2.0, None, None)
    for i in range(12):
        for profile, mode in ((MAJOR, "maj"), (MINOR, "min")):
            score = np.corrcoef(chroma, np.roll(profile, i))[0, 1]
            if score > best[0]:
                best = (score, NOTES[i], mode)
    _, note, mode = best
    camelot = (CAMELOT_MAJOR if mode == "maj" else CAMELOT_MINOR)[note]
    key_name = f"{note} {'major' if mode == 'maj' else 'minor'}"
    return round(bpm, 1), key_name, camelot


def to_wav(src, dst):
    run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src),
         "-c:a", "pcm_s24le", "-ar", "48000", str(dst)])


def to_mp3(src, dst):
    run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src),
         "-codec:a", "libmp3lame", "-b:a", "320k", "-ar", "44100", str(dst)])


def split_stems(wav, out_dir):
    env = dict(os.environ, PYTORCH_ENABLE_MPS_FALLBACK="1")
    device = "cpu"
    try:
        import torch
        if torch.cuda.is_available():
            device = "cuda"
        elif torch.backends.mps.is_available():
            device = "mps"
    except Exception:
        pass
    tmp = out_dir / "_demucs_tmp"
    run([sys.executable, "-m", "demucs", "-n", "htdemucs_ft", "-d", device,
         "--int24", "-o", str(tmp), str(wav)], env=env)
    produced = tmp / "htdemucs_ft" / wav.stem
    stems = out_dir / "stems"
    stems.mkdir(exist_ok=True)
    for f in produced.glob("*.wav"):
        shutil.move(str(f), stems / f"{wav.stem} - {f.stem}.wav")
    shutil.rmtree(tmp, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description="Batch DJ prep for Logic Pro")
    repo = Path(__file__).resolve().parent.parent
    ap.add_argument("input", type=Path, nargs="?", default=repo / "incoming",
                    help="folder of tracks (default: the repo's incoming/ folder)")
    ap.add_argument("-o", "--output", type=Path, default=repo / "output",
                    help="output folder (default: the repo's output/ folder)")
    ap.add_argument("--no-stems", action="store_true", help="skip stem separation")
    args = ap.parse_args()

    if not shutil.which("ffmpeg"):
        sys.exit("ffmpeg not found. Run the setup script for your OS in setup/.")

    files = sorted(p for p in args.input.rglob("*") if p.suffix.lower() in AUDIO_EXT)
    if not files:
        sys.exit(f"No audio files found in {args.input} - drop some tracks in there first.")
    args.output.mkdir(parents=True, exist_ok=True)
    rows = []

    for n, src in enumerate(files, 1):
        print(f"[{n}/{len(files)}] {src.name}")
        try:
            bpm, key, cam = analyze(src)
            tag = f"{src.stem} [{cam} {bpm:g}bpm]"
            track_dir = args.output / tag
            track_dir.mkdir(exist_ok=True)
            wav = track_dir / f"{tag}.wav"
            to_wav(src, wav)
            to_mp3(src, track_dir / f"{tag}.mp3")
            if not args.no_stems:
                print("    splitting stems...")
                split_stems(wav, track_dir)
            rows.append([src.name, bpm, key, cam, str(track_dir)])
            print(f"    {bpm:g} BPM  {key}  ({cam})")
        except Exception as e:
            print(f"    ERROR: {e}")
            rows.append([src.name, "", "", "", f"ERROR: {e}"])

    csv_path = args.output / "tracklist.csv"
    with open(csv_path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["file", "bpm", "key", "camelot", "output"])
        w.writerows(sorted(rows, key=lambda r: (str(r[3]), str(r[1]))))
    print(f"\nDone. Track list: {csv_path}")


if __name__ == "__main__":
    main()
