-- T25. Recipes that could never run
-- 1. Razi's advanced chemical asteroid crushing makes vanilla ammonia, which K2SO hides in favour of K2 ammonia
--    (nothing takes it, so the crusher clogs). The basic chemical crushing already makes K2 ammonia; switch it too.
-- 2. Muluna makes one telescope recipe per planet, pinned to that planet's pressure, gravity, temperature and
--    magnetic field as they were when Muluna loaded. Rubia then sets its own temperature to 324 (was 288), so a
--    telescope on Rubia could never observe. Re-read every observation recipe's conditions from its planet.

local g = require("lib.guard")
local expect, done = g.expect, g.done
local R = data.raw.recipe

-- 1. ammonia
local fix = "T25 dead outputs: ammonia"
if not (data.raw.fluid["ammonia"] and data.raw.fluid["ammonia"].hidden) then
	g.fail(fix, "vanilla ammonia hidden (K2SO)", "hidden", "visible or missing")
end
if not data.raw.fluid["kr-ammonia"] then g.fail(fix, "fluid kr-ammonia (K2)", "present", "missing") end
g.recipe(fix, "chemical-asteroid-crushing", "chemical-asteroid-chunk=1", "chemical-asteroid-chunk=1@0.2, kr-ammonia=20")
local makers = {}
for name, r in pairs(R) do
	if not r.hidden then
		for _, x in pairs(r.results or {}) do
			if x.type == "fluid" and x.name == "ammonia" then makers[#makers + 1] = name break end
		end
	end
end
table.sort(makers)
expect(fix, "visible recipes making hidden ammonia", table.concat(makers, ", "), "advanced-chemical-asteroid-crushing")
local r = g.recipe(fix, "advanced-chemical-asteroid-crushing", "chemical-asteroid-chunk=1", "ammonia=32, chemical-asteroid-chunk=1@0.05")
for _, x in pairs(r.results) do
	if x.name == "ammonia" then x.name = "kr-ammonia" end
end
done(fix, "advanced-chemical-asteroid-crushing makes 32 kr-ammonia")

-- 2. Muluna telescope observations
fix = "T25 dead outputs: telescope conditions"
local changed, checked = {}, 0
for name, r in pairs(R) do
	local planet_name = name:match("^muluna%-telescope%-observation%-(.+)$")
	local planet = planet_name and data.raw.planet[planet_name]
	if planet and r.surface_conditions then
		checked = checked + 1
		for _, c in pairs(r.surface_conditions) do
			local p = data.raw["surface-property"][c.property]
			local want = (planet.surface_properties or {})[c.property] or (p and p.default_value)
			if want and (c.min ~= want or c.max ~= want) then
				changed[#changed + 1] = name .. " " .. c.property .. " " .. g.num(c.min) .. " -> " .. g.num(want)
				c.min, c.max = want, want
			end
		end
	end
end
table.sort(changed)
if checked < 10 then g.fail(fix, "Muluna telescope observation recipes", "one per planet", tostring(checked)) end
expect(fix, "telescope conditions out of date", table.concat(changed, "; "), "muluna-telescope-observation-rubia temperature 288 -> 324")
done(fix, "re-read " .. checked .. " observation recipes; fixed " .. table.concat(changed, "; "))
