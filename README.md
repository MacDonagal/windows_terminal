# SpaceCorp // Windows Terminal rice

Windows Terminal + PowerShell en mode full geek, aux couleurs SpaceCorp (même palette que le thème Guacamole).

## Aperçu

![Accueil : fastfetch + prompt Oh My Posh](screenshots/apercu-accueil.png)

![Panneaux : commande lab, erreur, profil Retro](screenshots/apercu-panneaux.png)

<details>
<summary>Plus d'aperçus</summary>

**Les états du prompt** : dépôt propre, modifs en cours, branche divergée, mode admin, erreur, prompt replié

![États du prompt Oh My Posh](screenshots/apercu-prompt.png)

**Profil SSH homelab** (onglet Proxmox)

![Session SSH Proxmox](screenshots/apercu-ssh-proxmox.png)

**Profil SpaceCorp Retro** (palette phosphore + shader CRT)

![Profil Retro](screenshots/apercu-retro.png)

</details>

> Maquettes rendues avec la palette, la police (JetBrainsMono Nerd Font) et la structure de prompt réelles de ce dépôt.
> Les infos système affichées sont des exemples ; le rendu final dans Windows Terminal peut légèrement différer.

## Contenu

| Élément | Fichier |
|---|---|
| Config Windows Terminal (schéma, thème Mica, raccourcis, profils homelab) | `terminal/settings.json` |
| Prompt Oh My Posh (OS, user, chemin, git, durée, code retour, heure) | `ohmyposh/spacecorp.omp.json` |
| Écran d'accueil fastfetch + logo ASCII SpaceCorp | `fastfetch/config.jsonc`, `fastfetch/spacecorp-logo.txt` |
| Profil PowerShell (PSReadLine, fzf, zoxide, eza, bat, `lab`) | `powershell/profile.ps1` |
| Shader CRT rétro (expérimental) | `shaders/crt.hlsl` |
| Fond d'écran étoilé | `assets/spacecorp-bg.png` |
| Installateur | `install.ps1` |

## Prérequis

- Windows 10 22H2 / Windows 11, Windows Terminal **1.18+** (Store ou winget)
- `winget` (App Installer)
- Droit d'exécuter des scripts : `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

## Installation

```powershell
git clone https://github.com/MacDonagal/windows_terminal.git
```
```powershell
cd windows_terminal
```
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```
```powershell
Get-ChildItem -Recurse | Unblock-File
```
```powershell
.\install.ps1
```

Options : `-SkipApps`, `-SkipFont`, `-SkipModules`, `-SkipTerminalSettings`, `-Force` (pas de confirmation).

Le script **sauvegarde** `settings.json` et `$PROFILE` (`*.bak-AAAAMMJJ-HHMMSS`) avant toute modification.
Il **remplace** le `settings.json` de Windows Terminal : tes anciens profils perso seront à recopier depuis la sauvegarde.

## Raccourcis

| Raccourci | Action |
|---|---|
| `Alt+Shift+L` / `Alt+Shift+J` | Diviser à droite / en bas |
| `Alt+H/J/K/L` | Naviguer entre panneaux (façon vim) |
| `Alt+Z` | Zoom sur le panneau |
| `Ctrl+↑` / `Ctrl+↓` | Sauter au prompt précédent / suivant |
| `Ctrl+Alt+B` | btop dans un panneau |
| `Ctrl+Alt+R` | Shader CRT on/off |
| `Ctrl+Alt+F` | Mode focus |
| `Win+²` | Terminal « quake » déroulant |
| `Ctrl+T` / `Ctrl+R` | fzf fichiers / historique |

## Commandes ajoutées

`ls`, `ll`, `la`, `lt` (eza) · `cat` (bat) · `z <dossier>` (zoxide) · `mkcd`, `touch`, `which`, `grep`, `..`, `...` · `ip4` · `sysinfo` · `reload` · `lab <pve|nas|syno|ha>` (SSH homelab, à adapter dans `profile.ps1`).

Désactiver fastfetch au démarrage : `$env:SPACECORP_NOFETCH = 1` (variable d'environnement utilisateur).

## Personnaliser

- Couleurs : bloc `schemes` de `settings.json` + `palette` de `spacecorp.omp.json`
- Hôtes homelab : profils SSH de `settings.json` et table `$Homelab` dans `profile.ps1`
- Après modif : relance `install.ps1 -SkipApps -SkipFont -SkipModules`

## Ancienne config (2021)

La version précédente (fonds anime, schémas Dracula / ArghyaMatte / Blue Matrix) reste dans l'historique git : commit `2e224cd`.

```powershell
git checkout 2e224cd -- settings.json bg icons
```
