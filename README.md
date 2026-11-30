

## Affiliation

<p align="center">
  <img  width="50%" src="./pic.png" />
</p>

## Usage

### macOS

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/kiwamizamurai/dotfiles/refs/heads/main/install.sh)"
```

### Windows

Turn on Developer Mode (Settings > System > For developers) so the script can create symlinks, then run in PowerShell:

```powershell
irm https://raw.githubusercontent.com/kiwamizamurai/dotfiles/refs/heads/main/install.ps1 | iex
```

Fonts (DotGothic16, Maple Mono NF) are not installed automatically.

## Status

[![macos](https://github.com/kiwamizamurai/dotfiles/actions/workflows/macos.yml/badge.svg)](https://github.com/kiwamizamurai/dotfiles/actions/workflows/macos.yml)
[![Check shellscript](https://github.com/kiwamizamurai/dotfiles/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/kiwamizamurai/dotfiles/actions/workflows/shellcheck.yml)

## misc

* [Wezterm](https://github.com/wez/wezterm) - Terminal
* [Starship](https://starship.rs/) - Shell Prompt
* [Helium-browser](https://helium.computer/) - Browser
* [DotGothic16](https://fonts.google.com/specimen/DotGothic16) - Font

## Why Not Nix?

For simplicity and ease of maintenance. See [You don't have to use nix to manage your dotfiles](https://jade.fyi/blog/use-nix-less/)

## Repository Metrics
![Alt](https://repobeats.axiom.co/api/embed/58623918fbc323ae6ced987e218c83fede9f243a.svg "Repobeats analytics image")
