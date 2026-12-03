-- T19. Hotkeys
-- Ghost Counter's selection (Ctrl+G) collides with Belt Visualizer's hover toggle (also Ctrl+G). Ghost Counter's
-- default moves to Ctrl+Shift+G, which no other mod uses. Players can still rebind either under Controls.
-- Renai Transportation's reverse interact (Shift+F, steps a thrower's range down; F alone steps it up and wraps) and
-- throw-the-item-in-your-hand (Shift+Z) collide with Factory Search (Shift+F) and Manual Inventory Sort's auto-sort
-- toggle (Shift+Z). The user picked leaving Renai's two unbound by default; they can be bound under Controls.

local g = require("lib.guard")

local fix = "T19 Hotkeys"
local CI = data.raw["custom-input"]

local function key(name)
	local c = CI[name]
	return c and c.key_sequence or "missing"
end

g.expect(fix, "ghost-counter-selection-hotkey key", key("ghost-counter-selection-hotkey"), "CONTROL + G")
g.expect(fix, "bv-toggle-hover key", key("bv-toggle-hover"), "CONTROL + G")
for name, c in pairs(CI) do
	if c.key_sequence == "CONTROL + SHIFT + G" then g.fail(fix, "custom inputs on CONTROL + SHIFT + G", "none", name) end
end
CI["ghost-counter-selection-hotkey"].key_sequence = "CONTROL + SHIFT + G"
g.done(fix, "Ghost Counter selection moved to Ctrl+Shift+G (Belt Visualizer keeps Ctrl+G)")

if mods["RenaiTransportation"] then
	g.expect(fix, "RTtcaretnI key", key("RTtcaretnI"), "SHIFT + F")
	g.expect(fix, "RTThrow key", key("RTThrow"), "SHIFT + Z")
	CI["RTtcaretnI"].key_sequence = ""
	CI["RTThrow"].key_sequence = ""
	g.done(fix, "Renai reverse interact (was Shift+F) and throw item in cursor (was Shift+Z) are unbound by default")
end
