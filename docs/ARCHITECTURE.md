# Architecture notes

## Authority boundaries
- Server computes race distance and speed progression.
- Client sends input intent only (lane steering and jump request).
- Server validates collectible instance, world ancestry, tag attribute, and proximity.
- Currency and upgrade purchases are server-owned.
- Never accept client-supplied currency, prices, distance, wins, or upgrade levels.

## Current scaffold limitations
- RaceService tracks virtual distance; character movement and obstacle physics are not connected yet.
- Jump requests are recorded only as a placeholder; server-side jump validation/character physics is still required.
- EconomyService expects server-created collectible parts, but a collectible spawner is not yet implemented.
- Profile persistence is in-memory only. DataStore integration and session safety are required.
- UI, daily reward claim flow, cosmetic inventory, animations, audio, and multiplayer polish are not implemented.
- TrackBuilder is a greybox, not a finished environment.
- Run syntax and playtests in Roblox Studio before building on this scaffold.


## Runtime bootstrap
`Bootstrap.server.lua` creates the remotes, initializes race and economy services,
loads in-memory profiles for players, starts race state, and handles upgrade and
daily reward requests. Persistence is intentionally not enabled in this scaffold.
