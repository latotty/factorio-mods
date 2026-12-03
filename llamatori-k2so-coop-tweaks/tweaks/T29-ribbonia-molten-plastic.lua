-- T29. Molten plastic stays early with Ribbonia (house rule)
-- Ribbonia puts its science pack (and, for the main tech, its rocket part tech) on every molten plastic tech, so all
-- molten plastic would wait for Ribbonia. We want molten plastic at its usual point (metallurgic science), and only
-- the plasma side behind Ribbonia: plasma molten plastic keeps Ribbonia science, as do the plasma duct, pump, foundry
-- and weaponry techs. On Ribbonia molten plastic still has to be made locally: the planet has no oil, coal or
-- calcite, molten plastic barrels turn into plastic lumps, and T28 bans the plastic-bar routes there.
-- Only does anything with Ribbonia installed.

if not mods["ribbonia"] then return end

local g = require("lib.guard")
local fix = "T29 early molten plastic"
local pack = "ribbonia-alien-science-pack"

local techs = {
	["molten-plastic-processing"] = {
		cost = "automation-science-pack=1, chemical-science-pack=1, logistic-science-pack=1, metallurgic-science-pack=1, "
			.. "production-science-pack=1, ribbonia-alien-science-pack=1 x1250 30s",
		prerequisites = "metallurgic-science-pack, ribbonia-tech-rocket-part, kr-air-purification",
	},
	["molten-bio-plastic-processing"] = {
		cost = "automation-science-pack=1, chemical-science-pack=1, logistic-science-pack=1, production-science-pack=1, "
			.. "ribbonia-alien-science-pack=1 x750 30s",
		prerequisites = "molten-plastic-processing, bioflux-processing",
	},
	["molten-corrundum-sulfonated-plastic"] = {
		cost = "automation-science-pack=1, chemical-science-pack=1, logistic-science-pack=1, production-science-pack=1, "
			.. "ribbonia-alien-science-pack=1 x1000 60s",
		prerequisites = "molten-plastic-processing, sulfonated-plastic",
	},
	["molten-micro-plastic-processing"] = {
		cost = "automation-science-pack=1, chemical-science-pack=1, logistic-science-pack=1, production-science-pack=1, "
			.. "ribbonia-alien-science-pack=1 x750 30s",
		prerequisites = "molten-plastic-processing, maraxsis-piscary",
	},
	["molten-nitric-acid-plastic"] = {
		cost = "automation-science-pack=1, chemical-science-pack=1, logistic-science-pack=1, production-science-pack=1, "
			.. "ribbonia-alien-science-pack=1 x450 60s",
		prerequisites = "molten-plastic-processing, nitric-acid-handling",
	},
	["molten-plastic-processing-advanced-kr"] = {
		cost = "agricultural-science-pack=1, kr-advanced-tech-card=1, kr-matter-tech-card=1, metallurgic-science-pack=1, "
			.. "production-science-pack=1, ribbonia-alien-science-pack=1, space-science-pack=1, utility-science-pack=1 x1000 60s",
		prerequisites = "molten-plastic-processing, kr-automation, kr-advanced-chemical-plant, kr-matter-oil-processing",
	},
}

local done = {}
for name, want in pairs(techs) do
	local t = g.technology(fix, name)
	g.expect(fix, name .. " cost", g.tech_cost(t), want.cost)
	g.expect(fix, name .. " prerequisites", table.concat(t.prerequisites or {}, ", "), want.prerequisites)
	t.unit = table.deepcopy(t.unit)
	for i = #t.unit.ingredients, 1, -1 do
		local ing = t.unit.ingredients[i]
		if (ing[1] or ing.name) == pack then table.remove(t.unit.ingredients, i) end
	end
	local prereqs = {}
	for _, p in ipairs(t.prerequisites or {}) do
		if p ~= "ribbonia-tech-rocket-part" then prereqs[#prereqs + 1] = p end
	end
	t.prerequisites = prereqs
	done[#done + 1] = name
end
table.sort(done)

-- the plasma one stays a Ribbonia reward
local plasma = g.technology(fix, "plasma-molten-plastic")
local has_pack = false
for _, ing in pairs(plasma.unit and plasma.unit.ingredients or {}) do
	if (ing[1] or ing.name) == pack then has_pack = true end
end
g.expect(fix, "plasma-molten-plastic needs Ribbonia science", tostring(has_pack), "true")

g.done(fix, "no Ribbonia science or Ribbonia rocket part tech on " .. table.concat(done, ", "))
