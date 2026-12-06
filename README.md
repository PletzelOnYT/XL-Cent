# XL Cent

**Current version: v1.18.1**

A lightweight, standalone Roblox interface for movement testing and visual diagnostics, designed for mobile and PC.

## Setup

1. Open your own experience in Roblox Studio.
2. Create a LocalScript in `StarterPlayer > StarterPlayerScripts`.
3. Copy the contents of [XL.lua](XL.lua) into the LocalScript and start a playtest.

Only one Lua file is required. No server companion is needed.

## Features

| Tab | Features |
| --- | --- |
| Movement | Animated Fly, Noclip, Infinite Jump, player selection and Teleport, numeric Walk Speed, Jump Power and Fly Speed settings |
| Troll | Fling testing |
| Tools | Anti-Fling, Reset Character, Refresh Controls |
| Visuals | Player ESP with names, distance, health and boxes; Chams; configurable colors and range; Part ESP with name, path, mesh ID or double-tap selection |
| Aim | Configurable client-side camera aiming, target body part, lock distance, aim radius, smoothness, team and visibility checks |
| Config | Create, save, load and delete named configurations |

## Interface

- Green and black theme with animated controls.
- Touch and keyboard/mouse support.
- Small draggable XL button to reopen the menu.
- Editable numeric settings, color pickers and dropdown menus.
- Close confirmation and cleanup.

## Latest update — v1.18.1

- Removed the separate movement server script dependency.
- Movement preferences are retained across respawns without automatically reloading configurations.
- Walk Speed and Jump Power use actual values rather than multipliers.
- Continuous movement enforcement is limited to Studio testing.

## Compatibility

- Intended for your own experiences or explicitly authorized testing.
- Features are client-side; server replication is not guaranteed.
- Live games may override local movement settings.
- Visual range is limited by Roblox streaming and rendering.
- Persistent config storage requires compatible local filesystem APIs; standard Roblox LocalScripts do not provide these APIs.
- Live mobile and multiplayer behavior has not been independently verified.

## Credits

Made by **PletzelOnYT**.

Partially developed with AI assistance.
