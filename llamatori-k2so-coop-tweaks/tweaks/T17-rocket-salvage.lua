-- T17. Rocket salvage ignores Fulgora Orbital Defence's escape-pod silo
-- Rocket Reusability's K2SO compatibility sizes the incomplete rocket parts from salvaging a rocket chunk by the
-- smallest rocket_parts_required of any rocket silo: 6% to 20% of it, at least 1-3 and at most 3-10. Fulgora Orbital
-- Defence adds hidden "fod-cargo-pod-launcher" silos (1 part, 2 on Paracelsin) for the scripted escape pod in its
-- space manufactory, so salvage dropped from 3-10 incomplete parts to 1.
-- Size it from the standard rocket silo instead, so no special-purpose silo can shrink it again.

local g = require("lib.guard")
local num, expect, setting, done = g.num, g.expect, g.setting, g.done

local fix = "T17 rocket salvage"
setting(fix, "enable-incomplete-rocket-parts", true)

local pod = data.raw["rocket-silo"]["fod-cargo-pod-launcher"]
expect(fix, "fod-cargo-pod-launcher rocket_parts_required", pod and num(pod.rocket_parts_required) or "missing", "1")

local silo = data.raw["rocket-silo"]["rocket-silo"]
local required = silo and silo.rocket_parts_required
expect(fix, "rocket-silo rocket_parts_required", num(required), "50")

local r = g.recipe(fix, "rocket-chunk-processing", "rocket-chunk=1", "incomplete-rocket-part=1-1, rocket-chunk=1@0.1!1")
-- Rocket Reusability's formula (compatibility/k2so.lua)
local minimum = math.max(1, math.min(3, math.floor(required * 0.06)))
local maximum = math.max(minimum, math.min(10, math.floor(required * 0.20)))
for _, x in pairs(r.results) do
	if x.name == "incomplete-rocket-part" then
		x.amount_min = minimum
		x.amount_max = maximum
	end
end
done(fix, "rocket chunk salvage gives " .. minimum .. "-" .. maximum .. " incomplete rocket parts")
