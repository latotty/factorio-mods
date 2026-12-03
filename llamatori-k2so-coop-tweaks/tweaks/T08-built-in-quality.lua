-- T08. Built-in quality 10x too high (Maraxsis)
-- Factorio 2.1 divided quality effect values by 10. Maraxsis still gives its hydro plants and K2's quantum
-- computer the 2.0 value 0.5 (meant +5%), which is now +50%. Set +5%.
-- Secretas' speed module 4 has the same slip on its penalty: quality -0.3 (meant -3%; speed module 3 is -2.5%,
-- Secretas' own quality module 4 is already on the 2.1 scale), so a single module wiped out any quality bonus. Set -3%.

local g = require("lib.guard")
local num, fail, expect, done = g.num, g.fail, g.expect, g.done

local fix = "T08 built-in quality"
for _, name in pairs({ "maraxsis-hydro-plant", "maraxsis-hydro-plant-extra-module-slots", "kr-quantum-computer" }) do
	local m = data.raw["assembling-machine"][name]
	if not m then fail(fix, "machine " .. name, "present", "missing") end
	local be = m.effect_receiver and m.effect_receiver.base_effect
	expect(fix, name .. " base quality", num(be and be.quality), "0.5")
	be.quality = 0.05
end
done(fix, "hydro plants and quantum computer: +5% quality")

local speed4 = data.raw.module["speed-module-4-S"]
if not speed4 then fail(fix, "module speed-module-4-S (Secretas)", "present", "missing") end
local e = speed4.effect
expect(fix, "speed-module-4-S effect", "speed " .. num(e.speed) .. ", quality " .. num(e.quality) .. ", consumption " .. num(e.consumption),
	"speed 0.7, quality -0.3, consumption 0.95")
expect(fix, "quality-module-4-S quality (Secretas, already 2.1 scale)", num(data.raw.module["quality-module-4-S"].effect.quality), "0.03")
e.quality = -0.03
done(fix, "speed-module-4-S: -3% quality")
