-- T16. Muluna's burner roboport keeps its pressure condition
-- diesel_engine (needed by lighthouse_radar) removes the surface conditions of every fluid-burning machine when
-- Muluna is installed, so its diesel machines can run in vacuum on space-diesel fuel. That also strips Muluna's
-- burner roboport of its "pressure 3 or more" condition, and it could be placed in space. Put it back.

local g = require("lib.guard")
local expect, done = g.expect, g.done

local fix = "T16 burner roboport pressure"
for _, name in pairs({ "muluna-burner-roboport", "muluna-burner-roboport-construction-mode", "muluna-burner-roboport-logistic-mode" }) do
	local e = data.raw["assembling-machine"][name]
	if not e then g.fail(fix, "assembling-machine " .. name, "present", "missing") end
	expect(fix, name .. " surface_conditions", tostring(e.surface_conditions), "nil")
	e.surface_conditions = { { property = "pressure", min = 3 } }
end
done(fix, "burner roboports need pressure 3 or more again")
