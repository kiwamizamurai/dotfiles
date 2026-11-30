#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

@'
     _       _    __ _ _
  __| | ___ | |_ / _(_) | ___  ___
 / _` |/ _ \| __| |_| | |/ _ \/ __|
| (_| | (_) | |_|  _| | |  __/\__ \
 \__,_|\___/ \__|_| |_|_|\___||___/

'@

if (-not $IsWindows -and $PSVersionTable.PSEdition -eq 'Core') {
  Write-Error 'This script is for Windows only (use install.sh on macOS)'
}

$DotfilesDir = "$HOME\dotfiles"
$ArtifactLink = 'https://github.com/kiwamizamurai/dotfiles/archive/refs/heads/main.zip'

if (-not (Test-Path $DotfilesDir)) {
  Write-Host 'Fetching dotfiles...'
  $zip = "$env:TEMP\dotfiles.zip"
  Invoke-WebRequest $ArtifactLink -OutFile $zip
  Expand-Archive $zip -DestinationPath $HOME -Force
  Rename-Item "$HOME\dotfiles-main" $DotfilesDir
}

$probe = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-symlink-probe-$PID"
try {
  New-Item -ItemType SymbolicLink -Path $probe -Target ([IO.Path]::GetTempPath()) | Out-Null
  Remove-Item $probe -Force
} catch {
  throw 'Cannot create symlinks. Turn on Developer Mode (Settings > System > For developers) or run as administrator, then rerun.'
}
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  throw 'winget not found. Install "App Installer" from the Microsoft Store, then rerun.'
}

Write-Host 'Installing some software & library...'
winget import --import-file "$DotfilesDir\winget.json" --accept-source-agreements --accept-package-agreements --no-upgrade --disable-interactivity
$packagesOk = $LASTEXITCODE -eq 0
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

$configHome = "$HOME\.config"
if ([Environment]::GetEnvironmentVariable('XDG_CONFIG_HOME', 'User') -ne $configHome) {
  [Environment]::SetEnvironmentVariable('XDG_CONFIG_HOME', $configHome, 'User')
  Write-Host "  env: XDG_CONFIG_HOME = $configHome"
}
$env:XDG_CONFIG_HOME = $configHome

function Link($Source, $Target) {
  $src = Join-Path "$DotfilesDir\packages" $Source
  $item = Get-Item $Target -Force -ErrorAction SilentlyContinue
  if ($item -and $item.LinkType -eq 'SymbolicLink' -and $item.Target -eq $src) { return }
  if ($item) { Move-Item $Target "$Target.bak" -Force; Write-Host "  backup: $Target.bak" }
  New-Item -ItemType Directory -Force (Split-Path $Target) | Out-Null
  New-Item -ItemType SymbolicLink -Path $Target -Target $src | Out-Null
  Write-Host "  link: $Target -> $src"
}

Write-Host 'Symlinking dotfiles...'
$documents = [Environment]::GetFolderPath('MyDocuments')
Link 'starship\.config\starship.toml' "$HOME\.config\starship.toml"
Link 'wezterm\.wezterm.lua' "$HOME\.wezterm.lua"
Link 'atuin\.config\atuin' "$HOME\.config\atuin"
Link 'github\.gitconfig' "$HOME\.gitconfig"
Link 'nvim\.config\nvim' "$HOME\.config\nvim"
Link 'opencode\.config\opencode' "$HOME\.config\opencode"
Link 'powershell\Documents\PowerShell\Microsoft.PowerShell_profile.ps1' "$documents\PowerShell\Microsoft.PowerShell_profile.ps1"

$local = "$HOME\.gitconfig.local"
if (-not (Test-Path $local)) {
  Write-Host 'Writing ~/.gitconfig.local for Windows...'
  @'
[credential "https://github.com"]
	helper =
	helper = !gh auth git-credential
[credential "https://gist.github.com"]
	helper =
	helper = !gh auth git-credential
'@ | Set-Content $local -Encoding utf8
}

if (Get-Command nvim -ErrorAction SilentlyContinue) {
  Write-Host 'Installing Neovim plugins...'
  nvim --headless -c "lua require('lazy').sync({wait=true})" -c 'qa' 2>&1
}

Write-Host 'Done! Please restart your terminal (open "PowerShell", not "Windows PowerShell").'
if (-not $packagesOk) {
  Write-Warning 'Some winget packages failed to install. Check the output above and rerun the script.'
}
