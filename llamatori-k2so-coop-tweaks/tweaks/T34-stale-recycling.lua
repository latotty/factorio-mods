-- T34. Recycling gives back 25% of the item's current recipe
-- The recycler's recipes are made from each item's recipe when the quality mod builds them. Mods that change a recipe
-- later (K2SO, Secretas, Muluna, ...) leave the old recycling recipe behind, which then gives back more than 25% or
-- different items. Some of those looped (found 2026-11-27 by a deeper loop run): silicon recycled into 1.25 sand +
-- 0.25 coal though silicon is now made from quartz, rocket fuel into 2.5 solid fuel though K2SO makes it from light
-- oil and oxygen, and Muluna's diffused plastic into 0.25 plastic bar (its recipe gives 0.013). Glass had the same
-- problem (T32). Every such recycling recipe is rebuilt the way the recycler builds it: 25% of the item ingredients of
-- the item's same-named recipe, per item made, as a whole amount plus a chance for the remainder. The Ironclad fork
-- (2026-11-28) added two more: its mortar and cluster mortar bomb recycling didn't match the bomb recipes.

local g = require("lib.guard")
local fix = "T34 stale recycling"

local function expected(x)
	local a = x.amount or ((x.amount_min or 0) + (x.amount_max or 0)) / 2
	return (a + (x.extra_count_fraction or 0)) * (x.independent_probability or 1)
end
local function has_category(r, name)
	for _, c in pairs(r.categories or {}) do if c == name then return true end end
	return false
end

local rebuilt = {}
for name, r in pairs(data.raw.recipe) do
	local ins = r.ingredients or {}
	if string.sub(name, -10) == "-recycling" and has_category(r, "recycling") and #ins == 1 then
		local item, per = ins[1].name, ins[1].amount
		local src = data.raw.recipe[item]
		local made = 0
		if src and not src.hidden then
			for _, x in pairs(src.results or {}) do
				if x.name == item then made = made + expected(x) end
			end
		end
		if made > 0 then
			local want, got = {}, {}
			for _, x in pairs(src.ingredients or {}) do
				if x.type == "item" then want[x.name] = (want[x.name] or 0) + x.amount / made * 0.25 end
			end
			local only_self = true
			for _, x in pairs(r.results or {}) do
				got[x.name] = (got[x.name] or 0) + expected(x) / per
				if x.name ~= item then only_self = false end
			end
			local stale = false
			if not only_self then
				for k, v in pairs(got) do
					if not want[k] or v > want[k] * 1.05 + 1e-9 then stale = true end
				end
			end
			if stale then
				local names = {}
				for k in pairs(want) do names[#names + 1] = k end
				table.sort(names)
				local results = {}
				for _, k in ipairs(names) do
					local v = want[k] * per
					local whole = math.floor(v + 1e-9)
					local frac = v - whole
					if frac < 1e-9 then frac = 0 end
					results[#results + 1] = {type = "item", name = k, amount = whole, extra_count_fraction = frac}
				end
				r.results = results
				rebuilt[#rebuilt + 1] = name
			end
		end
	end
end
table.sort(rebuilt)
g.expect(fix, "recycling recipes out of step with their item's recipe", table.concat(rebuilt, ", "),
	"fusion-reactor-equipment-recycling, gold-heat-pipe-recycling, gold-railgun-turret-recycling, hazard-concrete-recycling, "
	.. "hyper-inserter-recycling, k11-advanced-centrifuge-recycling, kr-advanced-chemical-plant-recycling, "
	.. "mortar-bomb-recycling, mortar-cluster-bomb-recycling, muluna-diffused-plastic-recycling, productivity-module-4-S-recycling, quality-module-4-S-recycling, "
	.. "refined-hazard-concrete-recycling, rocket-fuel-recycling, silicon-recycling, speed-module-4-S-recycling, "
	.. "uranium-rounds-magazine-recycling")
g.done(fix, "rebuilt " .. #rebuilt .. " recycling recipes from their item's current recipe (silicon now gives "
	.. g.list(data.raw.recipe["silicon-recycling"].results) .. ")")
