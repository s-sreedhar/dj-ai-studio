# DJ AI Studio

Local, free AI toolkit for DJ work — create new sounds, split stems, tag BPM/key,
and export **WAV 24-bit** + **MP3 320 kbps** ready for **Logic Pro**.
Works on macOS (Apple Silicon), Windows (NVIDIA) and Linux. Everything runs offline
after the first model download.

| Tool | What it does | Where |
|---|---|---|
| **ACE-Step 1.5** | Generates new music / loops / intros from a text prompt (MIT licence, commercial use OK) | `tools/ACE-Step-1.5` (installed by setup) |
| **Demucs htdemucs_ft** | Splits any track into vocals / drums / bass / other | used by `scripts/dj_prep.py` |
| **librosa** | BPM + key + Camelot code detection | used by `scripts/dj_prep.py` |
| **FFmpeg** | WAV 24-bit/48k and MP3 320 kbps conversion | `scripts/export.*` |

Optional desktop apps (install manually): **UVR 5** (best acapellas, MDX-Net models),
**Mixxx** and **KeyFinder** (double-check keys), Logic Pro's built-in **Stem Splitter**.

## Repo layout
```
setup/      one-time installers: setup_mac.sh, setup_windows.ps1, setup_linux.sh
scripts/    dj_prep.py, start_acestep.(sh|ps1), export.(sh|ps1)
prompts/    dj_prompts.md – ready-made ACE-Step prompts
docs/       troubleshooting.md
incoming/   drop tracks here (git-ignored)
output/     results land here (git-ignored)
tools/      ACE-Step + models, created by setup (git-ignored, ~10 GB)
```
Audio, models and the venv are git-ignored, so the repo stays tiny and syncs fast.

## Quick start

### macOS
```bash
git clone https://github.com/s-sreedhar/dj-ai-studio.git dj-ai-studio && cd dj-ai-studio
chmod +x setup/setup_mac.sh && ./setup/setup_mac.sh
./scripts/start_acestep.sh          # open http://127.0.0.1:7860
```

### Windows (PowerShell) — clone to a non-C: drive, e.g. E:\
```powershell
git clone https://github.com/s-sreedhar/dj-ai-studio.git E:\dj-ai-studio; cd E:\dj-ai-studio
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\setup\setup_windows.ps1
.\scripts\start_acestep.ps1
```

### Linux / WSL2
```bash
git clone https://github.com/s-sreedhar/dj-ai-studio.git dj-ai-studio && cd dj-ai-studio
chmod +x setup/setup_linux.sh && ./setup/setup_linux.sh
./scripts/start_acestep.sh
```

## Daily workflow
1. **Create** – start ACE-Step, use **Custom** mode, prompts from `prompts/dj_prompts.md`,
   Batch size 1, 30–60 s. Download the results into `incoming/`.
2. **Prep** – activate the venv and run:
   ```bash
   source .venv/bin/activate          # Windows: .\.venv\Scripts\activate
   python scripts/dj_prep.py          # incoming/ -> output/
   ```
   Each track gets a folder named `Track [8A 126bpm]` with a WAV, an MP3 320 and `stems/`,
   plus `output/tracklist.csv` sorted by Camelot key.
3. **Produce** – drag stems into Logic Pro, set tempo to the detected BPM, edit, then
   File → Bounce → PCM (WAV 24-bit) + MP3 320 kbps.

Just need format conversion? `./scripts/export.sh` (or `.\scripts\export.ps1`).

## Notes
- Key detection is algorithmic – usually right, not always. Trust your ears on important tracks.
- Trend-finding needs fresh data: no local model knows this week's charts. Check Beatport,
  Spotify Viral and Shazam charts and feed what you find into your prompts.
- Remixes/stems of other artists' songs are fine for your own sets; releasing or selling
  them needs the rights holder's permission. ACE-Step originals are yours to use.

Problems? See [docs/troubleshooting.md](docs/troubleshooting.md).
Using an AI agent to install or work on this repo? Point it at [AGENTS.md](AGENTS.md).
