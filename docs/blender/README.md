# Drydock models

Open [Drydock.blend](Drydock.blend) in Blender 4.3 or later to edit the parts. The library contains eight separate compartment meshes and a landing leg. The models use vertex colors. Godot adds chipped enamel, lighting and amber highlights at runtime.

## Editing a part

1. Select the object by name and enter Edit Mode. Keep the object name, origin, vertex colors and one-unit grid intact. The two long weapons span two cells. In Blender the muzzle points toward negative Y and Z is up.
2. Save the Blender file. Export the whole library using File → Export → glTF 2.0, with GLB format, +Y Up, mesh vertex colors and no compression. Replace [modules.glb](../../art/drydock/modules.glb). Keep one mesh object per part, with no parent and no unapplied rotation or scale. Godot uses each mesh at its own grid position and ignores the display layout.
3. Open the project in Godot. After import, press F5 and then O to inspect the ship. Turn with the arrow keys and zoom with the wheel. Use the bracket keys to test the port and starboard fittings.

## Rebuilding the original library

[build.py](build.py) is the procedural source. Running the following command from the repository root overwrites both the editable Blender file and the exported GLB. Commit or back up hand edits first.

```sh
blender -b --factory-startup --python-exit-code 1 -P docs/blender/build.py
godot --headless --import
godot --headless -s check_ship.gd
```

[hardpoints.gd](../../hardpoints.gd) assembles the ship. Each of the current layouts is one deck high. Each occupied cell receives a landing leg that retracts on launch. The two side mounts preview optional parts. A full construction editor and gameplay effects for fittings are still pending.

## Pilot variants

[Pilots.blend](Pilots.blend) contains four suits. Each uses 14 rigid meshes for the helmet, chest and paired upper arms, forearms, gloves, thighs, shins and boots. Keep their names and pivot origins when editing. The Godot rig supplies the animation, rifle, recoil and hand placement. The first UV coordinate controls edge wear.

Export the entire pilot library to [pilots.glb](../../art/drydock/pilots.glb) with the same settings as the ship and include UVs. To rebuild the original files, use the commands above with `pilots.py` and `check_pilots.gd` in place of `build.py` and `check_ship.gd`. Regeneration replaces both pilot files. Running the pilot check with a graphical display also saves the comparison renders.
