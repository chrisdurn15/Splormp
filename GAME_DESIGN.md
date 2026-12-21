# Splormp — design handoff

Splormp is a working title. Build a PC-first, third-person space roguelike for Steam. The player starts short on fuel, survives dangerous resource expeditions and gradually discovers why the galaxy keeps falling apart. Space should feel vast, lonely and occasionally ridiculous. Mobile development is deferred.

## What exists

| Area | Current state |
| --- | --- |
| Unreal | A C++ study of one orbit around Rime. A software-rendered ship and planet sit inside an Unreal HUD. Windows compilation and play remain to be verified at handoff. |
| Flight | Planar two-body gravity, instantaneous burns, fuel expenditure, time warp, a six-hour planning inset and a surface contact stop. Cargo toggling and thruster puffs are visual only. |
| Godot | Earlier playable experiments include navigation, modular art, planetary traversal, combat, loot and ascent. These are references for the migration. |
| Future | Native Unreal meshes, materials, physical ship assembly, multi-body encounters, landing, combat and progression remain to be built in Unreal. |

## Visual direction

![Concept illustration of maneuver planning](docs/flight/maneuver-concept.png)

This is a concept illustration. Use its lighting, palette and HUD as guidance. The **flush attachment rule takes precedence** over the raised cockpit in the picture. [Current scale renders](Unreal/Scale.jpg) illustrate framing only.

- Combine worn cobalt machinery, chipped paint, warm metal edges and small safety markings with painterly turquoise clouds, lavender shadow, amber sunlight and dark indigo space. Keep stylized realism. Avoid photorealism.
- Show the controllable ship from slightly above and behind. Leave ample space around it. Nearby planets fill the horizon, distant worlds shrink to crescents and points. Use tiny satellites, parallax, atmospheric rims and a moving terminator to communicate scale. Test the same journey at constant field of view.
- In cruise, fade the orbital lines and shrink the compass. Show brief opposing jets as the ship rotates. In planning, expand the mint compass around the hull. Distinguish the nose, velocity, planned burn, present destination and predicted encounter. Use amber for the burn and dashed forecast. Show fuel, remaining delta-v and time to encounter.

## Assembly rules

Every module fits a shared cube grid. Allow a small family of rectangular multiples. Give every face the same attachment footprint. Keep adjacent faces fully flush. Recess windows, latches, nozzles and connection indicators within the envelope. Use sharp armor and subtle seams. Keep modules visually distinct through their function and a consistent paint scheme.

The study uses four forward cells for radiator, cockpit, cargo and reactor, with two engines aft. This is one starting layout. Players should eventually pick up, reposition and attach parts on any free face. Give exposed bottom compartments landing legs. Preserve room for weapons and upgrades. Flag obstructed exhaust in the build preview.

Give each module readable mass. Show center of mass and thrust, let players throttle engines independently and model torque from imbalance. Fuel and cargo changes matter. Allow staging, leaving equipment on the surface, or parking a section in orbit for later rendezvous. Upgrade paths and exact part statistics remain open.

## Flight and planetary transitions

- Preserve momentum when rotating. Let players manually set burn direction and magnitude, preview the resulting orbit and use gravity assists. Add out-of-plane control and optional alignment assists as flight matures.
- Extend the space-only solver toward patched conics. Use a shared timeline for celestial bodies, the ship and encounters. Separate orbital state from local collisions and surface physics. No RocketWerkz BRUTAL integration exists. A standalone SDK and appropriate rights would need verification.
- Use ordinary fusion propulsion locally. Fictional interstellar drives consume exotic material from gas giants. Keep hard seeds possible and provide a low-thrust recovery option such as a solar sail plus time warp.
- On atmospheric bodies, fly the entry manually until a safe terminal descent allows an automatic late landing burn. On airless bodies, establish orbit, choose a site and use automatic descent with a manual option.
- On foot, switch to a high, rotatable third-person view over a traversable curved world. Compress surface travel for playability while keeping a convincing horizon and adequate projectile range. Surface scale can differ from orbital scale.

## First playable system and longer-term goals

1. Start with one generated system, a barebones craft and a fuel shortage. Eventually offer three pilot and ship archetypes. Abilities remain open. Generate rocky, atmospheric and gas worlds with resources that reflect their geology and environment.
2. Reach a world, land, mine, survive and return to orbit with enough fuel to choose a new route. Every landable world has hordes. Infested worlds have the greatest pressure. Noise and time increase spawns up to a performance cap. Use terrain and irregular approaches to avoid obvious spawn rings.
3. Make the helmet opaque and the bipedal occupant ambiguous. The modular exoskeleton includes helmet, chest, arms, gloves, legs and boots. Face the aim direction. Use purposeful recoil, crisp sound, impact frames and occasional comic accents. Enemies drop XP and occasional weapons or modifications. Focus progression on modular mechs and ships.
4. Gas giants require ship upgrades. Their moons remain independently accessible. Explore piloted collection drones skimming resource clouds and rare working or damaged platforms. Keep this an industrial challenge.
5. Add pirates, drone carriers, rogue planets and rare inhabited systems. Burns reveal activity. Celestial bodies can block line of sight, while satellites may expose hidden ships. Active civilizations police orbit. Landing may spread the Signal.
6. Generate nearby regions on demand. Allow endless survival through good decisions and lucky finds. Story progress involves repeated deaths. The Signal corrupts machines, ecosystems and societies. Reveal evidence through events and ruins. Death returns the pilot to the beginning with memories and some research. Rare echoes may preserve abandoned equipment from an earlier run. Long time warps can change civilizations using a few discrete states.

## Next decision

Judge the first native Unreal flight in motion before porting surface gameplay. Can the player feel the size of Rime, read the ship's orientation and predict the result of a burn without losing sight of the craft?
