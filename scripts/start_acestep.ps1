# Start the ACE-Step music generator on Windows.
# Opens at http://127.0.0.1:7860 - keep this window open while you use it.
Set-Location (Join-Path $PSScriptRoot "..\tools\ACE-Step-1.5")
$env:HF_HUB_ENABLE_HF_TRANSFER = "1"
$env:Path += ";$env:USERPROFILE\.local\bin"
.\start_gradio_ui.bat
