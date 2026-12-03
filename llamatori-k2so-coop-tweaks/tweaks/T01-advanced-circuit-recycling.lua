-- T01. Advanced circuit recycling (Cerys)
-- Cerys' startup setting "Prevent certain recycling recipe overrides" (default on) hardcodes recycling values
-- that are 2x K2SO's recipe (which makes 2 circuits per craft), so craft -> recycle printed circuits above
-- +100% productivity. Rebuild it as 25% of the real recipe: break-even at exactly +300%.

local g = require("lib.guard")
local recipe, setting, done = g.recipe, g.setting, g.done

local fix = "T01 advanced circuit recycling"
setting(fix, "cerys-enforce-vanilla-recycling-recipes", true)
recipe(fix, "advanced-circuit", "copper-cable=4, electronic-circuit=4, kr-electronic-components=2", "advanced-circuit=2")
local rec = recipe(fix, "advanced-circuit-recycling", "advanced-circuit=1",
	"copper-cable=1, electronic-circuit=1, kr-electronic-components=0+0.5")
rec.results = {
	{ type = "item", name = "electronic-circuit", amount = 0, extra_count_fraction = 0.5 },
	{ type = "item", name = "copper-cable", amount = 0, extra_count_fraction = 0.5 },
	{ type = "item", name = "kr-electronic-components", amount = 0, extra_count_fraction = 0.25 },
}
done(fix, "recycling now returns 25% of the recipe")
