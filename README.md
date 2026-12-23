# Cheese Rush

A premium multiplayer Roblox simulator game.

## Core loop
- Ride a growing cheese wheel as a mouse.
- Race forward automatically, steer sideways, and jump.
- Collect cheese pieces, earn race rewards, and unlock upgrades.
- Progress through 15 themed biomes.
- Customize mouse and cheese cosmetics.

## Project structure
The Roblox place is authored in Roblox Studio and synchronized from this repository with Rojo.

- `src/ReplicatedStorage/Shared`: shared configuration and types.
- `src/ServerScriptService/Services`: server-owned game systems.
- `src/StarterPlayer/StarterPlayerScripts/Controllers`: client input, camera, and UI.
- `src/Workspace`: world-generation scripts.
- `docs`: architecture and setup notes.

## Setup
1. Install Roblox Studio and Rojo.
2. In this repository, run `rojo serve default.project.json`.
3. Open a place in Roblox Studio and connect the Rojo plugin.
4. Sync the project, then test in a separate test experience.

DataStore API access should be enabled only in a separate test experience while developing.

## Current status
Initial development scaffold. Gameplay, networking, persistence, UI, assets, and multiplayer behavior require implementation and Studio testing. Do not treat this scaffold as a finished game.
