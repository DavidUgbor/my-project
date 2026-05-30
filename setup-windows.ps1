# Windows Terminal Power Setup - PowerShell Native (Oh My Posh)
# No Ubuntu, no WSL, no passwords needed.
# Run this in PowerShell.

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Windows Terminal Power Setup (Native)   " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Install Oh My Posh (the Powerlevel10k of Windows)
Write-Host "[1/5] Installing Oh My Posh..." -ForegroundColor Yellow
winget install JanDeDobbeleer.OhMyPosh -s winget --accept-source-agreements --accept-package-agreements

# 2. Install a Nerd Font (Meslo) so icons render
Write-Host "[2/5] Installing MesloLGS Nerd Font..." -ForegroundColor Yellow
oh-my-posh font install meslo

# 3. Install Terminal-Icons (file icons in listings)
Write-Host "[3/5] Installing Terminal-Icons module..." -ForegroundColor Yellow
Install-Module -Name Terminal-Icons -Repository PSGallery -Force -Scope CurrentUser

# 4. Install PSReadLine (autosuggestions + syntax highlighting)
Write-Host "[4/5] Installing PSReadLine (autosuggestions)..." -ForegroundColor Yellow
Install-Module -Name PSReadLine -Force -Scope CurrentUser -AllowPrerelease -SkipPublisherCheck

# 5. Write the PowerShell profile
Write-Host "[5/5] Configuring your PowerShell profile..." -ForegroundColor Yellow

if (!(Test-Path $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force | Out-Null
}

$profileContent = @'
# Oh My Posh - prompt theme (git status, colors, icons)
oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\powerlevel10k_rainbow.omp.json" | Invoke-Expression

# Terminal-Icons - file/folder icons in ls
Import-Module -Name Terminal-Icons

# PSReadLine - autosuggestions from history + syntax highlighting
Import-Module PSReadLine
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -Colors @{ InlinePrediction = '#888888' }

# Handy aliases (like Oh My Zsh git shortcuts)
function gs  { git status }
function gaa { git add --all }
function gcmsg { param($m) git commit -m $m }
function gp  { git push }
function ll  { Get-ChildItem -Force }
'@

Set-Content -Path $PROFILE -Value $profileContent

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  Setup complete!                         " -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "FINAL STEP - set the font:" -ForegroundColor Yellow
Write-Host "  1. Windows Terminal -> Settings (Ctrl+,)"
Write-Host "  2. Profiles -> Windows PowerShell -> Appearance"
Write-Host "  3. Font face: MesloLGS NF"
Write-Host "  4. Save, then CLOSE and REOPEN Windows Terminal"
Write-Host ""
Write-Host "You now have: git-aware prompt, autosuggestions," -ForegroundColor Cyan
Write-Host "syntax highlighting, file icons, and git shortcuts." -ForegroundColor Cyan
Write-Host ""
