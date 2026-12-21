# Splormp local handoff

Open the repository root in local Codex. The active project is [Unreal/Splormp.uproject](Unreal/Splormp.uproject). The root README and project.godot describe the earlier Godot game. Preserve that playable reference and its assets. The previous visibility issue is resolved.

Read [GAME_DESIGN.md](GAME_DESIGN.md) for design decisions and [Unreal/README.md](Unreal/README.md) for the original setup, controls and test commands. The owner is learning programming. Explain changes briefly in plain English, give exact controls for testing and distinguish concept art, portable renders and actual editor captures.

## First local session — build before expanding scope

1. Run `git status --short --branch` and check the current commit. Preserve local edits including work from other agents. The Unreal baseline is commit `1cd7797`. Work from the latest checkout.
2. Verify the actual Windows installation. The owner reports Unreal 5.9, VS Code and Blender 5.3 on a Ryzen 7 7700X, RX 9070 XT 16 GB and 32 GB RAM. The project declares **5.6**. Check the installed engine's `Engine/Build/Build.version` and editor executable. VS Code is an editor. Check for the engine-compatible MSVC x64 toolchain, Windows SDK and C++ game development components via Visual Studio Installer or vswhere.
3. If the versions differ, preserve the original in Git and test the installed engine on a local branch. Use Unreal's **Switch Unreal Engine version** for a Launcher install or use the verified engine's build script directly. Keep upgrades separate from gameplay changes. Report actual versions and errors. Avoid guessing a toolchain version or requiring a second engine install preemptively.
4. Close the editor for the first full build. In PowerShell from the repo root, set `$UE` to the verified engine folder. This example shows the original location. The direct build does not require an existing solution.

```powershell
$UE = 'C:\Program Files\Epic Games\UE_5.6'
$Project = (Resolve-Path '.\Unreal\Splormp.uproject').Path
Get-Content "$UE\Engine\Build\Build.version"
& "$UE\Engine\Build\BatchFiles\Build.bat" SplormpEditor Win64 Development "-Project=$Project" -WaitMutex
if ($LASTEXITCODE -eq 0) {
    & "$UE\Engine\Binaries\Win64\UnrealEditor.exe" $Project
}
```

5. Fix the first actionable compiler or module error and rebuild. Check `Unreal/Saved/Logs` and the UnrealBuildTool log path printed during compilation. The editor opens on an empty Entry map by design. Press Play and click the viewport. Verify the HUD is visible.
6. Record the engine version, build result, in-editor checks and any remaining blockers. Update Unreal/README.md once locally verified. Keep generated Binaries, Intermediate, DerivedDataCache, Saved, IDE files and machine paths out of commits.

## Acceptance checks

- Start paused above Rime at 350 km. Keep the preplanned burn untouched. Press Enter, then T three times for 3,600×. Pause with Space near six simulated hours. Verify roughly 40,000 km altitude and a change in apparent diameter from 143° to 16°. Reset with R.
- Test A/D turning and opposed jets, Tab cruise/planning, W/S burn size, Shift fine input, X clear and M cargo fit. Turning alone should spend no main fuel. Check the seventh block joins flush. Capture both modes at 2560×1440 if available.
- The portable C++ tests passed in Linux. The Windows editor build and Play session were unverified at handoff. Recheck the orbit test after physics changes. In an x64 Developer PowerShell from the repository root run the following in a temporary folder.

```powershell
$TestSource = (Resolve-Path '.\Unreal\Tests\Orbit.cpp').Path
Push-Location $env:TEMP
try {
    cl.exe /std:c++17 /EHsc /Fe:SplormpOrbitTest.exe $TestSource
    if ($LASTEXITCODE -eq 0) { .\SplormpOrbitTest.exe }
} finally { Pop-Location }
```

## Where to work

- [SplormpOrbit.h](Unreal/Source/Splormp/SplormpOrbit.h) owns double-precision orbital state in kilometres, seconds and tonnes. Keep forecast and flight on the same solver. Keep Unreal centimetres at the presentation boundary.
- [SplormpView.h](Unreal/Source/Splormp/SplormpView.h) draws a temporary software image. [OrbitMode.cpp](Unreal/Source/Splormp/OrbitMode.cpp) handles input, HUD, texture upload and time warp. [Frames.cpp](Unreal/Tests/Frames.cpp) renders without Unreal.
- First visual milestone after the build is a native 3D modular ship, camera and planet in Unreal. Preserve the flight test during replacement. Compare with the [art target](docs/flight/maneuver-concept.png) and [current scale study](Unreal/Scale.jpg). Check silhouette, angular size, performance and HUD readability in motion.
- Reuse [Blender sources](docs/blender/README.md) and [ship meshes](art/drydock/modules.glb) where useful. Inspect scale, axes and sockets before importing. Keep source assets editable. The Godot gameplay scripts document older experiments and are available for reference.
