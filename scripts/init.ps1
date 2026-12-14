# Fill the template placeholders. Run once after "Use this template".
# Usage: ./scripts/init.ps1 -ProjectName "My Project"
param(
  [Parameter(Mandatory = $true)]
  [ValidateNotNullOrEmpty()]
  [string]$ProjectName
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$kebab = ($ProjectName.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
$today = (Get-Date).ToUniversalTime().ToString('yyyy-MM-dd')

$files = Get-ChildItem -Path $root -Recurse -File -Filter '*.md' |
  Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }

# Token markers are built from parts so this script itself is never rewritten.
$open = '{' + '{'
$close = '}' + '}'
$tokenName = $open + 'PROJECT_NAME' + $close
$tokenKebab = $open + 'PROJECT_KEBAB' + $close
$tokenDate = $open + 'DATE' + $close

$hasPlaceholders = $files | Select-String -SimpleMatch $tokenName -List
if (-not $hasPlaceholders) {
  Write-Error 'No project-name placeholders left. Already initialised?'
  exit 1
}

$utf8NoBom = New-Object System.Text.UTF8Encoding $false
foreach ($file in $files) {
  $text = [System.IO.File]::ReadAllText($file.FullName)
  $updated = $text.Replace($tokenName, $ProjectName).Replace($tokenKebab, $kebab).Replace($tokenDate, $today)
  if ($updated -ne $text) {
    [System.IO.File]::WriteAllText($file.FullName, $updated, $utf8NoBom)
  }
}

# The lock is written by a bash script. Without bash, run it later: update-from-template.sh --adopt.
if (Get-Command bash -ErrorAction SilentlyContinue) {
  bash "$root/scripts/write-template-lock.sh" --root "$root" --name "$ProjectName" --kebab "$kebab" --date "$today" | Out-Null
} else {
  Write-Host 'bash not found: skipped .template-lock. Later, from Git Bash or WSL, run: ./scripts/update-from-template.sh --adopt --name "<name>" --version <version>'
}

Write-Host "Initialised for `"$ProjectName`" (repo prefix: $kebab)."
Write-Host 'Next: delete the template note in README.md, then fill PROJECT-INDEX.md and Phase 0.'
