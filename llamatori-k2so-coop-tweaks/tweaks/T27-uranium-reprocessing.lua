-- T27. Fuel cell reprocessing can't print uranium
-- K2SO's uranium fuel cell costs 10 U-238 + 2 U-235, Kovarex turns 3 U-238 into 1 U-235, so a cell costs 16 U-238
-- (11.5 with Kovarex at the +300% cap). Reprocessing the empty cell gave back 6 U-238. With productivity on the fuel
-- cell and on reprocessing that went positive: the AoP atom forge (+50% built in, 4 module slots) with plain
-- productivity module 3s gave back 21.7 U-238 for 13.2 spent, so burning fuel cells made uranium. (Our loop
-- finder can't see this: it doesn't model a reactor turning a cell into an empty one.)
-- Reprocessing now gives 2 U-238 and takes no productivity, the user's pick ("uranium gain is easier in this pack").
-- Even with the fuel cell at the +300% cap (Ribbonia's infinite fuel cell research could get there) that is
-- 4 x 2 = 8 U-238 back for at least 11.5 spent. Fuel cell productivity is left alone.

local g = require("lib.guard")
local fix = "T27 uranium reprocessing"

g.recipe(fix, "uranium-fuel-cell", "steel-plate=1, uranium-235=2, uranium-238=10", "uranium-fuel-cell=1")
g.recipe(fix, "kovarex-enrichment-process", "uranium-235=30, uranium-238=3", "stone=2, uranium-235=31!30")
local burnt = data.raw.item["uranium-fuel-cell"] and data.raw.item["uranium-fuel-cell"].burnt_result
g.expect(fix, "uranium-fuel-cell burnt_result", tostring(burnt), "depleted-uranium-fuel-cell")

local r = g.recipe(fix, "nuclear-fuel-reprocessing", "depleted-uranium-fuel-cell=1",
	"kr-tritium=1@0.15, stone=4, uranium-238=6")
r.results = table.deepcopy(r.results)
for _, x in pairs(r.results) do
	if x.name == "uranium-238" then x.amount = 2 end
end
g.no_productivity(r)
g.done(fix, "nuclear-fuel-reprocessing gives " .. g.list(r.results) .. ", no productivity")
