-- T02. Supermagnetic loop (Vesta)
-- The fusion construction robot returns its 25 electrolyte (Vesta already keeps productivity off that part),
-- and supermagnetic is made 1:1 from electrolyte with productivity allowed. With any productivity,
-- supermagnetic -> robot -> electrolyte -> supermagnetic multiplied itself. No productivity on supermagnetic.

local g = require("lib.guard")
local expect, recipe, setting, done = g.expect, g.recipe, g.setting, g.done

local fix = "T02 Vesta supermagnetic loop"
setting(fix, "ske_vesta_legacy_recipes", false) -- Complex Mode off: recipes_overhaul.lua
setting(fix, "ske_realistic_gases", false)
recipe(fix, "fusion-construction-robot", "flying-robot-frame=2, ske_fusion_framework=1, ske_supermagnetic=25",
	"electrolyte=25!999, fusion-construction-robot=1")
local sm = recipe(fix, "ske_supermagnetic", "electrolyte=10", "ske_supermagnetic=10")
expect(fix, "ske_supermagnetic allow_productivity", tostring(sm.allow_productivity), "true")
g.no_productivity(sm)
done(fix, "ske_supermagnetic: no productivity")
