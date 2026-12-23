# Architecture notes

## Authority boundaries
- The server owns race state, race distance, speed, run duration, upgrades, and currency.
- The client sends only lateral input and a jump request.
- The server applies character movement and validates jump timing.
- Collectible rewards must be granted by server-owned collectible instances; never accept client-supplied currency or reward amounts.
- Never accept client-supplied distance, wins, prices, or upgrade levels.

## Runtime bootstrap
`Bootstrap.server.lua` creates the remotes, initializes race and economy services,
loads in-memory profiles for players, starts race state, and handles upgrade and
daily reward requests. Persistence is intentionally not enabled in this scaffold.

## Runner movement
- Forward movement is automatic along world +Z.
- A/D or Left/Right provide continuous lateral steering across the full track width; there are no fixed lanes.
- Space or Up requests a jump. Gamepad left-stick X steers laterally and Button A jumps.
- The server owns character physics, applies forward/lateral velocity, enforces jump cooldown, and stops horizontal movement when the run ends.
- The current controls are keyboard/gamepad oriented. Touch controls and polished running/jump animations remain future work.

## Progression and distance
- Base speed is 24 studs/second and increases by 2 studs/second per Speed upgrade, up to the configured cap.
- The first run lasts 15 seconds. Each CheeseSize upgrade adds another 15 seconds of run duration.
- Maximum distance is calculated from current speed multiplied by run duration, capped at the full 15-biome course.
- The greybox has 15 sequential biomes, each 360 studs long. A base-level player can travel approximately one biome; speed and wheel upgrades increase reachable distance.
- CheeseSize is also intended to drive the wheel's visual scale/technology tier when the character model is added.

## Remaining scaffold limitations
- Player profiles are in-memory only. DataStore integration, retries, session locking, and safe migration are required before release.
- EconomyService expects server-created collectible parts, but a collectible spawner is not implemented.
- UI, daily reward interface, cosmetic inventory, wheel/mouse models, animations, audio, and multiplayer polish are not implemented.
- TrackBuilder creates a greybox track and invisible side boundaries, not finished biome environments.
- This scaffold must be tested in Roblox Studio; the assistant has not executed it in Studio.
