-- T26. Enemies resist K2's explosion like a normal explosion
-- K2 gives its explosive turret rocket, explosive railgun shell, laser artillery and bomb waves their own damage type,
-- kr-explosion, so the blast (it has no friend-or-foe filter) spares stone walls, which are immune to it. No enemy
-- resists it, so these weapons ignore every enemy's explosion resistance. K2SO already copies the explosion resistance
-- to kr-explosion on asteroids; do the same for every enemy: units, nests, worms, demolishers and their segments,
-- pentapods and their legs.

local g = require("lib.guard")
local fix = "T26 enemy K2 explosion resistance"

if not data.raw["damage-type"]["kr-explosion"] then g.fail(fix, "damage type kr-explosion (K2)", "present", "missing") end

local types = {"unit", "spider-unit", "spider-leg", "segmented-unit", "segment", "unit-spawner", "turret"}
local already, by_type, changed = {}, {}, 0
for _, t in ipairs(types) do
	for name, p in pairs(data.raw[t] or {}) do
		-- type "turret" also holds non-enemy turrets; worms sit in the "enemies" subgroup
		if t ~= "turret" or p.subgroup == "enemies" then
			local explosion, has_kr
			for _, r in pairs(p.resistances or {}) do
				if r.type == "explosion" then explosion = r end
				if r.type == "kr-explosion" then has_kr = true end
			end
			if has_kr then
				already[#already + 1] = t .. " " .. name
			elseif explosion then
				-- enemy mods share one resistances table between several units: copy before adding
				p.resistances = table.deepcopy(p.resistances)
				table.insert(p.resistances, {type = "kr-explosion", decrease = explosion.decrease, percent = explosion.percent})
				changed = changed + 1
				by_type[t] = (by_type[t] or 0) + 1
			end
		end
	end
end
table.sort(already)
g.expect(fix, "enemies that already resist kr-explosion", table.concat(already, ", "), "")
if changed < 50 then g.fail(fix, "enemy prototypes with an explosion resistance", "50 or more", tostring(changed)) end

local parts = {}
for _, t in ipairs(types) do
	if by_type[t] then parts[#parts + 1] = by_type[t] .. " " .. t end
end
g.done(fix, changed .. " enemy prototypes now resist kr-explosion like explosion (" .. table.concat(parts, ", ") .. ")")
