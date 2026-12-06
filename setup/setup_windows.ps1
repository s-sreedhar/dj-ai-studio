# One-time setup for Windows 10/11 (NVIDIA GPU recommended).
# Clone the repo onto a non-C: drive (e.g. E:\dj-ai-studio), then in PowerShell:
#   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
#   .\setup\setup_windows.ps1
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$Repo = Get-Location

if ($Repo.Path.StartsWith("C:")) {
    Write-Warning "This repo is on C:. Models are ~10 GB - consider cloning to another drive (e.g. E:)."
}

Write-Host "==> ffmpeg, git, Python 3.11 via winget"
winget install -e --id Gyan.FFmpeg --accept-package-agreements --accept-source-agreements
winget install -e --id Git.Git --accept-package-agreements --accept-source-agreements
winget install -e --id Python.Python.3.11 --accept-package-agreements --accept-source-agreements
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "==> Python venv for the DJ scripts (CUDA build of PyTorch)"
py -3.11 -m venv .venv
.\.venv\Scripts\python -m pip install --upgrade pip
.\.venv\Scripts\pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu121
.\.venv\Scripts\pip install -r requirements.txt

Write-Host "==> uv"
if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
    $env:Path += ";$env:USERPROFILE\.local\bin"
}

Write-Host "==> ACE-Step 1.5"
New-Item -ItemType Directory -Force tools | Out-Null
if (-not (Test-Path tools\ACE-Step-1.5)) {
    git clone https://github.com/ACE-Step/ACE-Step-1.5.git tools\ACE-Step-1.5
}
Push-Location tools\ACE-Step-1.5
uv sync
uv pip install -U "huggingface_hub[hf_xet]" hf_transfer
Pop-Location

Write-Host ""
Write-Host "Done. Next:"
Write-Host "  .\scripts\start_acestep.ps1"
Write-Host "  .\.venv\Scripts\python scripts\dj_prep.py"
