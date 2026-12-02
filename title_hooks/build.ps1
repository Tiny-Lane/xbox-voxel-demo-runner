#Requires -Version 7.0
[CmdletBinding()]
param(
    [string]$BoxPcXsRoot,
    [string]$DemoRoot,
    [string]$MSBuild = "$env:ProgramFiles\Microsoft Visual Studio\18\Insiders\MSBuild\Current\Bin\amd64\MSBuild.exe"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$runnerRoot = Split-Path -Parent $PSScriptRoot
$projectRoot = Split-Path -Parent $runnerRoot

if (-not $BoxPcXsRoot) {
    $BoxPcXsRoot = if ($env:BOXPCXS_ROOT) { $env:BOXPCXS_ROOT } else { Join-Path $projectRoot 'boxpcxs' }
}
if (-not $DemoRoot) {
    $DemoRoot = if ($env:XBOX_VOXEL_DEMO_ROOT) { $env:XBOX_VOXEL_DEMO_ROOT } else { Join-Path $projectRoot 'xbox-voxel-demo' }
}
$BoxPcXsRoot = (Resolve-Path -LiteralPath $BoxPcXsRoot).ProviderPath
$DemoRoot = (Resolve-Path -LiteralPath $DemoRoot).ProviderPath

if (-not (Test-Path -LiteralPath (Join-Path $BoxPcXsRoot 'common\title_hooks_abi.h') -PathType Leaf)) {
    throw "Missing BoxPCXS ABI header under: $BoxPcXsRoot"
}
if (-not (Test-Path -LiteralPath (Join-Path $DemoRoot 'hook_client.h') -PathType Leaf)) {
    throw "Missing demo hook_client.h under: $DemoRoot"
}
if (-not (Test-Path -LiteralPath $MSBuild -PathType Leaf)) {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path -LiteralPath $vswhere -PathType Leaf) {
        $found = & $vswhere -latest -prerelease -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\amd64\MSBuild.exe' | Select-Object -First 1
        if ($found) { $MSBuild = $found }
    }
}

& $MSBuild (Join-Path $PSScriptRoot 'Hooks.vcxproj') /nologo /m /v:minimal /t:Build /p:Configuration=Release /p:Platform=x64 "/p:BoxPcXsRoot=$BoxPcXsRoot" "/p:DemoRoot=$DemoRoot"
if ($LASTEXITCODE -ne 0) {
    throw "xbox_voxel_demo_hooks build failed ($LASTEXITCODE)."
}
