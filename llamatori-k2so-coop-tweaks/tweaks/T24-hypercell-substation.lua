-- T24. Hypercell substation from Superior substations (house rule)
-- Moshine's Hypercell substation (33x33 area, wire 33) is made from 4 plain substations, so after Moshine K2's
-- Superior substation (24x24, wire 24) has no use. Make it from 4 Superior substations instead, after their
-- research, and recycle back to them.

local g = require("lib.guard")
local expect, done = g.expect, g.done

local fix = "T24 Hypercell substation"
local NAME = "snouz_better_substation"
local r = g.recipe(fix, NAME, "magnet=4, silicon-cell=15, substation=4", NAME .. "=1")
local back = g.recipe(fix, NAME .. "-recycling", NAME .. "=1", "magnet=1, silicon-cell=3+0.75, substation=1")
local tech = g.technology(fix, "snouz_better_substation_tech")
expect(fix, "snouz_better_substation_tech prerequisites", table.concat(tech.prerequisites or {}, ", "),
	"electric-energy-distribution-2, moshine-tech-ai-tier-4")
if not data.raw.item["kr-superior-substation"] then g.fail(fix, "item kr-superior-substation (K2)", "present", "missing") end
expect(fix, "electric-energy-distribution-3 unlocks kr-superior-substation",
	tostring(g.unlocks(g.technology(fix, "electric-energy-distribution-3")):find("kr-superior-substation", 1, true) ~= nil), "true")

for _, list in pairs({ r.ingredients, back.results }) do
	for _, x in pairs(list) do
		if x.name == "substation" then x.name = "kr-superior-substation" end
	end
end
tech.prerequisites = { "electric-energy-distribution-3", "moshine-tech-ai-tier-4" }
done(fix, "made from 4 kr-superior-substation, after electric-energy-distribution-3")
