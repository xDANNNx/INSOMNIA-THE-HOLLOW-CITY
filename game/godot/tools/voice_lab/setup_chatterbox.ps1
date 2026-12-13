$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Here

Write-Host "INSOMNIA Voice Lab - Chatterbox Multilingual V3" -ForegroundColor Cyan

$Py = $null
try { & py -3.11 --version | Out-Null; $Py = "py" } catch {}
if (-not $Py) {
    Write-Host "Python 3.11 is required. Install it from https://www.python.org/downloads/windows/" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path ".venv")) {
    & py -3.11 -m venv .venv
}
$VenvPython = Join-Path $Here ".venv\Scripts\python.exe"
& $VenvPython -m pip install --upgrade pip setuptools wheel

# Chatterbox 0.1.7 pins PyTorch 2.6.0; CUDA 12.4 wheels support Turing GPUs such as GTX 1660 Super.
& $VenvPython -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& $VenvPython -m pip install chatterbox-tts==0.1.7 soundfile imageio-ffmpeg

Write-Host ""
Write-Host "Installation finished." -ForegroundColor Green
Write-Host "Activate with: .\.venv\Scripts\Activate.ps1"
Write-Host "Then run: python generate_voice.py --help"
