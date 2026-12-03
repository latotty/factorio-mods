-- T35. The mortar turret comes with military 3 (house rule)
-- The Ironclad fork's land mortar turret (range 80, 20-tile dead zone) unlocked at 200 red + green, right after gun
-- turrets (range 25), so it outranged every worm and made early nest clearing easy. It now needs military 3 (chemical
-- and military science), 250 units like the Ironclad mortar boat, which already needs both military 3 and this tech,
-- so the boats keep their place. Plain mortar bombs stay in this tech; poison bombs (military 3) and cluster bombs
-- (military 4) were already later. The user's pick (2026-11-28).
-- Only does anything with the Ironclad fork installed.

if not mods["ironclad-gunboat-and-mortar-turret-fork"] then return end

local g = require("lib.guard")
local fix = "T35 mortar turret at military 3"

local t = g.technology(fix, "mortar-turret")
g.expect(fix, "mortar-turret cost", g.tech_cost(t), "automation-science-pack=1, logistic-science-pack=1 x200 30s")
g.expect(fix, "mortar-turret prerequisites", table.concat(t.prerequisites or {}, ", "), "gun-turret, military-2")
g.expect(fix, "mortar-turret unlocks", g.unlocks(t), "mortar-turret, mortar-bomb")
local boat = g.technology(fix, "ironclad")
g.expect(fix, "ironclad prerequisites", table.concat(boat.prerequisites or {}, ", "),
	"military-2, ironclad-gunboat, mortar-turret, military-3")
g.technology(fix, "military-3")

t.prerequisites = {"gun-turret", "military-3"}
t.unit.count = 250
t.unit.ingredients = {
	{"automation-science-pack", 1},
	{"logistic-science-pack", 1},
	{"chemical-science-pack", 1},
	{"military-science-pack", 1},
}
g.done(fix, "mortar-turret now " .. g.tech_cost(t) .. " after " .. table.concat(t.prerequisites, ", "))
