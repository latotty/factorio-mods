-- T05. CO2 / oxygen loop (Vesta + Muluna)
-- Muluna burns oxygen back into CO2 1:1. Vesta's carbon separation gives 2 oxygen per CO2 (with its default
-- "Less gas cost" setting) and its CO2 -> oxygen filter (1:1) allows productivity. Either one loops.
-- Carbon separation at 1 oxygen per CO2 still looped through its own productivity (any bonus above 0 multiplies the
-- CO2 -> oxygen -> CO2 cycle, found 2026-11-27 by a deeper loop run), so it takes no productivity either.

local g = require("lib.guard")
local expect, recipe, setting, done = g.expect, g.recipe, g.setting, g.done

local fix = "T05 CO2 oxygen loop"
setting(fix, "ske_vesta_legacy_recipes", false) -- Complex Mode off: recipes_overhaul.lua
setting(fix, "ske_realistic_gases", false)
setting(fix, "ske_easy_fluids", true) -- "Less gas cost": the 2 oxygen per CO2
setting(fix, "ske_vesta_gases", false) -- Vesta uses K2's gases
recipe(fix, "controlled-combustion", "kr-oxygen=1", "carbon-dioxide=1")
local sep = recipe(fix, "ske-carbon-seperation", "carbon-dioxide=10", "carbon-gas=10, kr-oxygen=20")
local filt = recipe(fix, "ske_co2_filter_oxygen", "carbon-dioxide=100", "kr-oxygen=100")
expect(fix, "ske_co2_filter_oxygen allow_productivity", tostring(filt.allow_productivity), "true")
for _, x in pairs(sep.results) do
	if x.name == "kr-oxygen" then x.amount = 10 end
end
expect(fix, "ske-carbon-seperation allow_productivity", tostring(sep.allow_productivity), "true")
g.no_productivity(filt)
g.no_productivity(sep)
done(fix, "carbon separation gives 10 oxygen per 10 CO2, carbon separation and CO2 filter have no productivity")
