# AETHER OS prototype 0.1

Install `tests/AetherOS.client.luau` as a LocalScript in StarterPlayerScripts in an owned Roblox Studio experience.

The prototype is standalone and does not change the main AETHER build or configuration.

- One top shell: launcher, dock, status and control center.
- Drag windows by their titles; resize with the bottom-right handle; minimize/maximize/close from the title bar.
- Drag empty workspace to pan, Home to center it.
- Kitty interprets only documented virtual commands; no external processes or file APIs.
- AZR Files shares the same in-memory directory tree as Kitty.
- Settings: palette and grid. Window Manager: app state at opening.
- Virtual disk is session-only. No packages, persistence or main-menu integration yet.
