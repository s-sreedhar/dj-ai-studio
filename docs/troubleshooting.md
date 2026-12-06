# Troubleshooting

## "No audio files found in …/incoming"
The `incoming/` folder is empty. Drop WAV/MP3 tracks into it (or pass another folder:
`python scripts/dj_prep.py ~/Music/MyTracks`).

## ACE-Step model download crawls (kB/s) or looks stuck
- Press `Ctrl+C` and start again – finished files are kept.
- `scripts/start_acestep.*` already turns on the faster downloader (`HF_HUB_ENABLE_HF_TRANSFER=1`).
- Turn off VPNs, or try a different network / phone hotspot for the first download.
- macOS fallback: the ready-made package at https://files.acemusic.ai/acemusic/mac/ACE-Step-1.5.zip

## "MPS backend out of memory" (Mac) / "CUDA out of memory" (Windows/Linux)
Generation crashes and the page shows no output. Fix in this order:
1. Start with `scripts/start_acestep.*` (sets `PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.0` on Mac).
2. In the web page **Settings**: Batch size = 1, turn off auto-generating the next batch.
3. Duration 30–60 s. In **Remix** mode, trim the source audio to under ~60 s.
4. Close Chrome tabs, Logic Pro and other heavy apps while generating.
5. Prefer **Custom** mode (text → music) over Remix; it uses less memory.

## Windows laptop with a 4 GB GPU (e.g. RTX 3050)
Stem splitting works (slower). ACE-Step will be very tight: keep clips ≤30 s, batch size 1,
and use the Mac for generation when possible.

## Terminal closed / Mac restarted
The generator stops when its terminal closes. Run `scripts/start_acestep.*` again –
models are already downloaded, so it starts in about a minute.

## Logic Pro
- Import WAV (24-bit) rather than MP3 for editing.
- Deliver with File → Bounce, tick PCM and MP3, MP3 bitrate 320 kbps.
