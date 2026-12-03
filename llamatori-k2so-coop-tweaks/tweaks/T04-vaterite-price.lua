-- T04. Vaterite price (K2 matter + Paracelsin)
-- matter -> vaterite -> vaterite processing (infinite productivity research) -> calcite + carbon -> matter.
-- At the +300% cap processing returns 3 x 1.2 = 3.6 matter per vaterite (calcite 2, carbon 0.35 matter each),
-- matter -> vaterite cost 2. Charge 4 instead of removing it: matter is the only never-ending vaterite
-- source, which galvanization science needs.

local g = require("lib.guard")
local num, expect, recipe, done = g.num, g.expect, g.recipe, g.done

local fix = "T04 vaterite price"
local mv = recipe(fix, "kr-matter-to-vaterite", "kr-matter=20", "vaterite=10")
local vp = recipe(fix, "vaterite-processing", "vaterite=3, water=10", "calcite=1, carbon=2")
expect(fix, "vaterite-processing maximum_productivity", num(vp.maximum_productivity), "nil")
recipe(fix, "kr-calcite-to-matter", "calcite=10", "kr-matter=20")
recipe(fix, "kr-carbon-to-matter", "carbon=10", "kr-matter=3.5")
mv.ingredients[1].amount = 40
done(fix, "kr-matter-to-vaterite now costs 40 matter")
