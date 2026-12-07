# AGENTS.md — guide for AI agents working on this repo

Read this file before installing, running or changing anything here.

## What this repo is
DJ AI Studio is a local, offline toolkit for DJ work. It is a set of setup and helper
scripts, not an app with a build step:

| Component | Role | Installed by |
|---|---|---|
| ACE-Step 1.5 | Text-to-music generator, web UI at http://127.0.0.1:7860 | setup script clones it into `tools/ACE-Step-1.5`, deps via `uv` |
| Demucs (`htdemucs_ft`) | Stem splitting (vocals/drums/bass/other) | `requirements.txt` into `.venv` |
| librosa | BPM, key, Camelot detection | `requirements.txt` into `.venv` |
| FFmpeg | WAV 24-bit/48k + MP3 320k conversion | OS package manager (brew / apt / winget) |

## Layout
```
setup/setup_mac.sh        one-time install, macOS Apple Silicon (Homebrew)
setup/setup_linux.sh      one-time install, Ubuntu/Debian/WSL2 (apt, needs sudo)
setup/setup_windows.ps1   one-time install, Windows 10/11 (winget, CUDA 12.1 PyTorch)
scripts/dj_prep.py        main pipeline: incoming/ -> output/ (analysis, exports, stems, tracklist.csv)
scripts/export.sh|.ps1    format conversion only (incoming/ -> output/exports/)
scripts/start_acestep.sh|.ps1  launches the ACE-Step web UI (long-running)
prompts/dj_prompts.md     prompt library for ACE-Step
docs/troubleshooting.md   known problems and fixes
incoming/  output/        user audio in / results out (git-ignored, keep the .gitkeep)
tools/  .venv/            created by setup (git-ignored, about 10 GB once models download)
```

## Installation: step by step

### 0. Detect the platform and check for prerequisites
- macOS: Apple Silicon is expected. Homebrew must already be installed (https://brew.sh).
  The script exits if `brew` is missing.
- Linux/WSL2: Debian/Ubuntu with `apt`. The script runs `sudo apt install`, so it needs
  the user's sudo password. Ask the user to run it, or to approve it, instead of guessing.
- Windows: `winget` must be available. An NVIDIA GPU is recommended. Clone onto a drive
  other than C: because of the ~10 GB of models. The script warns if the repo is on C:.
- About 15 GB of free disk space and an internet connection for the first run.

### 1. Clone
```bash
git clone https://github.com/s-sreedhar/dj-ai-studio.git
cd dj-ai-studio
```

### 2. Run the setup script for the OS (once, from the repo root)
| OS | Command |
|---|---|
| macOS | `chmod +x setup/setup_mac.sh && ./setup/setup_mac.sh` |
| Linux/WSL2 | `chmod +x setup/setup_linux.sh && ./setup/setup_linux.sh` |
| Windows (PowerShell) | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` then `.\setup\setup_windows.ps1` |

Every setup script does the same things:
1. Installs ffmpeg, git and Python 3.11 (Linux uses the system `python3`).
2. Creates `.venv` and runs `pip install -r requirements.txt`. On Windows it first
   installs the CUDA 12.1 build of torch/torchaudio.
3. Installs `uv` into `~/.local/bin` if it is missing.
4. Clones ACE-Step 1.5 into `tools/ACE-Step-1.5` and runs `uv sync` there.

The scripts are safe to re-run: they skip the clone if `tools/ACE-Step-1.5` exists.
Running setup can take 10–30 minutes, so use a long timeout or run it in the background.

On Windows, winget updates PATH but already-open shells don't see the change.
If `ffmpeg`, `py` or `uv` is "not found" right after setup, open a new shell and re-run.

### 3. Verify the install (run every check; all must pass)
macOS / Linux:
```bash
ffmpeg -version | head -1
source .venv/bin/activate
python -c "import torch, torchaudio, demucs, librosa, soundfile, numpy; print('ok', torch.__version__)"
python -c "import torch; print('cuda', torch.cuda.is_available(), 'mps', torch.backends.mps.is_available())"
python scripts/dj_prep.py --help
ls tools/ACE-Step-1.5/pyproject.toml
```
Windows:
```powershell
ffmpeg -version | Select-Object -First 1
.\.venv\Scripts\python -c "import torch, torchaudio, demucs, librosa, soundfile, numpy; print('ok', torch.__version__)"
.\.venv\Scripts\python -c "import torch; print('cuda', torch.cuda.is_available())"
.\.venv\Scripts\python scripts\dj_prep.py --help
Test-Path tools\ACE-Step-1.5\pyproject.toml
```
If no GPU is detected (CUDA/MPS false), the install still works, but Demucs runs on the
CPU and is slow. Tell the user; don't treat it as a failure.

### 4. Optional smoke test of the pipeline
Put any short audio file in `incoming/`, then run
`python scripts/dj_prep.py --no-stems` and check that `output/tracklist.csv` exists.
The first run with stems downloads Demucs weights, which takes a few minutes.

### 5. Start the generator (long-running process)
`./scripts/start_acestep.sh` (macOS/Linux) or `.\scripts\start_acestep.ps1` (Windows).
It does not exit. Run it in the background, then wait until http://127.0.0.1:7860
responds. The first launch downloads about 10 GB of models; later launches take about
a minute. Stop it with Ctrl+C.

## Rules for agents
- Never commit audio (`*.wav`, `*.mp3`, …), `tools/`, `.venv/`, or anything in
  `incoming/` or `output/` except the `.gitkeep` files. `.gitignore` already enforces this;
  don't weaken it.
- Keep the three setup scripts in sync. A dependency change goes into `requirements.txt`
  and, if it is OS-specific, into all three `setup/` scripts.
- `.gitattributes` forces LF for `.sh`/`.py` and CRLF for `.ps1`. Don't change it,
  because CRLF breaks bash scripts on macOS/Linux.
- The `.sh` files are stored as executable in git (mode 100755). Keep them that way.
- Scripts find the repo root from their own location, so they work from any working directory.
  Keep that behavior and don't hard-code absolute paths.
- Don't install anything outside the repo, apart from the OS packages and `uv` the
  setup scripts already install. Ask the user before using `sudo` or changing system settings.
- For runtime errors (out of memory, slow downloads, missing files), check
  `docs/troubleshooting.md` first.
