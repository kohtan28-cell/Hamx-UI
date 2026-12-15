# Hamx UI

A Studio-safe Roblox UI demo with a dark, code-font theme, centered window, two-column layout, slider controls, and toast notifications inspired by Obsidian-style notification cards.

## Features

- Responsive, centered UI window
- Tabs and two-column sections
- Toggle, slider (`current/max`), list, text input, color, and button controls
- Right-side toast notifications with title, description, timer bar, and slide animation
- Mouse and touch-friendly interaction
- No executor APIs, gameplay changes, player targeting, or RemoteEvent calls

## Installation

1. Open your Roblox experience in Roblox Studio.
2. Add a `LocalScript` under `StarterPlayer > StarterPlayerScripts`.
3. Copy the contents of [`HamxUI.client.lua`](./HamxUI.client.lua) into the LocalScript.
4. Run the experience in Studio.

The source file is a standalone LocalScript demo, not a loader for third-party libraries.
