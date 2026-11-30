[Console]::InputEncoding = [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
$OutputEncoding = [System.Text.UTF8Encoding]::new()

$env:XDG_CONFIG_HOME = "$HOME\.config"
$env:ATUIN_CONFIG_DIR = "$HOME\.config\atuin"

$interactive = (Get-Module PSReadLine) -and -not [Console]::IsOutputRedirected

if ($interactive) {
  Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView

  Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
  Set-PSReadLineKeyHandler -Key Shift+Tab -Function TabCompletePrevious

  Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
  Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

  Set-PSReadLineOption -MaximumHistoryCount 100000
  Set-PSReadLineOption -HistoryNoDuplicates
  Set-PSReadLineOption -HistorySaveStyle SaveIncrementally

  Set-PSReadLineOption -AddToHistoryHandler {
    param([string]$line)
    return -not $line.StartsWith(' ')
  }
}

if (Get-Command nvim -ErrorAction SilentlyContinue) { Set-Alias -Name vim -Value nvim }
if (Get-Command eza -ErrorAction SilentlyContinue) {
  Remove-Alias -Name ls -Force -ErrorAction SilentlyContinue
  function global:ls { eza @args }
  function global:ll { eza -la @args }
  function global:la { eza -a @args }
}
if (Get-Command bat -ErrorAction SilentlyContinue) {
  Remove-Alias -Name cat -Force -ErrorAction SilentlyContinue
  function global:cat { bat @args }
}

if (Get-Command mise -ErrorAction SilentlyContinue) {
  mise activate pwsh | Out-String | Invoke-Expression
}

if ($interactive -and (Get-Command atuin -ErrorAction SilentlyContinue)) {
  atuin init powershell | Out-String | Invoke-Expression
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
  zoxide init powershell | Out-String | Invoke-Expression
}

if (Get-Command starship -ErrorAction SilentlyContinue) {
  Invoke-Expression (& starship init powershell)
}

$localBin = "$HOME\.local\bin"
if (($env:Path -split ';') -notcontains $localBin) { $env:Path = "$localBin;$env:Path" }

function claude-work {
  $env:CLAUDE_CONFIG_DIR = "$HOME\.claude-work"
  $env:CLAUDE_CODE_RESUME_HINT_COMMAND = 'claude-work'
  try { claude @args }
  finally { Remove-Item Env:CLAUDE_CONFIG_DIR, Env:CLAUDE_CODE_RESUME_HINT_COMMAND -ErrorAction SilentlyContinue }
}
