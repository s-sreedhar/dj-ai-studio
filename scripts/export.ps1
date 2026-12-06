# Windows version of export.sh: WAV 24-bit/48k + MP3 320 kbps for every file.
# Usage: .\scripts\export.ps1 [input_folder] [output_folder]
param(
    [string]$In  = (Join-Path $PSScriptRoot "..\incoming"),
    [string]$Out = (Join-Path $PSScriptRoot "..\output\exports")
)
New-Item -ItemType Directory -Force $Out | Out-Null
$ext = @(".wav",".mp3",".aif",".aiff",".flac",".m4a",".ogg")
Get-ChildItem $In -File | Where-Object { $ext -contains $_.Extension.ToLower() } | ForEach-Object {
    $name = $_.BaseName
    Write-Host "-> $name"
    ffmpeg -y -loglevel error -i $_.FullName -c:a pcm_s24le -ar 48000 (Join-Path $Out "$name.wav")
    ffmpeg -y -loglevel error -i $_.FullName -codec:a libmp3lame -b:a 320k -ar 44100 (Join-Path $Out "$name.mp3")
}
Write-Host "Done -> $Out"
