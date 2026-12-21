# Design direction beyond First Orbit

## Ship construction rules

[Weathered Drydock with landing gear deployed](ships/drydock-landed.png) is the current art reference. Use chipped navy enamel, copper wear at edges, dark glass and amber lights. Recess the illustrated raised grille to preserve flush joins.

Every bottom compartment gets landing gear regardless of type or orientation. For each vertical grid column, deploy a telescoping leg from the lowest occupied cell. A long module can support several legs. Recalculate after edits, rotation or separation for each independent ship. Stow legs fully flush in flight and keep all mounting faces available.

Use one cube size and two rectangular sizes on a common grid. The proposed dimensions are 1×1×1, 2×1×1 and 3×1×1 in any axis orientation. Each exposed unit square on every face accepts the same recessed mount. All joins must be completely flush. Keep glass, armor, vents, engine hardware and trim within the block volume. These rules override any conflicting details in older art.

[Compare four art styles on the same four-cube starter ship](ships/grid.md)

Players choose where every part goes. Every module, including an engine, accepts another module on any of its six faces. Use the same recessed square connector dimensions and alignment on every part. Snap faces flush and hide hardware at joined surfaces. Keep mounts on the outer faces available for further expansion. Allow asymmetric and unbalanced builds. Preview interference, covered hatches, blocked exhausts and unwanted rotation before launch. Let the player decide how to handle them.

Start with four separate compartments. Use simple whole-tonne dry masses and show current loaded mass beside each part. These first tuning values are provisional.

| Compartment | Dry mass | Visual cue |
|---|---:|---|
| Cockpit | 2 t | Blunt nose and broad flat glass |
| Cargo | 1 t | Inset loading hatch |
| Reactor | 3 t | Recessed cooling fins with a thin amber slit |
| Engine | 2 t | Layered graphite shields and angular exhaust vanes |

Use sharp planar armor within each module's footprint so neighbors can sit flush. Keep a consistent palette across the ship, subtle alignment marks and narrow dark seams. The first studies used ivory and graphite. Use geometry to identify compartments at gameplay zoom. Reference concepts show different arrangements. The shared connector standard takes precedence over illustrative variations.

[Breakwater, compact](ships/breakwater.png) · [Crosswind, wide](ships/crosswind.png) · [Highwater, stacked](ships/highwater.png)

### Ship art studies

| Concept | Visual direction |
|---|---|
| [Cinnabar](ships/cinnabar.png) | Inked red enamel with a cream stripe along the centerline |
| [Sounding](ships/sounding.png) | Hand-painted blue armor, amber lights and a raised cockpit |
| [Afterimage](ships/afterimage.png) | Purple pixel art with mint markings and lime exhausts |
| [Saltglass](ships/saltglass.png) | Muted jade armor and a tall, vented reactor |

### Moving parts and trimming engines

In the ship editor, pick up any installed module, rotate it and place it on another free face, including a face on an engine. A loaded hold moves with its contents. Preview the proposed center of mass, thrust line and torque before committing. Cancel restores the original assembly. Keep the same parts, payload and fuel throughout a move.

Give every engine its own 0–100% throttle. Show each engine's actual thrust, total thrust and residual turn. Preserve the player's chosen ratios when adjusting the master throttle. Warn if a requested straight burn exceeds the available control range.

For example, put two equal forward engines one metre either side of the centerline. If a loaded hold shifts the center of mass 0.2 m to starboard, 60% starboard and 40% port give a straight burn with no other offsets. Moving the hold to the opposite side reverses the required split. Changing throttle trades available thrust for balance.

### Balance is the player's job

Show the center of mass, the active thrust line and the direction of any resulting turn. For parallel engines, the center of thrust is the thrust-weighted center of the active engines. A straight burn needs the thrust line to pass through the center of mass. For arbitrary engine orientations, sum each engine's torque about the center of mass as well as its force. Opposing engines can cause rotation even when net force is zero.

Update the preview during placement, rotation, loading, fuel use, throttle changes and separation. Show empty and loaded cases. Players can move cargo, reconfigure modules or adjust individual engines. Never silently move components or cancel torque.

**Crosswind example.** Put the cockpit and engine on the centerline, the cargo bay one metre left and the reactor one metre right. Assume parallel forward thrust and equal mounting height. Empty, the 8 t ship balances 0.25 m to the right of the thrust line. Adding 2 t of ore on the left centers the 10 t ship. Adding another 2 t shifts the center 0.17 m left and reverses the turn under thrust.

## Flight and separation

Move to patched conics with continuous position and velocity at sphere changes. Keep manual burns with plane crossing indicators for normal and antinormal assists. Track terrain clearance, vertical speed, lateral speed, local gravity, drag and available thrust. Arm automatic braking at the last safe stopping point with a margin for engine delay. Warn early if the ship cannot arrest descent. Terminal speed varies with altitude and is absent in vacuum.

Represent modules as connected parts with docking ports. Recompute connected groups after cutting a port. Only disconnected groups become independent assemblies. Each inherits the velocity at its own center of mass, including the parent’s rotation, before any separation impulse. Recompute mass, center of mass, accessible fuel, power and thrust for each. Preview both delta-v budgets before release. Retain the orbiting section's trajectory and require a low relative speed rendezvous. A surface cache keeps its coordinates. Never silently discard cargo. Try an orbital refinery and a detachable single-engine lander first. Leave room for walkable compartments, sealed doors, repairs and boarding actions.

Coasting leaves a detectable contact. Burns reveal propulsion. A planet can block line of sight unless a relay sees around it. Show who has sight of each contact. Pirate carriers launch swarms in a local moving frame with momentum preserved.

## Mech workshop

Test one chassis with two arms, locomotion, back and core slots. Every configuration consumes ship lift mass and bay space. Show power, heat, recoil and loaded escape margin while fitting parts.

| Build | Parts | Decision |
|---|---|---|
| Prospector | Tracks, drill, scattergun, hopper | Dump ore or abandon the hopper to escape |
| Sentinel | Braced legs, shield, cannon, turret | Anchor for recoil control and lose mobility |
| Courier | Light legs, grapple, pistol, jump pack | Spend propellant to retrieve a stranded module |

A shared quick-release mount lets a mining arm keep working on a battery while the pilot defends it. Recover it before departure or leave a beacon. Test whether players willingly sacrifice a costly component to save a run.

## Worlds and time

Generate a fresh galaxy seed per run. Build local sectors only on the chart. Inside a system retain its seed and changes. Store rare echoes with their original seed, equipment and exact locations. Death gradually reveals contradictory records. Research and story evidence persist. Abuse of time warp is a possible cause of the Signal. Endless survival remains viable.

Update civilizations lazily on return using a few states such as uninhabited, emerging, patrolled, fractured and ruined. Active worlds are rare. Landing may introduce the Signal. An orbital quarantine warning should let the player understand the risk. Signal encounters can reveal civil wars, machine corruption or ecosystem collapse.

Use variable compressed cube spheres with local gravity, zoom and persistent deposits. All landable worlds have hordes. Infested worlds peak fastest. Gas giants require specialized upgrades. Pilot a probe through resource clouds, balance payload against return fuel and rendezvous with the capsule. Rare working or derelict platforms precede player-built extraction infrastructure. Moons remain open. Exotic matter powers jumps. Fusion powers local engines.

## Landing and workshop revision

On atmospheric worlds, fly a safe entry until the ship settles near local terminal velocity within heat and attitude limits. Hand the remaining descent and braking to the computer. Terminal speed can still be fatal at touchdown. On airless worlds require a stable orbit, select a site and show the fuel reserve after landing. Default to automated descent with manual piloting available.

Keep dropped modules inert for now. Test active tools only if they create a meaningful choice, such as leaving a noisy drill running to divert a horde from the evacuation route at the cost of the drill.

Warp service notice — Your free trial expired 612 years ago. We have renewed it annually for your convenience.
