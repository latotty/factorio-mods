-- T06. Hard drive crafting time (Muluna typo)
-- Muluna writes "energy_require = 5", which Factorio ignores, so the hard drive crafts in the default 0.5 s.

local g = require("lib.guard")
local num, expect, recipe, done = g.num, g.expect, g.recipe, g.done

local fix = "T06 hard drive time"
local hd = recipe(fix, "muluna-basic-hard-drive", "iron-plate=1, lubricant=10, plastic-bar=5", "muluna-basic-hard-drive=1")
expect(fix, "muluna-basic-hard-drive energy_required", num(hd.energy_required), "nil")
expect(fix, "muluna-basic-hard-drive energy_require (typo)", num(hd.energy_require), "5")
hd.energy_required = 5
done(fix, "muluna-basic-hard-drive: 5 s")
