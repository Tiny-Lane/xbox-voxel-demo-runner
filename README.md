# xbox-voxel-demo-runner

Title-specific BoxPCXS runtime configuration, cooperative `BoxPcXsTitleHooksV1` plugin, and test manifest for [xbox-voxel-demo](https://github.com/Tiny-Lane/xbox-voxel-demo) running through [boxpcxs-runner](https://github.com/Tiny-Lane/boxpcxs-runner) on [boxpcxs](https://github.com/Tiny-Lane/boxpcxs).

Mirrors the thin title-adapter role: `xbox-voxel-demo` contains pure game source code only, while this repository holds BoxPCXS title hooks, `runner-manifest.json`, shader/material cache paths, and test result outputs.

## Layout

- `runner-manifest.json` -- declarative manifest for `boxpcxs-runner/run.ps1` (PC/Xbox binaries, `env_map`, shader inputs, modes, API probes, and exact GPU check contracts).
- `title_hooks/` -- builds `title_hooks/build/xbox_voxel_demo_hooks.dll` implementing `BoxPcXsTitleHooksV1` (CPU ISA, XMem, FFX resolution state, streaming alias globals, and display reservation hooks).
- `build_all.ps1` -- builds the sibling `xbox-voxel-demo` binaries plus `xbox_voxel_demo_hooks.dll`.
- `cache/` (gitignored) -- generated materials and translated `PCSHPK01` shader packs.
- `results/` (gitignored) -- structured run reports, telemetry, and screenshots.

## Build & Run

```powershell
# Build game binaries (sibling ../xbox-voxel-demo) and title hooks
pwsh -NoProfile -File build_all.ps1

# Translate shaders (supply pc_compat_shader_transcoder.exe from vicebox/tools/shader_cache_transcoder via -Transcoder or $env:PC_COMPAT_SHADER_TRANSCODER) and run a validation / performance suite
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Translate -Transcoder ../vicebox/tools/shader_cache_transcoder/target/release/pc_compat_shader_transcoder.exe -Mode standard
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Mode uma-tex-tiled -Present
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Mode uma-indirect-batch -Profile Performance
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Mode uma-hdr-alias -Profile Performance
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Mode uma-heavy-stress -Frames 60 -Dispatches 4 -Profile Performance

# Quick single-stage run (Xbox via BoxPCXS host, or add -SkipHost for native PC)
pwsh -NoProfile -File ../boxpcxs-runner/run.ps1 -Manifest ./runner-manifest.json -Action launch -Mode uma-tex-tiled -Present
```

## Companion Repositories

- [Tiny-Lane/boxpcxs](https://github.com/Tiny-Lane/boxpcxs) -- generic C++20 Xbox Series X|S (Scarlett / GDKX) to Windows x64 runtime compatibility layer
- [Tiny-Lane/boxpcxs-runner](https://github.com/Tiny-Lane/boxpcxs-runner) -- target-agnostic runner, diagnostic collector, offline PSO precompiler, and automated test framework
- [Tiny-Lane/xbox-voxel-demo](https://github.com/Tiny-Lane/xbox-voxel-demo) -- pure Windows/Xbox Scarlett deterministic 3D voxel workload and stress benchmark
- [Tiny-Lane/vicebox](https://github.com/Tiny-Lane/vicebox) -- Americas (`game_scarlett_master.exe` v1.0.2.1) runtime hooks (`BoxPcXsTitleHooksV1`), WPF launcher GUI, and isolated GPL-3.0 offline `PCSHPK01` shader transcoder
