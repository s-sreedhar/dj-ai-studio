#!/usr/bin/env bash
# Start the ACE-Step music generator (macOS / Linux) with safe memory settings.
# Opens at http://127.0.0.1:7860 - keep this terminal open while you use it.
set -e
cd "$(dirname "$0")/../tools/ACE-Step-1.5"
export PATH="$HOME/.local/bin:$PATH"
export HF_HUB_ENABLE_HF_TRANSFER=1     # faster model downloads

if [ "$(uname)" = "Darwin" ]; then
  # Let PyTorch use more unified memory; avoids "MPS backend out of memory"
  export PYTORCH_MPS_HIGH_WATERMARK_RATIO=0.0
  export PYTORCH_ENABLE_MPS_FALLBACK=1
  ./start_gradio_ui_macos.sh
else
  ./start_gradio_ui.sh
fi
