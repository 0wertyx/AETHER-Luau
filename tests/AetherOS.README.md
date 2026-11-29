# AETHER OS 0.8 / Lunar HTTPS prototype

Use an owned Studio test experience.
1. Install tests/AetherOS.client.luau as a LocalScript in StarterPlayerScripts.
2. Install tests/LunarHTTPS.server.luau as a Script in ServerScriptService.
3. Enable Allow HTTP Requests under Experience Settings > Security.
4. Play, open Lunar, choose HTTPS test or enter https://example.com/.

Graphical crescent and navigation icons are generated with native GUI geometry; no glyph dependency.
The server fetches only the exact Example Domain address, with rate limits and a short shared cache. It returns HTML to Lunar Engine. No arbitrary URL proxy, external resources, script execution, cookies or login.
Without the server bridge Lunar reports offline. Runtime test in Studio still required. Calcite and the main AETHER build remain unchanged.
