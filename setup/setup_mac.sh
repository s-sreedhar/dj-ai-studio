#!/usr/bin/env bash
# One-time setup for macOS (Apple Silicon). Run from the repo folder:
#   chmod +x setup/setup_mac.sh && ./setup/setup_mac.sh
set -e
cd "$(dirname "$0")/.."
REPO="$(pwd)"

echo "==> Homebrew packages (ffmpeg, python 3.11, git)"
if ! command -v brew >/dev/null; then
  echo "Homebrew not found. Install it from https://brew.sh then re-run this script."; exit 1
fi
brew install ffmpeg python@3.11 git

echo "==> Python venv for the DJ scripts"
python3.11 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo "==> uv (package manager ACE-Step uses)"
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

echo "==> ACE-Step 1.5 (music generator)"
mkdir -p tools
if [ ! -d tools/ACE-Step-1.5 ]; then
  git clone https://github.com/ACE-Step/ACE-Step-1.5.git tools/ACE-Step-1.5
fi
cd tools/ACE-Step-1.5
uv sync
uv pip install -U "huggingface_hub[hf_xet]" hf_transfer || true
chmod +x start_gradio_ui_macos.sh
cd "$REPO"

chmod +x scripts/*.sh
echo
echo "Done. Next:"
echo "  ./scripts/start_acestep.sh      # music generator (first run downloads ~10 GB of models)"
echo "  source .venv/bin/activate && python scripts/dj_prep.py   # stems + BPM/key + exports"
