# Surface arsenal

![A Needler with Siphon beside the pilot on Rime](loot.png)

The Relay carbine stays with you. Walk within 1.9 m of a yellow crate and press **F** to equip its weapon. Taking another crate replaces the previous find. **Q** switches between the carbine and your find.

## Weapons

Each shot hits one target. Aim width is the tolerance on either side of the crosshair line at default zoom. Wider values help with moving targets. Fire rates below are before flux or mods.

| Weapon | Damage | Shots/sec | Range | Aim width | Best use |
|---|---:|---:|---:|---:|---|
| Relay carbine | 1 | 5.56 | 10.5 m | 17 | Reliable starter |
| Rivet SMG | 1 | 11.76 | 6 m | 16 | Clear a rush near the drill |
| Pile driver | 3 | 1.92 | 10.5 m | 12 | Pick off armored enemies early |
| Breach cannon | 3 | 2.78 | 4.8 m | 38 | Catch a fast enemy at close range |
| Arc pistol | 2 | 3.85 | 8 m | 22 | Pair with Hardpoint for one-shot elite kills |
| Needler | 1 | 8 | 10.5 m | 10 | Thin a distant wave with precise fire |

## Modifiers

Each dropped weapon comes with one fixed modifier. The five weapons and six modifiers roll independently with equal weights, giving 30 combinations.

| Modifier | Effect while using that weapon |
|---|---|
| Overclock | Shortens the interval between shots by 20% |
| Hardpoint | Adds 1 damage per shot |
| Tracker | Widens aim tolerance by 10 logical pixels |
| Salvager | Adds 1 XP to each enemy you kill |
| Siphon | Repairs 2 suit points per kill |
| Magnet | Extends automatic XP collection from 2.5 to 5 m |

## First balance pass

- Green shards give 1 XP for a regular enemy or 3 for an elite. Turret kills also drop loot. Weapon kill bonuses apply only to player shots.
- Level 2 takes 8 XP. Each subsequent level costs 4 more than the last. Excess XP carries over. Leveling repairs up to 20 suit points, capped at 100.
- Regular enemies have a 9% weapon chance and elites have 25%. After nine kills without a weapon, the next kill guarantees one.
- XP, level and equipped gear travel with you until death or reset. Uncollected items disappear on departure. Only the newest 96 uncollected items remain on the ground.
- For tuning, see [weapon stats](../arsenal.gd) and [drop rules](../loot.gd). Run Godot with `--headless --script check_loot.gd` to test the loop.

## Next playtest

Try defending a drill with the SMG and then the Pile driver. Track how often you switch back to the carbine, and whether you leave cover for a crate. If the weapons still feel too similar, try piercing shots on the Pile driver and a short cone of pellets on the Breach cannon before adding more guns.
