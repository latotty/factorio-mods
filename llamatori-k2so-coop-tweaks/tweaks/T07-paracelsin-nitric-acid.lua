-- T07. Paracelsin nitric acid processing units
-- The recipe asks for Space Age nitric acid, which K2 hides and nothing makes. Use K2's nitric acid.

local g = require("lib.guard")
local expect, recipe, done = g.expect, g.recipe, g.done

local fix = "T07 Paracelsin nitric acid"
local pu = recipe(fix, "paracelsin-processing-units-from-nitric-acid", "advanced-circuit=5, nitric-acid=10, zinc-solder=3",
	"processing-unit=2")
local sa, k2 = data.raw.fluid["nitric-acid"], data.raw.fluid["kr-nitric-acid"]
expect(fix, "Space Age nitric-acid hidden", tostring(sa and sa.hidden), "true")
expect(fix, "kr-nitric-acid", tostring(k2 ~= nil), "true")
for _, i in pairs(pu.ingredients) do
	if i.name == "nitric-acid" then i.name = "kr-nitric-acid" end
end
done(fix, "uses kr-nitric-acid")
