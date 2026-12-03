-- Each ported mod keeps its own folder; see README.md for what changed in the port.
require("depths.data")
require("spoiled.data")
require("aquilo-trenches.data")
if mods["water_spitters"] then
	require("water-spitters-fix.water-acid")
end
