<#
.SYNOPSIS
    Copy one brand version's public logo files from the brandkit repo into this repo, commit and push.

.DESCRIPTION
    Published version folders are never changed. If brand/<Version> already exists, the script stops:
    publish changes as a new version instead.

.EXAMPLE
    .\scripts\sync-from-brandkit.ps1 -Version v1.2
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^v\d+\.\d+(\.\d+)?$')]
    [string] $Version,

    [Parameter()]
    [string] $Brandkit = (Join-Path $HOME 'Projects\ironfleet\brand\brandkit'),

    [Parameter()]
    [switch] $NoPush
)

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$dest = Join-Path $repo (Join-Path 'brand' $Version)

if (-not (Test-Path $Brandkit)) {
    throw "Brandkit not found at '$Brandkit'. Pass -Brandkit <path>."
}
if (Test-Path $dest) {
    throw "'$dest' already exists. Published versions don't change: publish a new version folder instead."
}

# Public files only. Key = path in the brandkit, value = file name on assets.ironfleet.ai.
$files = [ordered]@{
    'logos/png/ironfleet-lockup-color-on-light-400.png' = 'ironfleet-lockup-color-on-light-400.png'
    'logos/png/ironfleet-lockup-color-on-light-800.png' = 'ironfleet-lockup-color-on-light-800.png'
    'logos/png/ironfleet-lockup-color-on-dark-400.png'  = 'ironfleet-lockup-color-on-dark-400.png'
    'logos/png/ironfleet-lockup-color-on-dark-800.png'  = 'ironfleet-lockup-color-on-dark-800.png'
    'logos/png/ironfleet-lockup-mono-white-400.png'     = 'ironfleet-lockup-mono-white-400.png'
    'logos/png/ironfleet-lockup-mono-white-800.png'     = 'ironfleet-lockup-mono-white-800.png'
    'logos/png/ironfleet-mark-color-64.png'             = 'ironfleet-mark-color-64.png'
    'logos/png/ironfleet-mark-color-128.png'            = 'ironfleet-mark-color-128.png'
    'logos/png/ironfleet-mark-color-256.png'            = 'ironfleet-mark-color-256.png'
    'logos/png/ironfleet-mark-color-512.png'            = 'ironfleet-mark-color-512.png'
    'logos/svg/ironfleet-lockup-color-on-light.svg'     = 'ironfleet-lockup-color-on-light.svg'
    'logos/svg/ironfleet-lockup-color-on-dark.svg'      = 'ironfleet-lockup-color-on-dark.svg'
    'logos/svg/ironfleet-lockup-mono-white.svg'         = 'ironfleet-lockup-mono-white.svg'
    'logos/svg/ironfleet-mark-color.svg'                = 'ironfleet-mark-color.svg'
    # Dark banner with logo and tagline (938x128), the same image the email signature uses.
    'templates/email-signature/banner.png'              = 'ironfleet-email-banner-dark-938.png'
}

$missing = @($files.Keys | Where-Object { -not (Test-Path (Join-Path $Brandkit $_)) })
if ($missing.Count -gt 0) {
    throw "Missing from brandkit: $($missing -join ', ')"
}

New-Item -ItemType Directory -Path $dest | Out-Null
foreach ($source in $files.Keys) {
    Copy-Item -Path (Join-Path $Brandkit $source) -Destination (Join-Path $dest $files[$source])
}

git -C $repo add -- (Join-Path 'brand' $Version)
git -C $repo commit -m "Add brand $Version logos from brandkit"
if (-not $NoPush) {
    git -C $repo push
}

Write-Host "Published $($files.Count) files to brand/$Version."
Write-Host "Example: https://assets.ironfleet.ai/brand/$Version/ironfleet-email-banner-dark-938.png"
