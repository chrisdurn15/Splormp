# Splormp | First Orbit

Open project.godot in Godot 4.7.2, wait for import and press F5. Keyboard and mouse prototype. The name is provisional.

![Hangar](docs/hangar.png)
![Surface](docs/surface.png)

## First flight

1. Press G to compare the three hulls. Select 1–3 for a cosmetic change. Press L while paused at Rime.
2. Walk right with D for about half a second. Hold E beside the ore for one second. Walk back left and press L within 2 m of the ship. Two samples in one excursion also reduce dry mass. Z toggles globe view.
3. Stay longer to fight. Aim with the mouse and hold left click. The ship has a short range defensive turret. Mining accelerates spawning. The cap is 32.
4. After launch press M to return to navigation, then hold Up to add about 1.8 km/s. Tune with Shift and arrow keys until the gold marker predicts Cinder. Enter commits. T cycles warp speeds. Arrival pauses automatically. Press L for capture and repeat the expedition. R rolls a fresh system.
5. S toggles a simplified outward sail force. X clears a plan. Space pauses or resumes. Avoid crossing the star or leaving the chart limit.

## Learning the code

In main.gd, p means position and v means velocity. planet() moves each world on a circular orbit. step() advances the ship by a small amount of time, using half a gravity kick on each side of the movement. Both the dotted forecast and the live simulation call that same function. Changing MU changes the star's gravity. Try altering the spawn interval in surface() for a simpler first edit.

Run godot --headless --import then godot --headless -s check.gd. The smoke test walks, mines, launches, burns and checks the Cinder encounter. With graphics enabled the test also writes screenshots to user://.

## Art register

All eight OBJ models and their corresponding MTL files come from [Kenney Space Kit 1.0](https://kenney.nl/assets/space-kit) via [this pinned mirror](https://github.com/ETdoFresh/kenney.nl/tree/45df48c4d45f8716216b1a9e22df0b69cd9f5932/space-kit-1.0/Models). CC0, see art/License.txt.

| Files | Use |
|---|---|
| spaceCraft1, spaceCraft3, spaceCraft5 | Scrapper, Ranger and Research hulls |
| astronaut and Textures/astronaut.png | Pilot |
| robot | Hangar display |
| alien and Textures/alien.png | Hangar display |
| rocksOre | Deposits |
| satelliteDish | Hangar prop |

The map, stars, spherical ground, trajectory and interface use Godot drawing primitives and the engine font. The hangar is a model comparison. Its display companions are not selectable pilots.

## Boundaries

Only stellar gravity and planar motion are simulated. Capture and launch use simplified fuel costs. Liftoff and the ship view are cinematic. The forecast samples the next 88,000 seconds. Atlas is a map target only. The planets have spherical collision surfaces and fresh deposits each visit. Memory lasts until closing the game. No save, ship editor, mech, space combat, mobile controls or exported build yet. See docs/design.md for longer-term decisions.

## Art studies

Press V from navigation to pause and inspect a small 3D diorama. Use 1–3 to switch, left/right to orbit, Z for close-up and V or Escape to resume.

![Frostline](docs/style0.png)
![Red Basin](docs/style1.png)
![Night Shift](docs/style2.png)

All use the same terrain seed and Kenney spaceCraft1. Red Basin uses the original astronaut and recolored hull. Frostline and Night Shift sample the hull into blocks and use a simple block suit. Terrain, suit and deposits use Godot primitives. No additional downloads. To regenerate the captures run godot styles.tscn -- --styles.

## Surface scale

Rime has a 72 m gameplay radius and Cinder has a 108 m radius. Walking at 3.6 m/s takes about 2 min 6 s and 3 min 9 s respectively for a full great circle. Z pauses the surface while showing the globe. The rifle uses instant hits with a 10.5 m surface range and a tracer ending at a target or the ground. Deposits are streamed locally and only persist during the current landing.

## Playable voxel surfaces

The flight map and hangar use the original controls. Press L at Rime to try the ice palette. Cinder uses the purple palette. Walk with WASD and fire independently with the mouse. The helmet visor points forward and the pack is on the back.

![Rime seekers](docs/surface.png)
![Cinder skitters](docs/cinder.png)

The landed hull uses the selected CC0 Kenney ship converted to blocks. The articulated pilot, hovering seekers, six-legged skitters and ore clusters use colored Godot primitives in actor.gd. The regolith shader shades the existing spherical surface. Both enemies still share pursuit and damage rules.

### Combat pass

The surface camera spans 16 m vertically. Seekers and skitters approach from randomized offscreen points 12–21 m away with varied speeds. The rifle has a flash, recoil and a synthesized report. Both turret and rifle kills trigger debris, a shock ring and a second sound. The counter includes both. Ice seams and glowing fissures are cosmetic.

The smoke test checks offscreen spawning before placing four targets in a repeatable arrangement for screenshots. It supplies an aim point and simulates a mouse press on each planet.

## Flight and field notes

Hold left click to face your shots while moving independently with WASD. Look northeast of touchdown for a broken receiver on Rime or a gate on Cinder. Approach to read its transmission. The scenery is decorative and offers no ballistic cover.

After mining, return within 2 m of the ship and press L. Space skips liftoff. The ship view pauses simulation and shows the selected hull with a stylized planet when inside an encounter zone. Use the arrow keys to turn it and M to return to navigation. O opens the view from the map. No fuel is used by the inspection camera.

![Ascent](docs/ascent.png)
![Ship view](docs/orbit.png)
