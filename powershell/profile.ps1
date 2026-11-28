# ┌──────────────────────────────────────────────────────────────┐
# │  SpaceCorp // profil PowerShell                              │
# │  Chargé depuis $PROFILE par :  . "$HOME\.config\spacecorp\profile.ps1"
# └──────────────────────────────────────────────────────────────┘

$SpaceCorp = Join-Path $HOME '.config\spacecorp'

# UTF-8 partout (glyphes Nerd Font, accents)
[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding           = [System.Text.Encoding]::UTF8

function Test-Cmd([string]$Name) { [bool](Get-Command $Name -ErrorAction SilentlyContinue) }

# ── Prompt Oh My Posh ──────────────────────────────────────────────
if (Test-Cmd oh-my-posh) {
    oh-my-posh init pwsh --config (Join-Path $SpaceCorp 'spacecorp.omp.json') | Invoke-Expression
}

# ── Modules ────────────────────────────────────────────────────────
Import-Module Terminal-Icons -ErrorAction SilentlyContinue

# ── PSReadLine : prédictions, couleurs, raccourcis ─────────────────
if (Get-Module -ListAvailable PSReadLine) {
    $psrl = @{
        EditMode            = 'Windows'
        HistoryNoDuplicates = $true
        BellStyle           = 'None'
        Colors              = @{
            Command          = '#4F8CFF'
            Parameter        = '#A5A3F0'
            String           = '#D6973E'
            Operator         = '#38BDF8'
            Variable         = '#7DD3FC'
            Number           = '#F2B866'
            Keyword          = '#C4C2FF'
            Type             = '#7AA7FF'
            Comment          = '#475569'
            Error            = '#F87171'
            InlinePrediction = '#475569'
            ListPrediction   = '#4F8CFF'
        }
    }
    if ($PSVersionTable.PSVersion -ge [version]'7.2') {
        $psrl.PredictionSource    = 'HistoryAndPlugin'
        $psrl.PredictionViewStyle = 'ListView'
    }
    Set-PSReadLineOption @psrl
    Set-PSReadLineKeyHandler -Key Tab       -Function MenuComplete
    Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Chord 'Ctrl+d' -Function DeleteCharOrExit
}

# ── fzf : Ctrl+T (fichiers) / Ctrl+R (historique) ──────────────────
if ((Test-Cmd fzf) -and (Get-Module -ListAvailable PSFzf)) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    $env:FZF_DEFAULT_OPTS = '--height 45% --layout=reverse --border rounded --color=bg+:#1A2540,fg+:#E2E8F0,hl:#4F8CFF,hl+:#7AA7FF,pointer:#D6973E,prompt:#A5A3F0,info:#64748B,border:#2A3A5E'
}

# ── zoxide : « z dossier » pour sauter partout ─────────────────────
if (Test-Cmd zoxide) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# ── Alias modernes ─────────────────────────────────────────────────
if (Test-Cmd eza) {
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    function ls { eza --icons --group-directories-first @args }
    function ll { eza -l --icons --git --group-directories-first --time-style=long-iso @args }
    function la { eza -la --icons --git --group-directories-first --time-style=long-iso @args }
    function lt { eza --tree --level=2 --icons @args }
}
if (Test-Cmd bat) {
    function cat { bat --paging=never --style=plain @args }
}

function ..   { Set-Location .. }
function ...  { Set-Location ..\.. }
function mkcd([string]$Path) { New-Item -ItemType Directory -Path $Path -Force | Out-Null; Set-Location $Path }
function touch([string]$Path) { if (Test-Path $Path) { (Get-Item $Path).LastWriteTime = Get-Date } else { New-Item -ItemType File -Path $Path | Out-Null } }
function which([string]$Name) { Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1 }
function grep { $input | Select-String @args }
function reload { . $PROFILE; Write-Host '  profil rechargé' -ForegroundColor Blue }
function ip4 { Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '169.254*' -and $_.IPAddress -ne '127.0.0.1' } | Format-Table InterfaceAlias, IPAddress, PrefixLength -AutoSize }
function sysinfo { if (Test-Cmd fastfetch) { fastfetch -c (Join-Path $SpaceCorp 'config.jsonc') } }

# ── Homelab : « lab pve » ouvre un SSH vers la bonne machine ───────
$Homelab = @{
    pve   = 'root@pve01'
    nas   = 'admin@truenas'
    syno  = 'admin@synology'
    ha    = 'root@homeassistant'
}
function lab {
    param([Parameter(Position = 0)][string]$Target)
    if (-not $Target -or -not $Homelab.ContainsKey($Target)) {
        Write-Host '  Cibles homelab :' -ForegroundColor Blue
        $Homelab.GetEnumerator() | Sort-Object Name | ForEach-Object { Write-Host ("    {0,-6} → {1}" -f $_.Name, $_.Value) -ForegroundColor DarkGray }
        return
    }
    ssh $Homelab[$Target]
}
Register-ArgumentCompleter -CommandName lab -ParameterName Target -ScriptBlock {
    param($c, $p, $word) $Homelab.Keys | Where-Object { $_ -like "$word*" } | Sort-Object
}

# ── Écran d'accueil (désactivable : $env:SPACECORP_NOFETCH = 1) ────
if (-not $env:SPACECORP_NOFETCH -and $env:WT_SESSION -and (Test-Cmd fastfetch)) {
    fastfetch -c (Join-Path $SpaceCorp 'config.jsonc')
}
