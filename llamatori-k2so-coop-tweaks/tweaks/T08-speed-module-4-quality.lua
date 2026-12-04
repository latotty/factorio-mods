-- T08. Speed module 4 quality (Secretas)
-- Factorio 2.1 divided quality effect values by 10. Secretas 2.0 had quality -0.3 (-3%) on its speed module 4 and
-- +0.3 (+3%) on its quality module 4. Its 2.1 update converted the quality module (0.03) but not the speed module,
-- so -0.3 is now -30% (speed module 3 is -2.5%) and a single module wipes out any quality bonus. Set -3%.

local g = require("lib.guard")
local num, fail, expect, done = g.num, g.fail, g.expect, g.done

local fix = "T08 speed module 4 quality"
local speed4 = data.raw.module["speed-module-4-S"]
if not speed4 then fail(fix, "module speed-module-4-S (Secretas)", "present", "missing") end
local e = speed4.effect
expect(fix, "speed-module-4-S effect", "speed " .. num(e.speed) .. ", quality " .. num(e.quality) .. ", consumption " .. num(e.consumption),
	"speed 0.7, quality -0.3, consumption 0.95")
expect(fix, "quality-module-4-S quality (Secretas, already 2.1 scale)", num(data.raw.module["quality-module-4-S"].effect.quality), "0.03")
e.quality = -0.03
done(fix, "speed-module-4-S: -3% quality")
