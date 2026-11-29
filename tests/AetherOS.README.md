# AETHER OS 0.4

Standalone LocalScript for StarterPlayerScripts in an owned Roblox Studio experience.

- Independent windows on a zoomable workspace; fixed top shell.
- Drag window title to move. Drag any edge or corner to resize; no resize button.
- Click a window to select it. Kitty automatically captures its command input when selected, and returns focus after Enter/Run.
- Clicking another window, the background or shell releases terminal focus.
- MMB pans, wheel zooms at cursor, Ctrl+wheel zooms over scroll content.
- Home resets camera to 100%; dock reveals offscreen apps.
- Kitty and AZR Files share a session-only virtual filesystem.
- Runtime and input behavior need Studio testing. Main AETHER build unchanged.

## Optional Calcite cursor pack
Place the supplied CalciteCursorPack ModuleScript in StarterPlayerScripts. The prototype detects it in PlayerScripts on startup. The module includes the original MIT notice and 32px cursor frames. Normal, button, text, move, pan, horizontal, vertical and diagonal resize states. Native cursor remains enabled if no pack is installed. Module asset data is supplied separately; runtime not yet tested.
