#Requires -Version 7.0
[CmdletBinding()]
param(
    [ValidateSet('Both', 'pc', 'xbox')][string]$Target = 'Both',
    [switch]$SkipDemo,
    [string]$BoxPcXsRoot,
    [string]$DemoRoot,
    [string]$GdkRoot = "${env:ProgramFiles(x86)}\Microsoft GDK\261000",
    [string]$MSBuild,
    [ValidateRange(1, 8)][int]$Jobs = [Math]::Min(8, [Math]::Max(1, [Environment]::ProcessorCount -shr 1))
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
if (-not $DemoRoot) {
    $DemoRoot = if ($env:XBOX_VOXEL_DEMO_ROOT) { $env:XBOX_VOXEL_DEMO_ROOT } else { Join-Path $projectRoot 'xbox-voxel-demo' }
}
$DemoRoot = (Resolve-Path -LiteralPath $DemoRoot).ProviderPath
if (-not $SkipDemo -or $Target -ne 'pc') {
    $MSBuild = & (Join-Path $DemoRoot 'tools/Resolve-MSBuild.ps1') -MSBuild $MSBuild
}

if (-not $SkipDemo) {
    Write-Host "--- [1/2] Building Xbox Voxel Demo game binaries ($Target) ---"
    & (Join-Path $DemoRoot 'build.ps1') -Target $Target -GdkRoot $GdkRoot -MSBuild $MSBuild -Jobs $Jobs
    if ($LASTEXITCODE -ne 0) {
        throw "Demo build failed ($LASTEXITCODE)."
    }
}

if ($Target -ne 'pc') {
    Write-Host "--- [2/2] Building Xbox Voxel Demo BoxPCXS title hooks ---"
    $hookArgs = @{ DemoRoot = $DemoRoot; MSBuild = $MSBuild; Jobs = $Jobs }
    if ($BoxPcXsRoot) { $hookArgs.BoxPcXsRoot = $BoxPcXsRoot }
    & (Join-Path $PSScriptRoot 'title_hooks\build.ps1') @hookArgs
    if ($LASTEXITCODE -ne 0) {
        throw "Title hooks build failed ($LASTEXITCODE)."
    }
}

Write-Host '=== xbox-voxel-demo-runner build_all complete ==='
