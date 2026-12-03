-- T22. Sphalerite from matter (house rule)
-- With the Core Miner gone (T18), Paracelsin's zinc ores had no endless source: K2 matter turns back into every
-- other planet ore, but Null's K2SO tweaks only added sphalerite -> matter. Galvanization science needs zinc
-- (electric coils), so infinite research on it would end with Paracelsin's patches. Matter -> sphalerite joins
-- the same research, priced like K2's standard ores (5 matter per 10 ore, as iron, copper and stone). Sphalerite
-- -> matter gives back 1 per 10, so the pair can't print matter.

local g = require("lib.guard")
local expect, done = g.expect, g.done
local R = data.raw.recipe

local fix = "T22 sphalerite from matter"
local NAME, MATTER, ORE = "kr-matter-to-sphalerite", 5, 10

if R[NAME] then g.fail(fix, "recipe " .. NAME, "missing (T22 adds it)", "present") end
local ore = data.raw.item["sphalerite"]
if not ore then g.fail(fix, "item sphalerite (Paracelsin)", "present", "missing") end
expect(fix, "sphalerite icon", tostring(ore.icon) .. " " .. tostring(ore.icon_size), "__Paracelsin-Graphics__/graphics/icons/sphalerite-1.png 64")
local template = g.recipe(fix, "kr-matter-to-chalcopyrite-ore", "kr-matter=2", "chalcopyrite-ore=10")
expect(fix, "kr-matter-to-chalcopyrite-ore icon layers", tostring(#template.icons) .. " " .. template.icons[3].icon,
	"3 __corrundum__/graphics/icons/chalcopyrite-ore.png")
g.recipe(fix, "kr-sphalerite-to-matter", "sphalerite=10", "kr-matter=1")
local tech = g.technology(fix, "k2sotweak-matter-sphalerite-processing")
expect(fix, "k2sotweak-matter-sphalerite-processing unlocks", g.unlocks(tech), "kr-sphalerite-to-matter")

local r = table.deepcopy(template)
r.name = NAME
r.localised_name = { "recipe-name.kr-matter-to", { "item-name.sphalerite" } }
r.ingredients[1].amount = MATTER
r.results[1].name = "sphalerite"
r.results[1].amount = ORE
r.icons[3].icon = ore.icon
r.icons[3].icon_size = ore.icon_size
data:extend({ r })
table.insert(tech.effects, { type = "unlock-recipe", recipe = NAME })
done(fix, NAME .. " (" .. MATTER .. " matter -> " .. ORE .. " sphalerite) added to k2sotweak-matter-sphalerite-processing")
