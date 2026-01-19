# Creates function.zip for Terraform
# Run from repo root

$ErrorActionPreference = "Stop"

if (Test-Path -Path "function\function.zip") {
  Remove-Item "function\function.zip"
}

Compress-Archive -Path "function\handler.py","function\requirements.txt" -DestinationPath "function\function.zip"
