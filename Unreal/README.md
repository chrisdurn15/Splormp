# Splormp • Rime departure

This is a separate Unreal Engine 5.6 C++ prototype. The original Godot game is unchanged. This first experiment tests distant scale, the compass and modular silhouettes. It runs a portable CPU drawing study inside an Unreal HUD on the empty Entry map. The viewport is blank until you press Play. Expect simplified procedural colors and a lower frame rate than a native GPU scene. There are no imported meshes or finished materials.

## Windows setup

1. Install [Epic Games Launcher](https://store.epicgames.com/download) and select Unreal Engine → Library → Engine Versions. Install **5.6.x**. The standard binary install is sufficient.
2. Install [Visual Studio 2022 Community](https://visualstudio.microsoft.com/vs/older-downloads/) 17.14 with **Game development with C++**, MSVC v143 x64/x86 build tools and a Windows 10 or 11 SDK (10.0.22621 or newer). See [Epic's setup guide](https://dev.epicgames.com/documentation/en-us/unreal-engine/setting-up-visual-studio-development-environment-for-cplusplus-projects-in-unreal-engine?application_version=5.6).
3. Extract the project first. Right-click Splormp.uproject → Show more options → Generate Visual Studio project files. If missing, launch Unreal once and use Switch Unreal Engine version to associate 5.6.
4. Open Splormp.sln. Set **Development Editor** and **Win64**. Right-click the Splormp game project and choose Build. Open Splormp.uproject, press Play and click inside the viewport. Use Shift+F1 to release the mouse.

## First flight

You begin paused in a circular orbit 350 km above Rime. The gold plan is a prograde impulse to raise the far side of your orbit to about 40,000 km altitude. Hit **Enter** once, then **T three times** for 3,600×. After about six seconds of simulation playback press **Space**. Rime should span roughly 16 degrees of sky. Slower frames can extend the playback. Press **R** to repeat.

![Portable camera renders at departure, 30 minutes and 6 hours, without Unreal HUD](Scale.jpg)

The camera tracks the limb near the planet and progressively turns toward its center. Vertical field of view stays at 60 degrees. The ship uses a fixed-size orthographic projection over a perspective planet. The star field and sun are illustrative. The camera renders above are generated from Tests/Frames.cpp, with a small yaw angle to show the joins.

| Key | Action |
| --- | --- |
| A / D | Rotate relative to the local tangent. White jets indicate input. |
| Tab | Switch between planning and cruise. A pending burn is retained. |
| W / S | Increase or decrease planned impulse while planning. Hold left Shift for fine control. |
| X / Enter | Clear or execute the planned burn. The inset previews six hours, clipped at the edge. |
| Space / T | Pause or resume at 1× / cycle pause, 1×, 60×, 600×, 3,600× |
| M | Toggle one flush cargo block on the starboard side for a visual fit test. |
| R | Restore the departure scenario. |

## Scope and tests

SplormpOrbit.h contains a replaceable two-body solver using double precision, km, seconds and tonnes. FlightPlan selects the solver for prediction and live motion. No external BRUTAL code or KSA files are used. A future adapter would need authorized standalone API access. The model handles a single spherical primary, planar motion, instant burns and propellant use. It stops on contact. It does not simulate atmosphere, angular inertia, cargo mass changes or surface physics. No Godot features have been ported beyond the flight study.

Run these from Unreal with a C++17 compiler. Frames emits three consecutive binary PPM images. The tests do not require Epic's tools or validate the Unreal wrapper.

```sh
g++ -std=c++17 -O2 Tests/Orbit.cpp -o /tmp/orbit && /tmp/orbit
g++ -std=c++17 -O2 Tests/Frames.cpp -o /tmp/frames && /tmp/frames > /tmp/flight.ppm
```
