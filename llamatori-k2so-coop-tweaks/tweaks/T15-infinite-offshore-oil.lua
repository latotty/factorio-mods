-- T15. Offshore oil is infinite (house rule)
-- K2's "Finite oil and mineral water" setting (on) makes crude oil wells run dry, and cargo-ships-oil-rig copies
-- that onto offshore oil. Land oil stays finite as the easy early source; offshore oil becomes the long-term one,
-- infinite like the uranium and mineral sludge from our Deep waters port.
-- Generated offshore wells are big (median 2.7M on a test map), so "normal" goes to 1M: a median well yields about
-- 270% (10 crude per cycle at 100%), and every well slows down to a 40% floor. Depletion 10 per cycle, as vanilla.

local g = require("lib.guard")
local num, expect, setting, done = g.num, g.expect, g.setting, g.done

local fix = "T15 infinite offshore oil"
setting(fix, "kr-finite-oil", true)
local r = data.raw.resource["offshore-oil"]
if not r then g.fail(fix, "resource offshore-oil", "present", "missing") end
expect(fix, "offshore-oil infinite / minimum / normal / depletion",
	tostring(r.infinite) .. " / " .. num(r.minimum) .. " / " .. num(r.normal) .. " / " .. num(r.infinite_depletion_amount),
	"false / 25000 / 100000 / 25")
local results = {}
for _, x in pairs(r.minable.results or {}) do results[#results + 1] = x.name .. "=" .. num(x.amount_min) .. "-" .. num(x.amount_max) end
expect(fix, "offshore-oil results", table.concat(results, ", "), "crude-oil=10-10")
r.infinite = true
r.normal = 1000000
r.minimum = 400000
r.infinite_depletion_amount = 10
done(fix, "offshore oil infinite, normal 1M, 40% floor")
