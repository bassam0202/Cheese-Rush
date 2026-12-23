# Architecture notes

## Authority boundaries
- The server owns race state, race distance, speed, run duration, upgrades, jump cooldown, and currency.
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

## Speed curve and progression
- Base starting speed is 30 studs/second, then decreases by 0.8 studs/second every second until it reaches 18 studs/second.
- Speed upgrades add 2 studs/second to the starting speed, up to the configured cap. The minimum run speed remains 18.
- The first run lasts 15 seconds. At the base level, the linear deceleration from 30 to 18 studs/second produces approximately 360 studs of travel, about one 360-stud biome.
- Each CheeseSize upgrade adds another 15 seconds of run duration. Once the run reaches the minimum speed, extra duration continues at that minimum speed.
- Maximum distance is calculated from the deceleration curve and duration, capped at the full 15-biome course.
- CheeseSize is intended to drive the wheel's visual scale/technology tier when the character model is added.

## Jump cooldown HUD
- The server records the last valid jump and sends the remaining cooldown with race-state updates.
- The client displays a compact HUD panel with a progress bar, showing either “PULO DISPONÍVEL” or the remaining cooldown.
- The configured jump cooldown is 1.25 seconds.

## Remaining scaffold limitations
- Player profiles are in-memory only. DataStore integration, retries, session locking, and safe migration are required before release.
- EconomyService expects server-created collectible parts, but a collectible spawner is not implemented.
- Daily reward interface, cosmetic inventory, wheel/mouse models, animations, audio, and multiplayer polish are not implemented.
- TrackBuilder creates a greybox track and invisible side boundaries, not finished biome environments.
- This scaffold must be tested in Roblox Studio; the assistant has not executed it in Studio.


## Staging area and race start
- A dedicated lobby platform and SpawnLocation are generated behind the first track biome.
- The previous template SpawnLocation is removed so new players spawn in the staging area.
- Players keep normal Roblox walking and jumping controls while they explore the lobby.
- Crossing the invisible StartTrigger under the visible start gate activates the server-owned auto-run.
- The server ignores race steering/jump remote input until the race has started.
- If a player respawns during an active run, the run is deactivated so they return to the staging area and must cross the gate again.
