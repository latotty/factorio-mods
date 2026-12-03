-- T09. Repair turret as a Muluna reward (house rule)
-- Repair Turret (Klonan) unlocks right after gun turrets with red + green science. We want it as a reward for
-- reaching Muluna: its tech also needs Muluna's interstellar science and the tech that unlocks that pack.

local g = require("lib.guard")
local expect, done, technology, tech_cost = g.expect, g.done, g.technology, g.tech_cost

local fix = "T09 repair turret from Muluna"
local t = technology(fix, "repair-turret")
technology(fix, "interstellar-science-pack")
expect(fix, "repair-turret prerequisites", table.concat(t.prerequisites or {}, ", "), "gun-turret")
expect(fix, "repair-turret cost", tech_cost(t), "automation-science-pack=1, logistic-science-pack=1 x100 30s")
table.insert(t.prerequisites, "interstellar-science-pack")
table.insert(t.unit.ingredients, { "interstellar-science-pack", 1 })
done(fix, "repair-turret tech also needs interstellar science")
