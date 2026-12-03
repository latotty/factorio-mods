require("depths.data-final-fixes")
require("spoiled.data-final-fixes")
if mods["water_spitters"] then
	require("water-spitters-fix.water-biters")
	require("water-spitters-fix.spawner")
end

-- Oil rigs burn whatever they pump. Cargo Ships' rig generator only burns crude oil, so rigs on uranium, mineral
-- or holmium sludge ran on the 500 crude each rig starts with and then stopped. Talandar99's
-- talandar_cargo_ships_tweaks (GPLv3) removed this filter for Depths and Spoiled; the sludges have a 0.15 MJ fuel
-- value for it. We keep Cargo Ships' efficiency (5): a sludge rig burns about 1 sludge/s at 750 kW.
local generator = data.raw.generator["or_power_electric"]
assert(generator and generator.fluid_box.filter == "crude-oil", "llamatori-deep-waters: oil rig generator changed, recheck")
generator.fluid_box.filter = nil
