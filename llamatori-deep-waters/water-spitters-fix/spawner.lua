-- Ported from Water Spitters Fix 0.0.6 by NotDesync (MIT per its LICENSE file; the portal lists LGPLv3), https://mods.factorio.com/mod/water-spitters-fix
-- Changes for Factorio 2.1 and our pack: see README.md in this mod.

local startup_settings = require("water-spitters-fix.startup-settings")

local spawner = data.raw["unit-spawner"]["water-biter-spawner"]
local vanilla_spawner = data.raw["unit-spawner"]["biter-spawner"]

if spawner then
	-- Stronger immunity to physical and fire damage.
	spawner.resistances = startup_settings.water_bug_spawner_resistances.get()

	if vanilla_spawner then
		local evolution_by_size = {}

		-- Collect vanilla biter evolution curves.
		for _, result in ipairs(vanilla_spawner.result_units) do
			local name = result[1]

			if type(name) == "string" then
				local size = name:match("^(.-)%-biter$")

				if size then
					evolution_by_size[size] = result[2]
				end
			end
		end

		-- Apply the same curves to water biters and water spitters.
		for _, result in ipairs(spawner.result_units) do
			local name = result[1]

			if type(name) == "string" then
				local size = name:match("^(.-)%-water%-biters?$")
					or name:match("^(.-)%-water%-spitters?$")

				if size and evolution_by_size[size] then
					result[2] = table.deepcopy(evolution_by_size[size])
				end
			end
		end
	end
end
