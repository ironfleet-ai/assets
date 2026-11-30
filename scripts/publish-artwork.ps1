<#
.SYNOPSIS
    Copy one rendered artwork version from the brandkit into this repo, commit and push.

.DESCRIPTION
    Copies brandkit\artwork\rendered\<Key>\<Version>\*.webp to artwork\<Key>\<Version>\.
    Published versions never change: if the folder already has the rendered files, the script stops.
    Afterwards, add or check license.json in that folder and set "current" in manifest.json.

.EXAMPLE
    .\scripts\publish-artwork.ps1 -Key epic-e1000 -Version v1
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z0-9][a-z0-9-]*$')]
    [string] $Key,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^v\d+$')]
    [string] $Version,

    [Parameter()]
    [string] $Brandkit = (Join-Path $HOME 'Projects\ironfleet\brand\brandkit'),

    [Parameter()]
    [switch] $NoPush
)

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$source = Join-Path $Brandkit (Join-Path 'artwork\rendered' (Join-Path $Key $Version))
$dest = Join-Path $repo (Join-Path 'artwork' (Join-Path $Key $Version))

$files = @(
    'hero-3840x2160.webp',
    'hero-1920x1080.webp',
    'signin-panel-1520x1800.webp',
    'signin-panel-760x900.webp'
)

if (-not (Test-Path $source)) {
    throw "Rendered artwork not found at '$source'. Run brandkit\artwork\render_dark_studio.py first."
}
$missing = @($files | Where-Object { -not (Test-Path (Join-Path $source $_)) })
if ($missing.Count -gt 0) {
    throw "Missing in ${source}: $($missing -join ', ')"
}
$already = @($files | Where-Object { Test-Path (Join-Path $dest $_) })
if ($already.Count -gt 0) {
    throw "'$dest' already has rendered files. Published versions don't change: render a new version instead."
}

New-Item -ItemType Directory -Path $dest -Force | Out-Null
foreach ($file in $files) {
    Copy-Item -Path (Join-Path $source $file) -Destination $dest
}

git -C $repo add -- (Join-Path 'artwork' (Join-Path $Key $Version))
git -C $repo commit -m "Add artwork $Key $Version"
if (-not $NoPush) {
    git -C $repo push
}

Write-Host "Published $($files.Count) files to artwork/$Key/$Version."
Write-Host "Next: check artwork/$Key/$Version/license.json and set current = '$Version' in manifest.json."
Write-Host "URL: https://assets.ironfleet.ai/artwork/$Key/$Version/signin-panel-760x900.webp"
