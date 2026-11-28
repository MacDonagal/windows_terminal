<#
.SYNOPSIS
    Installe le rice SpaceCorp pour Windows Terminal + PowerShell.
.DESCRIPTION
    1. Installe les outils via winget (pwsh, oh-my-posh, fastfetch, zoxide, fzf, eza, bat, btop4win)
    2. Installe la police JetBrainsMono Nerd Font (utilisateur courant, sans admin)
    3. Installe les modules PowerShell (Terminal-Icons, PSFzf, PSReadLine)
    4. Copie les configs dans %USERPROFILE%\.config\spacecorp
    5. Ajoute le chargement du profil dans $PROFILE (PowerShell 7 et 5.1) — sans écraser l'existant
    6. Remplace settings.json de Windows Terminal APRÈS sauvegarde horodatée
.EXAMPLE
    .\install.ps1
    .\install.ps1 -SkipApps -SkipFont
#>
[CmdletBinding()]
param(
    [switch]$SkipApps,
    [switch]$SkipFont,
    [switch]$SkipModules,
    [switch]$SkipTerminalSettings,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$Root  = $PSScriptRoot
$Dest  = Join-Path $HOME '.config\spacecorp'
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Step([string]$Text) { Write-Host "`n  >> $Text" -ForegroundColor Cyan }
function Ok([string]$Text)   { Write-Host "     OK  $Text" -ForegroundColor Green }
function Warn([string]$Text) { Write-Host "     !!  $Text" -ForegroundColor Yellow }

Write-Host @'

   ____                         ____
  / ___| _ __   __ _  ___ ___  / ___|___  _ __ _ __
  \___ \| '_ \ / _` |/ __/ _ \| |   / _ \| '__| '_ \
   ___) | |_) | (_| | (_|  __/| |__| (_) | |  | |_) |
  |____/| .__/ \__,_|\___\___| \____\___/|_|  | .__/
        |_|      Windows Terminal rice        |_|
'@ -ForegroundColor Blue

# ── 1. Applications ─────────────────────────────────────────────────
if (-not $SkipApps) {
    Step 'Installation des outils (winget)'
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw 'winget introuvable. Installe « App Installer » depuis le Microsoft Store puis relance.'
    }
    $apps = @(
        'Microsoft.PowerShell',
        'JanDeDobbeleer.OhMyPosh',
        'Fastfetch-cli.Fastfetch',
        'ajeetdsouza.zoxide',
        'junegunn.fzf',
        'eza-community.eza',
        'sharkdp.bat',
        'aristocratos.btop4win'
    )
    foreach ($id in $apps) {
        Write-Host "     -> $id" -ForegroundColor DarkGray
        winget install --id $id --exact --silent --accept-source-agreements --accept-package-agreements | Out-Null
        if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) {  # -1978335189 = déjà installé
            Warn "$id : code winget $LASTEXITCODE (à vérifier)"
        }
    }
    # Recharge le PATH pour la suite du script
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    Ok 'Outils installés'
}

# ── 2. Police Nerd Font ─────────────────────────────────────────────
if (-not $SkipFont) {
    Step 'Police JetBrainsMono Nerd Font'
    if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
        oh-my-posh font install JetBrainsMono --user
        Ok 'Police installée pour l''utilisateur courant'
    } else {
        Warn 'oh-my-posh introuvable : installe la police à la main depuis https://www.nerdfonts.com/font-downloads'
    }
}

# ── 3. Modules PowerShell ───────────────────────────────────────────
if (-not $SkipModules) {
    Step 'Modules PowerShell (Terminal-Icons, PSFzf, PSReadLine)'
    $installCmd = "Set-PSRepository PSGallery -InstallationPolicy Trusted; Install-Module Terminal-Icons, PSFzf -Scope CurrentUser -Force; Install-Module PSReadLine -Scope CurrentUser -Force -SkipPublisherCheck"
    if (Get-Command pwsh -ErrorAction SilentlyContinue) {
        pwsh -NoProfile -Command $installCmd
        Ok 'Modules installés pour PowerShell 7'
    } else {
        Warn 'pwsh introuvable : modules installés seulement pour Windows PowerShell 5.1'
    }
    powershell.exe -NoProfile -Command $installCmd
    Ok 'Modules installés pour Windows PowerShell 5.1'
}

# ── 4. Fichiers de config ───────────────────────────────────────────
Step "Copie des configs vers $Dest"
New-Item -ItemType Directory -Path $Dest -Force | Out-Null
Copy-Item (Join-Path $Root 'ohmyposh\spacecorp.omp.json')   $Dest -Force
Copy-Item (Join-Path $Root 'fastfetch\config.jsonc')        $Dest -Force
Copy-Item (Join-Path $Root 'fastfetch\spacecorp-logo.txt')  $Dest -Force
Copy-Item (Join-Path $Root 'powershell\profile.ps1')        $Dest -Force
Copy-Item (Join-Path $Root 'shaders\crt.hlsl')              $Dest -Force
Ok 'Configs copiées'

# ── 5. $PROFILE (ajout d'une ligne, sans écraser) ───────────────────
Step 'Branchement du profil PowerShell'
$line = '. "$HOME\.config\spacecorp\profile.ps1"'
$profiles = @(
    (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\Microsoft.PowerShell_profile.ps1'),
    (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
)
foreach ($p in $profiles) {
    New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
    if (-not (Test-Path $p)) { New-Item -ItemType File -Path $p | Out-Null }
    if (-not (Select-String -Path $p -SimpleMatch -Pattern '.config\spacecorp\profile.ps1' -Quiet)) {
        Copy-Item $p "$p.bak-$Stamp" -Force
        Add-Content -Path $p -Value "`n# SpaceCorp rice`n$line" -Encoding UTF8
        Ok "Ajouté à $p (sauvegarde : .bak-$Stamp)"
    } else {
        Ok "Déjà présent dans $p"
    }
}

# ── 6. Windows Terminal ─────────────────────────────────────────────
if (-not $SkipTerminalSettings) {
    Step 'Configuration de Windows Terminal'
    $wtDirs = @(
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'),
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState')
    ) | Where-Object { Test-Path $_ }

    if (-not $wtDirs) {
        Warn 'Windows Terminal (version Store/winget) introuvable : copie terminal\settings.json à la main.'
    }
    foreach ($dir in $wtDirs) {
        $settings = Join-Path $dir 'settings.json'
        if ((Test-Path $settings) -and -not $Force) {
            $answer = Read-Host "     settings.json existe dans $dir. Le remplacer (une sauvegarde sera faite) ? [o/N]"
            if ($answer -notmatch '^[oOyY]') { Warn 'Ignoré'; continue }
        }
        if (Test-Path $settings) {
            Copy-Item $settings "$settings.bak-$Stamp" -Force
            Ok "Sauvegarde : settings.json.bak-$Stamp"
        }
        Copy-Item (Join-Path $Root 'terminal\settings.json') $settings -Force
        Copy-Item (Join-Path $Root 'assets\spacecorp-bg.png') (Join-Path $dir 'spacecorp-bg.png') -Force
        Ok "Windows Terminal configuré ($dir)"
    }
}

Write-Host "`n  Terminé ! Ferme et rouvre Windows Terminal." -ForegroundColor Blue
Write-Host '  Pour revenir en arrière : restaure les fichiers *.bak-' -NoNewline -ForegroundColor DarkGray
Write-Host $Stamp -ForegroundColor DarkGray
