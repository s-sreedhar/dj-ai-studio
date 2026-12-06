#!/usr/bin/env bash
# One-time setup for Linux / WSL2 (Ubuntu/Debian). Run from the repo folder:
#   chmod +x setup/setup_linux.sh && ./setup/setup_linux.sh
set -e
cd "$(dirname "$0")/.."
REPO="$(pwd)"

echo "==> System packages"
sudo apt update
sudo apt install -y ffmpeg git python3 python3-venv python3-pip curl

echo "==> Python venv for the DJ scripts"
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo "==> uv"
if ! command -v uv >/dev/null; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
fi

echo "==> ACE-Step 1.5"
mkdir -p tools
[ -d tools/ACE-Step-1.5 ] || git clone https://github.com/ACE-Step/ACE-Step-1.5.git tools/ACE-Step-1.5
cd tools/ACE-Step-1.5
uv sync
uv pip install -U "huggingface_hub[hf_xet]" hf_transfer || true
cd "$REPO"

chmod +x scripts/*.sh
echo "Done. Run ./scripts/start_acestep.sh to start the generator."
