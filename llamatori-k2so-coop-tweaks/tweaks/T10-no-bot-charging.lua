-- T10. No bot charging at repair turrets
-- Port of "No Bot Charging Repair Turret" by GeneralTank (MIT license, Factorio 1.1 only):
-- https://mods.factorio.com/mod/No_Bot_Charging_Repair_Turret (license: licenses/T10-No_Bot_Charging_Repair_Turret-MIT.txt)
-- The repair turret is a roboport with one 10 MW charging spot, so passing robots queue there instead of at
-- real roboports. No charging spots, same as the original's one line.

local g = require("lib.guard")
local num, fail, expect, done = g.num, g.fail, g.expect, g.done

local fix = "T10 no bot charging at repair turrets"
local rt = data.raw.roboport["repair-turret"]
if not rt then fail(fix, "roboport repair-turret", "present", "missing") end
local offs = {}
for _, v in pairs(rt.charging_offsets or {}) do offs[#offs + 1] = num(v[1] or v.x) .. "," .. num(v[2] or v.y) end
expect(fix, "repair-turret charging_offsets", table.concat(offs, "; "), "0,-2.5")
expect(fix, "repair-turret charging_station_count", num(rt.charging_station_count), "nil")
rt.charging_offsets = {}
done(fix, "repair turrets have no charging spots")
