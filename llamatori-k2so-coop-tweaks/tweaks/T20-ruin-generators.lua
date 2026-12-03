-- T20. Red Dwarf ruin generators stay where they spawned (house rule)
-- Abandoned Ruins - Combined spawns rare Red Dwarf ruins with free-power generators (250 kW, 750 kW, 5 MW, no
-- fuel). Mining one gave the generator back, so it could be carried home as free power. Now they work like a
-- cliff you can clear by hand: a long hand mine, nothing back, no deconstruction planner, no blueprints. Their
-- power stays at the ruin (claim it with the ruins claim tool to use it there).

local g = require("lib.guard")
local num, fail, expect, done = g.num, g.fail, g.expect, g.done

local fix = "T20 Red Dwarf generators"
local MINING_TIME = 10 -- the character mines at speed 0.5, so about 20 s by hand
local EEI = data.raw["electric-energy-interface"]
local names = {
	["ar-combined-reddwarf-generator-green"] = "250kW",
	["ar-combined-reddwarf-generator-yellow"] = "750kW",
	["ar-combined-reddwarf-generator-red"] = "5MW",
}

for name, power in pairs(names) do
	local e = EEI[name]
	if not e then fail(fix, "electric-energy-interface " .. name, "present", "missing") end
	expect(fix, name .. " minable", tostring(e.minable and e.minable.result) .. " " .. num(e.minable and e.minable.mining_time),
		name .. " 2")
	expect(fix, name .. " energy_production", tostring(e.energy_production), power)
	for _, r in pairs(data.raw.recipe) do
		for _, x in pairs(r.results or {}) do
			-- hidden: the item's own self-recycling recipe (quality adds one for every item without a recipe)
			if x.name == name and not r.hidden then fail(fix, "visible recipes making " .. name, "none", r.name) end
		end
	end
	e.minable = { mining_time = MINING_TIME }
	local flags = {}
	for _, f in pairs(e.flags or {}) do flags[f] = true end
	flags["not-deconstructable"] = true
	flags["not-blueprintable"] = true
	e.flags = {}
	for f in pairs(flags) do e.flags[#e.flags + 1] = f end
	table.sort(e.flags)
end
done(fix, "3 generators: hand mining " .. MINING_TIME .. " s, no item back, not deconstructable or blueprintable")
