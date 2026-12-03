-- T13. Nuclear science made like the Nauvis packs (house rule)
-- Nuclear Science 2.1 Fork (Stratifax) adds a nuclear science pack only Nauvis can make: a centrifuge recipe
-- (pressure 1000) from U-235, water barrels and concrete. We want it made like K2SO's red, green and blue packs:
-- 5 blank tech cards + 1 uranium fuel cell -> 5 packs, still in a centrifuge and only on Nauvis. K2SO's uranium
-- processing gives as much U-238 as U-235, so a pack costs 2 U-238 (20 uranium ore), as much as Nuclear Science
-- Rebalanced's recipe, without the concrete and barrels.
-- The fuel cell was unlocked by nuclear power, which itself needs nuclear science; the pack's tech unlocks it now.
-- Ported from "Nuclear Science Rebalanced" by NOiZE (MIT license): https://mods.factorio.com/mod/NuclearScienceRebalanced
-- (license: licenses/T13-NuclearScienceRebalanced-MIT.txt)
-- We don't install it, since it replaces the pack recipe. Taken from it: the pack's tech costs 200 red + green
-- + blue (the fork: craft one U-235); Kovarex costs 1000 red + green + blue + production + nuclear (the fork's
-- default "cheap" mode: 10,000 of each but only 500 nuclear); the atom forge also takes 5 U-235.

local g = require("lib.guard")
local num, expect, recipe, setting, done = g.num, g.expect, g.recipe, g.setting, g.done
local technology, tech_cost, unlocks = g.technology, g.tech_cost, g.unlocks

local fix = "T13 nuclear science pack"
setting(fix, "atan-kovarex-mode", "cheap")
local pack = recipe(fix, "nuclear-science-pack", "concrete=10, uranium-235=1, water-barrel=20",
	"barrel=20!20, nuclear-science-pack=2")
expect(fix, "nuclear-science-pack categories", table.concat(pack.categories or {}, ", "), "centrifuging")
expect(fix, "nuclear-science-pack energy_required", num(pack.energy_required), "20")
local sc = {}
for _, c in pairs(pack.surface_conditions or {}) do sc[#sc + 1] = c.property .. "=" .. num(c.min) .. "-" .. num(c.max) end
expect(fix, "nuclear-science-pack surface_conditions", table.concat(sc, ", "), "pressure=1000-1000")
recipe(fix, "uranium-fuel-cell", "steel-plate=1, uranium-235=2, uranium-238=10", "uranium-fuel-cell=1")
local forge = recipe(fix, "atan-atom-forge", "centrifuge=1, processing-unit=30, refined-concrete=20, steel-plate=50",
	"atan-atom-forge=1")
expect(fix, "item kr-blank-tech-card", tostring(data.raw.item["kr-blank-tech-card"] ~= nil), "true")

local tech = technology(fix, "nuclear-science-pack")
local trigger = tech.research_trigger or {}
expect(fix, "nuclear-science-pack tech trigger", tostring(trigger.type) .. " " .. tostring(trigger.item), "craft-item uranium-235")
expect(fix, "nuclear-science-pack tech unit", tostring(tech.unit), "nil")
expect(fix, "nuclear-science-pack tech prerequisites", table.concat(tech.prerequisites or {}, ", "), "uranium-processing")
expect(fix, "nuclear-science-pack tech unlocks", unlocks(tech), "nuclear-science-pack")
local cell_techs = {}
for name, t in pairs(data.raw.technology) do
	for _, e in pairs(t.effects or {}) do
		if e.type == "unlock-recipe" and e.recipe == "uranium-fuel-cell" then cell_techs[#cell_techs + 1] = name end
	end
end
expect(fix, "technologies unlocking uranium-fuel-cell", table.concat(cell_techs, ", "), "nuclear-power")
local power = technology(fix, "nuclear-power")
local kovarex = technology(fix, "kovarex-enrichment-process")
expect(fix, "kovarex-enrichment-process cost", tech_cost(kovarex),
	"automation-science-pack=20, chemical-science-pack=20, logistic-science-pack=20, nuclear-science-pack=1, production-science-pack=20 x500 600s")
expect(fix, "kovarex-enrichment-process prerequisites", table.concat(kovarex.prerequisites or {}, ", "),
	"nuclear-science-pack, production-science-pack")
technology(fix, "rocket-fuel")

pack.ingredients = {
	{ type = "item", name = "kr-blank-tech-card", amount = 5 },
	{ type = "item", name = "uranium-fuel-cell", amount = 1 },
}
pack.results = { { type = "item", name = "nuclear-science-pack", amount = 5 } }
table.insert(forge.ingredients, { type = "item", name = "uranium-235", amount = 5 })

for i = #power.effects, 1, -1 do
	local e = power.effects[i]
	if e.type == "unlock-recipe" and e.recipe == "uranium-fuel-cell" then table.remove(power.effects, i) end
end
table.insert(tech.effects, { type = "unlock-recipe", recipe = "uranium-fuel-cell" })
tech.research_trigger = nil
tech.unit = {
	count = 200,
	time = 30,
	ingredients = { { "automation-science-pack", 1 }, { "logistic-science-pack", 1 }, { "chemical-science-pack", 1 } },
}
kovarex.unit = {
	count = 1000,
	time = 60,
	ingredients = {
		{ "automation-science-pack", 1 },
		{ "logistic-science-pack", 1 },
		{ "chemical-science-pack", 1 },
		{ "production-science-pack", 1 },
		{ "nuclear-science-pack", 1 },
	},
}
kovarex.prerequisites = { "nuclear-science-pack", "rocket-fuel", "production-science-pack" }
done(fix, "5 blank tech cards + 1 uranium fuel cell -> 5 packs; its tech (200 red/green/blue) unlocks the fuel cell; "
	.. "Kovarex 1000 x red/green/blue/production/nuclear; atom forge +5 U-235")
