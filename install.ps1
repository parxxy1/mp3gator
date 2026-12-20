# MP3 Gator one-line installer for Windows.
# Usage (PowerShell): $s='<site>'; irm "$s/install.ps1" | iex
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
if (-not $s) { throw "Set the site first: `$s='<site>'; irm `"`$s/install.ps1`" | iex" }
$site = $s.TrimEnd('/')
Write-Host "`n  Downloading MP3 Gator..." -ForegroundColor Green
$tmp = Join-Path $env:TEMP ("mp3gator-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
$zip = Join-Path $tmp 'gator.zip'
Invoke-WebRequest -UseBasicParsing -Uri "$site/downloads/MP3%20Gator%20for%20Windows.zip" -OutFile $zip
Expand-Archive -Path $zip -DestinationPath $tmp -Force
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $tmp 'MP3 Gator Setup\install.ps1')
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
