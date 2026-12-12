<#
Creates a project workspace. Never overwrites.
Example:
  .\new-project.ps1 -Name "Portfolio" -Code "TN-01" -Number 1 -Type app -Root "$env:OneDriveConsumer\02. WORKING\03. PROJECT"
  .\new-project.ps1 -Name "ClientA" -Code "TN-02" -Number 2 -Type bim,quote
#>
param(
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][string]$Code,
    [Parameter(Mandatory)][int]$Number,
    [ValidateSet('app','bim','quote','media','other')][string[]]$Type = @('other'),
    [string]$Root = (Get-Location).Path,
    [string]$CodeRoot = (Join-Path $HOME 'Dev'),
    [string]$Owner = 'personal'
)
$ErrorActionPreference = 'Stop'

$folder = '{0:D2}_{1}_{2}' -f $Number, $Code, $Name
if ($folder.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0) { throw "Invalid characters in: $folder" }
if (-not (Test-Path -LiteralPath $Root)) { throw "Root not found: $Root" }
$project = Join-Path $Root $folder
if (Test-Path -LiteralPath $project) { throw "Already exists: $project" }

$map = @{
    app   = @('docs')
    bim   = @('standards','qa-reports','scripts')
    quote = @('quote-drafts','pricing')
    media = @('assets','drafts')
    other = @()
}
$branches = @($Type | ForEach-Object { $map[$_] } | Select-Object -Unique)

$work = Join-Path $project '01_WORKSPACE'
$dirs = @('_00_INPUT_RAW','01_WORKSPACE\01_SPECS','01_WORKSPACE\02_WORK','01_WORKSPACE\03_OUTPUT\_archive')
foreach ($b in $branches) { $dirs += "01_WORKSPACE\02_WORK\$b" }
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path (Join-Path $project $d) | Out-Null }

$codeNote = ''
if ($Type -contains 'app') {
    $repo = Join-Path $CodeRoot $folder
    New-Item -ItemType Directory -Force -Path $repo | Out-Null
    $codeNote = "`r`n## Code`r`n- Source: ~\Dev\$folder (local, GitHub). Not in OneDrive.`r`n"
}

$values = @{
    '{{NAME}}'     = $Name
    '{{TYPES}}'    = ($Type -join ', ')
    '{{OWNER}}'    = $Owner
    '{{BRANCHES}}' = $(if ($branches) { $branches -join ', ' } else { 'add as needed' })
    '{{CODE}}'     = $codeNote
    '{{DATE}}'     = (Get-Date -Format 'yyyy-MM-dd')
}
$targets = @{
    'CLAUDE.md' = Join-Path $project 'CLAUDE.md'
    'STATE.md'  = Join-Path $work 'STATE.md'
    'LOG.md'    = Join-Path $work 'LOG.md'
    '_INDEX.md' = Join-Path $work '01_SPECS\_INDEX.md'
}
$templates = Join-Path $PSScriptRoot '..\templates'
foreach ($t in $targets.Keys) {
    $text = Get-Content -LiteralPath (Join-Path $templates $t) -Raw -Encoding UTF8
    foreach ($k in $values.Keys) { $text = $text.Replace($k, $values[$k]) }
    Set-Content -LiteralPath $targets[$t] -Value $text -Encoding UTF8
}
Write-Host "Created: $project"
if ($Type -contains 'app') { Write-Host "Code folder: $repo" }
