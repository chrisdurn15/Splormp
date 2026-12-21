# Drydock compartment art

These eight illustrations define the base appearance of Splormp’s ship parts. Give each new compartment one primary category based on its function. Categories organize the catalog without restricting where parts can attach.

| Category | Base compartment | Grid size |
|---|---|---|
| Command | [Cockpit](cockpit.png) | 1×1×1 |
| Storage | [Cargo hold](cargo.png) | 1×1×1 |
| Power | [Reactor](reactor.png) | 1×1×1 |
| Propulsion | [Fusion engine](engine.png) | 1×1×1 |
| Weapons | [Twin autocannon](autocannon.png) | 1×1×1 |
| Weapons | [Missile pod](missiles.png) | 1×1×1 |
| Weapons | [Railgun](rail.png) | 2×1×1 |
| Weapons | [Beam projector](beam.png) | 2×1×1 |

Every part will support upgrades. Keep the base illustration and category separate from any future upgrade state. Leave the mechanics and visual changes open for later design.

[Editable Blender library](../blender/README.md) · [In-game orbit view](../orbit.png) · [In-game hangar](../hangar.png)

## Weapons

| 01 · Twin autocannon · 1×1×1 | 02 · Missile pod · 1×1×1 |
|---|---|
| [![Two recessed barrels](autocannon.png)](autocannon.png) | [![Four launch wells](missiles.png)](missiles.png) |
| Two roof stripes identify the rapid-fire gun from above. | Four squares echo the launch wells. They could dim as missiles leave. |
| **03 · Railgun · 2×1×1** | **04 · Beam projector · 2×1×1** |
| [![Inset parallel rails](rail.png)](rail.png) | [![Ruby lens and cooling fins](beam.png)](beam.png) |
| The long rails show the firing direction. Light could travel down them as the shot charges. | The lens sits behind an armored rim. The fins could glow as heat builds. |

Proposed placement rule: allow a neighbor on every face. If a block covers the firing port, mark the weapon as obstructed and disable firing until the player clears it. Keep all hardware within the grid, including the rails and lens. Bottom cells deploy legs like any other compartment.

## Starter compartments

| Command · Cockpit | Storage · Cargo hold |
|---|---|
| [![Cockpit](cockpit.png)](cockpit.png) | [![Cargo](cargo.png)](cargo.png) |
| **Power · Reactor** | **Propulsion · Fusion engine** |
| [![Reactor](reactor.png)](reactor.png) | [![Engine](engine.png)](engine.png) |

[Assembled ship](drydock.png) · [Landing gear deployed](drydock-landed.png) · [Construction rules](../design.md#ship-construction-rules)

These paintings guide the finish. Use grid dimensions for the models and preserve every mount even where the artwork omits a connector.
