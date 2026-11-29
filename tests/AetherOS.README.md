# AETHER OS 0.7 / Lunar Engine 0.1

Standalone LocalScript for StarterPlayerScripts in an owned Roblox Studio experience.
Lunar Engine is original Luau source inspired by browser architecture, not a Gecko port.
Open Lunar, then First Light; or navigate to file:///home/lunar.html.

Implemented: bounded HTML tokenizer/tree, entities, simple tag/class/id/descendant selectors, cascade, inline declarations, inherited text styles, block flow, backgrounds, padding, margins, borders, headings, lists and local hyperlinks. Separate module in src/lunar/Engine.luau, embedded verbatim in the test script.
Not implemented: full HTML parsing standard, complete inline formatting, flex/grid, remote images, JS, forms, HTTP or modern website compatibility. A self-test runs on opening Lunar; it has not been executed in Roblox by the assistant.
Calcite and existing OS functions retained.
