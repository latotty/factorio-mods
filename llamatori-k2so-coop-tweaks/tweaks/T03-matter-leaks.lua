-- T03. K2 matter leaks
-- K2 matter converts both ways without loss, so any good that is cheaper to make than its matter value prints
-- matter: Vesta makes lithium brine from water, fluorinated uranium processing and centrifuge productivity make
-- U-238 cheap, and quartz has enough productivity. Remove those three "-> matter" recipes.

local g = require("lib.guard")
local recipe, remove_recipe = g.recipe, g.remove_recipe

local fix = "T03 matter leaks"
recipe(fix, "kr-lithium-brine-to-matter", "lithium-brine=100", "kr-matter=10")
recipe(fix, "kr-uranium-238-to-matter", "uranium-238=10", "kr-matter=47.1")
recipe(fix, "kr-kr-quartz-to-matter", "kr-quartz=10", "kr-matter=0.64")
for _, name in pairs({ "kr-lithium-brine-to-matter", "kr-uranium-238-to-matter", "kr-kr-quartz-to-matter" }) do
	remove_recipe(fix, name)
end
