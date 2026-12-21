# Splormp | First Orbit

Open project.godot in Godot 4.7.2, wait for import and press F5. Keyboard and mouse prototype. The name is provisional.

Press **N** on the navigation map for five third-person flight views. Switch with **1–5**. [Compare screenshots and controls](docs/flight/README.md)

## Drydock ship

The navigation screen shows your selected ship beside the forecast. The small ring on the chart marks its precise position. [Opening map](docs/drydock-map.png)

Press **O** on the map to inspect the 3D ship. Rotate with the arrow keys and zoom with the wheel. **[** and **]** cycle the two side mounts independently in orbit and on the ground. Press **M** to return to navigation. **G** opens three preset builds.

[Editable Blender models and export instructions](docs/blender/README.md) · [Ship art references](docs/ships/README.md) · [Godot runtime model](art/drydock/modules.glb)

Godot loads the GLB directly. Blender is optional. The pilot and ship share the enamel shader. Earlier study images and videos below show previous builds.

## Chart looks

On the navigation map, **C** cycles the chart look and **0–5** pick one: Classic, Blueprint, Orrery, Scope, Holo Deck and Storybook. Only the drawing changes. Orbits, burns and intercepts work the same in each. The looks live in [chart.gd](chart.gd).

![All six chart looks](docs/charts/all.png)

## Drydock pilot

Press **L** to land. Move with **WASD** and hold the left mouse button to aim and fire while strafing.

Press **P** on foot to cycle through Prospector, Strider, Bulwark, Diver and the original Drydock suit. The selection lasts across landings in this session. Only appearance changes.

![Four playable Blender suits](docs/pilot-lineup.png)

[Rear views](docs/pilot-backs.png) · [Editable Blender file](docs/blender/Pilots.blend)

![Front and rear views of the playable exoskeleton](docs/drydock-pilot.png)

The opaque visor leaves the pilot’s species open. The helmet, chest, arms, gloves, legs and boots use separate meshes in [exosuit.gd](exosuit.gd). The gloves follow the rifle through recoil. Individual equipment swapping and suit upgrades are future work.

Run `godot --headless -s check_suit.gd` to test articulation. With a graphical display, omit `--headless` to save front and rear views and a surface screenshot under `user://`.

## Surface loot

Walk near green shards for XP. Press **F** by a yellow crate to take its weapon and **Q** to switch back to the starter. [Weapon and modifier catalogue](docs/arsenal.md)

## Resolution testing

Run the game in a separate window. If Godot embeds it in the editor, turn off Embed Game in the Game panel and restart with F5.

- F10 switches to 2560 × 1440 on a display with room for the window, or fullscreen on a 2560 × 1440 desktop. Press F10 again to return.
- F11 toggles native fullscreen. F3 toggles the resolution and FPS display.
- The initial desktop window is 1280 × 720. The 960 × 540 project dimensions are logical layout coordinates. Canvas Items mode renders the world and interface at window resolution with 16:9 framing. Pixel-art filters still deliberately group pixels.

[Full-size 1440p surface screenshot](docs/surface-1440.png)

For the automated display check, use a dedicated graphical test session with a pointer and space for a QHD window. Running Godot with `--script check_display.gd` moves the test pointer, fires at an enemy and checks window restoration.

![Hangar](docs/hangar.png)
![Comic rifle impact](docs/comic.gif)

Press 3 on foot for Comic. I toggles the comic lettering, muzzle flash, tapered tracer, hit burst and 42 ms kill pause. Elite kills get KRAK! Other kills can trigger POW! or BLAM! after five kills. A three-second cooldown keeps words from stacking. Recoil and firing pitch vary with the weapon. Press K on foot to toggle the 120 ms directional shake in the eight render styles. The HUD and aiming calculations stay fixed. [Watch with sound](docs/comic.mp4). This staged preview runs at 30 frames per second with the game’s synthesized sounds mixed at fixed pitch. Run Godot with `--script check_impacts.gd` to test hit timing and write the frames to the Godot user data folder.

## First flight

1. Press G to compare the three hulls. Select 1–3 for a cosmetic change. Press L while paused at Rime.
2. Walk right with D for about half a second. Hold E beside the ore for one second. Walk back left and press L within 2.75 m of the ship. Mining titanium reduces dry mass at launch. Z toggles globe view.
3. Stay longer to fight. Aim with the mouse and hold left click. The ship has a short range defensive turret. Mining accelerates spawning. The cap is 32.
4. After launch press M to return to navigation, then hold Up to add about 1.8 km/s. Tune with Shift and arrow keys until the gold marker predicts Cinder. Enter commits. T cycles warp speeds. Arrival pauses automatically. Press L for capture and repeat the expedition. R rolls a fresh system.
5. S toggles a simplified outward sail force. X clears a plan. Space pauses or resumes. Avoid crossing the star or leaving the chart limit.

## Learning the code

In main.gd, p means position and v means velocity. planet() moves each world on a circular orbit. step() advances the ship by a small amount of time, using half a gravity kick on each side of the movement. Both the dotted forecast and the live simulation call that same function. Changing MU changes the star's gravity. Try altering the spawn interval in surface() for a simpler first edit.

Run godot --headless --import then godot --headless -s check.gd. The smoke test walks, mines, launches, burns and checks the Cinder encounter. With graphics enabled the test also writes screenshots to the Godot user data folder.

## Art register

The eight legacy OBJ models and their corresponding MTL files come from [Kenney Space Kit 1.0](https://kenney.nl/assets/space-kit) via [this pinned mirror](https://github.com/ETdoFresh/kenney.nl/tree/45df48c4d45f8716216b1a9e22df0b69cd9f5932/space-kit-1.0/Models). CC0, see art/License.txt.

| Files | Original use |
|---|---|
| spaceCraft1, spaceCraft3, spaceCraft5 | Scrapper, Ranger and Research hulls |
| astronaut and Textures/astronaut.png | Pilot |
| robot | Hangar display |
| alien and Textures/alien.png | Hangar display |
| rocksOre | Deposits |
| satelliteDish | Hangar prop |

The map, stars, spherical ground, trajectory and interface use Godot drawing primitives and the engine font. The hangar uses the Drydock meshes.

## Boundaries

Only stellar gravity and planar motion are simulated. Capture and launch use simplified fuel costs. Liftoff and the ship view are cinematic. The forecast samples the next 88,000 seconds. Atlas is a map target only. Surface movement follows the generated terrain mesh. Memory lasts until closing the game. No save, ship editor, mech, space combat, mobile controls or exported build yet. See docs/design.md for longer-term decisions.

## Art studies

Press V from navigation to pause and inspect a small 3D diorama. Use 1–3 to switch, left/right to orbit, Z for close-up and V or Escape to resume.

![Frostline](docs/style0.png)
![Red Basin](docs/style1.png)
![Night Shift](docs/style2.png)

All use the same terrain seed and Kenney spaceCraft1. Red Basin uses the original astronaut and recolored hull. Frostline and Night Shift sample the hull into blocks and use a simple block suit. Terrain, suit and deposits use Godot primitives. No additional downloads. To regenerate the captures run godot styles.tscn -- --styles.

## Surface scale

Rime has a 72 m gameplay radius and Cinder has a 108 m radius. Walking at 3.6 m/s takes about 2 min 6 s and 3 min 9 s respectively for a full great circle. Z pauses the surface while showing the globe. The rifle uses instant hits with a 10.5 m surface range and a tracer ending at a target or the ground. Deposits are streamed locally. Only the emergency ice deposit replenishes on landing.

## Playable voxel surfaces

The flight map and hangar use the original controls. Press L at Rime to try the ice palette. Cinder uses the purple palette. Walk with WASD and fire independently with the mouse. The helmet visor points forward and the pack is on the back.

![Rime seekers](docs/surface.png)
![Cinder skitters](docs/cinder.png)

All surface presets use the same modular Drydock hull and articulated pilot. Seekers, skitters and ore clusters use colored Godot primitives in actor.gd. The regolith shader blends regional colors by elevation.

### Combat pass

The surface camera spans 16 m vertically. Seekers and skitters approach from randomized offscreen points 12–21 m away with varied speeds. The rifle has a flash, recoil and a synthesized report. Both turret and rifle kills trigger debris, a shock ring and a second sound. The counter includes both. Ice seams and glowing fissures are cosmetic.

The smoke test checks offscreen spawning before placing four targets in a repeatable arrangement for screenshots. It supplies an aim point and simulates a mouse press on each planet.

## Flight and field notes

Hold left click to face your shots while moving independently with WASD. Look northeast of touchdown for a broken receiver on Rime or a gate on Cinder. Approach to read its transmission. The scenery is decorative and offers no ballistic cover.

After mining, return within 2.75 m of the ship and press L. Space skips liftoff. The ship view pauses simulation and shows the selected hull with a stylized planet when inside an encounter zone. Use the arrow keys to turn it and M to return to navigation. O opens the view from the map. No fuel is used by the inspection camera.

![Ascent](docs/ascent.png)
![Ship view](docs/orbit.png)

## Planet generation

Each run picks a new seed. Revisit a planet in the same run to see the same terrain and depleted veins. The HUD shows region and elevation. Walk out of the flat landing zone to find ridges, valleys and a rimmed crater. Each face of the cube sphere shares boundary samples with its neighbors. The triangle lookup in terrain.gd places actors on the visible surface. Hills intercept rifle shots. Steep slopes are walkable and decorative rocks have no collision.

| Elevation | Rime | Cinder | Common deposit |
|---|---|---|---|
| Below −0.78 m | Glacial lakes | Ash basins | Ice |
| Middle | Frost plains | Ember flats | Titanium |
| Above 1.22 m | Ice spires | Basalt peaks | Flux crystal |

Hold E at cyan ice for 5 t of propellant on extraction. One ice is required and departure consumes 1 t. A gold titanium deposit unlocks a lighter frame for the run. Violet flux cuts the firing interval by 25 ms per crystal for this landing, up to three. Flux is spent when you leave.

Red artillery marks a strike with a ring. Step out within one second. Yellow chargers pause before rushing the position you occupied. Cyan burrowers leave a moving shadow and cannot be hit underground. Large purple elites take three hits. Regional spawn mixes vary. These roles can occur on either enemy chassis.

Run godot --headless -s check_planets.gd to verify two seeds on both worlds, cube seams, biome and resource coverage, crater occlusion and enemy actions.

## Hybrid surface preview

Land with L. H swaps the hybrid and classic rendering in place. Scroll for a closer look, or press Z to see the globe. These controls keep your landing and combat state. Switching styles does not pause the action.

![Rime in hybrid mode](docs/hybrid-rime.png)
![Cinder in hybrid mode](docs/hybrid-cinder.png)
![Hull and suit close-up](docs/hybrid-detail.png)

The original hybrid preset uses an angled orthographic camera, the original low-poly Kenney hull with procedural safety stripes, and the articulated block characters. The terrain uses a limited palette. A screen shader samples the 3D view on a 480 by 270 grid and adds ink edges and dithering. The HUD and combat feedback remain at full viewport resolution. The map, hangar, ship view and V studies keep their previous styles.

[Classic Rime comparison](docs/classic-rime.png) • [Classic Cinder comparison](docs/classic-cinder.png)

## Surface comparison and ship mounts

The landed hull is now 175% of its previous size. Press T on foot to cycle ground treatments and Y to cycle mineral models independently. Both return you to hybrid rendering. H still switches rendering modes. Locations, mining rewards and enemies are unchanged when you switch.

| Combination | Rime | Cinder |
|---|---|---|
| Original fractures and pillars | [View](docs/surfaces/look00.png) | [View](docs/surfaces/look10.png) |
| Drifts and outcrops | [View](docs/surfaces/look01.png) | [View](docs/surfaces/look11.png) |
| Strata and veins | [View](docs/surfaces/look02.png) | [View](docs/surfaces/look12.png) |
| Both mounts occupied | [View](docs/surfaces/pods0.png) | [View](docs/surfaces/pods1.png) |

On the surface and in orbit, [ and ] cycle each side between empty, cargo hold, twin autocannon, missile pod, railgun and beam projector. These are visual fittings retained through launch and the ship view. They do not affect combat, mass or storage. The starter hull has four independent meshes. The comparison renders use the same landing coordinates and seed 721. Run godot --headless -s check_styles.gd for the comparison and fitting checks.

## Live surface render comparison

Press L to land, then 1–8 to swap rendering while playing. The default is 3 with blended drifts and strata and mineral outcrops. T and Y still change ground and minerals separately. H toggles the older voxel view. The number keys retain their ship selection function in the hangar.

[Compare all eight on Rime](docs/renders/rime.jpg) · [Compare all eight on Cinder](docs/renders/cinder.jpg)

| Key | Rendering | Rime | Cinder |
|---|---|---|---|
| 1 | Hybrid · prior pixel grid and ink | [View](docs/renders/render0-1.png) | [View](docs/renders/render1-1.png) |
| 2 | Miniature · soft focus around the edges | [View](docs/renders/render0-2.png) | [View](docs/renders/render1-2.png) |
| 3 | Comic · bold ink and cel shading | [View](docs/renders/render0-3.png) | [View](docs/renders/render1-3.png) |
| 4 | Gouache · warm wash and brush grain | [View](docs/renders/render0-4.png) | [View](docs/renders/render1-4.png) |
| 5 | Facets · flat triangle lighting | [View](docs/renders/render0-5.png) | [View](docs/renders/render1-5.png) |
| 6 | Nightfall · suit light and glowing seams | [View](docs/renders/render0-6.png) | [View](docs/renders/render1-6.png) |
| 7 | Handheld · dithered 320 by 180 sampling | [View](docs/renders/render0-7.png) | [View](docs/renders/render1-7.png) |
| 8 | Field Sketch · crosshatching and spot colors | [View](docs/renders/render0-8.png) | [View](docs/renders/render1-8.png) |

The screenshots use seed 721 and the same frozen composition per planet. Two enemies are staged and the HUD is replaced with a caption. To reproduce the captures, run Godot with `--script check_renders.gd` after project import. Images go to the Godot user data folder.
