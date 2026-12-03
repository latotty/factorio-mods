-- T23. Duplicates hidden
-- 1. Advanced balancer: K2SO hides K2's "advanced" belt tier (the turbo belt replaces it at the same 60/s), but
--    lane-balancers' advanced lane splitter stayed visible next to the Turbo balancer. Its only unlock is K2SO's
--    hidden kr-logistic-4, so it could never be crafted. Hidden like the rest of that tier.
-- 2. Efficiency module 4 exists twice under the same name: Rubia's (-100% energy, Rubia science) and Secretas'
--    (-60%, nine sciences, later). Energy use bottoms out at -80%, which Rubia's reaches alone, so Secretas' adds
--    nothing. Its item, recipe and tech go (house rule).

local g = require("lib.guard")
local expect, remove_recipe, done = g.expect, g.remove_recipe, g.done
local R, T = data.raw.recipe, data.raw.technology

local fix = "T23 duplicates hidden"

local function hide(p)
	p.hidden = true
	p.hidden_in_factoriopedia = true
end

-- recipes that take the item as an ingredient: recycling (already hidden), K2 crushing, Paracelsin macerating,
-- Rubia yeeting
local function remove_users(item)
	local n = 0
	for name, r in pairs(R) do
		for _, i in pairs(r.ingredients or {}) do
			if i.name == item and not r.hidden then remove_recipe(fix, name) n = n + 1 break end
		end
	end
	return n
end

-- 1. Advanced balancer
local LANE = "kr-advanced-lane-splitter"
local splitter, item = data.raw["lane-splitter"][LANE], data.raw.item[LANE]
if not splitter or not item then g.fail(fix, "lane-splitter and item " .. LANE, "present", "missing") end
local belt = data.raw.item["kr-advanced-transport-belt"]
expect(fix, "kr-advanced-transport-belt item hidden (K2SO)", tostring(belt and belt.hidden), "true")
local tier = g.technology(fix, "kr-logistic-4")
expect(fix, "kr-logistic-4 hidden (K2SO)", tostring(tier.hidden), "true")
for name, e in pairs(data.raw["lane-splitter"]) do
	if e.next_upgrade == LANE then g.fail(fix, "lane splitters upgrading to " .. LANE, "none", name) end
end
hide(splitter)
hide(item)
splitter.next_upgrade = nil -- a hidden item may not sit in an upgrade chain (K2SO clears its advanced belt's too)
remove_recipe(fix, LANE)
local n = remove_users(LANE)
done(fix, LANE .. " hidden, " .. n .. " recipes using it removed")

-- 2. Secretas' efficiency module 4
local MODULE = "efficiency-module-4-S"
local module = data.raw.module[MODULE]
if not module then g.fail(fix, "module " .. MODULE .. " (Secretas)", "present", "missing") end
local rubia = data.raw.module["rubia-efficiency-module4"]
expect(fix, "rubia-efficiency-module4 consumption", g.num(rubia and rubia.effect.consumption), "-1")
expect(fix, MODULE .. " consumption", g.num(module.effect.consumption), "-0.6")
local tech = g.technology(fix, MODULE)
expect(fix, MODULE .. " tech unlocks", g.unlocks(tech), MODULE)
for name, t in pairs(T) do
	for _, p in pairs(t.prerequisites or {}) do
		if p == MODULE then g.fail(fix, "technologies requiring " .. MODULE, "none", name) end
	end
end
hide(module)
remove_recipe(fix, MODULE)
T[MODULE] = nil
n = remove_users(MODULE)
done(fix, MODULE .. " hidden with its tech, " .. n .. " recipes using it removed")
