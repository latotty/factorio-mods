-- Guard helpers shared by the tweaks in tweaks/.
--
-- Every tweak first checks that its target still looks exactly like it did when the tweak was written. If a mod
-- update or a startup setting change broke that, loading stops with an error naming the tweak (T01, T02, ...)
-- and showing expected vs found, so the tweak gets rechecked instead of silently doing the wrong thing.

local g = {}

g.MOD = "llamatori-k2so-coop-tweaks"

function g.num(v) return v == nil and "nil" or string.format("%.6g", v) end

-- "name=amount", plus "+extra_count_fraction", "@independent_probability", "!ignored_by_productivity"
function g.entry(x)
	local num = g.num
	local s = x.name .. "=" .. (x.amount and num(x.amount) or (num(x.amount_min) .. "-" .. num(x.amount_max)))
	if x.extra_count_fraction and x.extra_count_fraction ~= 0 then s = s .. "+" .. num(x.extra_count_fraction) end
	if x.independent_probability then s = s .. "@" .. num(x.independent_probability) end
	if x.ignored_by_productivity then s = s .. "!" .. num(x.ignored_by_productivity) end
	return s
end

-- Sorted "name=amount, ..." of an ingredient or result list.
function g.list(l)
	local t = {}
	for _, x in pairs(l or {}) do t[#t + 1] = g.entry(x) end
	table.sort(t)
	return table.concat(t, ", ")
end

function g.fail(fix, what, expected, found)
	error(string.format(
		"\n[%s] fix \"%s\": %s changed.\n  expected: %s\n  found:    %s\n"
			.. "A mod update or a startup setting change broke what this fix was written for. Recheck the fix (README.md) before playing.",
		g.MOD, fix, what, expected, found), 0)
end

function g.expect(fix, what, found, expected)
	if found ~= expected then g.fail(fix, what, expected, found) end
end

-- Check a recipe's ingredients and results exactly, return it.
function g.recipe(fix, name, ingredients, results)
	local r = data.raw.recipe[name]
	if not r then g.fail(fix, "recipe " .. name, "present", "missing") end
	g.expect(fix, name .. " ingredients", g.list(r.ingredients), ingredients)
	g.expect(fix, name .. " results", g.list(r.results), results)
	return r
end

-- Check a startup setting the fix's target depends on.
function g.setting(fix, name, value)
	local s = settings.startup[name]
	g.expect(fix, "startup setting " .. name, s and tostring(s.value) or "missing", tostring(value))
end

function g.done(fix, msg) log("[" .. g.MOD .. "] " .. fix .. ": " .. msg) end

-- Check a technology exists, return it.
function g.technology(fix, name)
	local t = data.raw.technology[name]
	if not t then g.fail(fix, "technology " .. name, "present", "missing") end
	return t
end

-- "pack=amount, ... x<count> <time>s" of a technology's research unit
function g.tech_cost(t)
	local num = g.num
	local ing = {}
	for _, i in pairs(t.unit and t.unit.ingredients or {}) do ing[#ing + 1] = (i[1] or i.name) .. "=" .. num(i[2] or i.amount) end
	table.sort(ing)
	return table.concat(ing, ", ") .. " x" .. num(t.unit and t.unit.count) .. " " .. num(t.unit and t.unit.time) .. "s"
end

-- Recipes a technology unlocks, in order.
function g.unlocks(t)
	local r = {}
	for _, e in pairs(t.effects or {}) do
		if e.type == "unlock-recipe" then r[#r + 1] = e.recipe end
	end
	return table.concat(r, ", ")
end

-- No productivity of any kind. In Factorio 2.1 allow_productivity = false only keeps productivity modules out; a
-- machine's built-in productivity (foundry, biochamber, Lumber Mill, ...) and research still apply. Only
-- maximum_productivity caps those too (tested: foundry pipe casting 11 crafts -> 17 pipes, with 0 -> 11).
function g.no_productivity(r)
	r.allow_productivity = false
	r.maximum_productivity = 0
end

-- Hide a recipe and take it out of every technology that unlocks it.
function g.remove_recipe(fix, name)
	local r = data.raw.recipe[name]
	r.hidden = true
	r.enabled = false
	for _, tech in pairs(data.raw.technology) do
		local effects = tech.effects
		if effects then
			for i = #effects, 1, -1 do
				if effects[i].type == "unlock-recipe" and effects[i].recipe == name then table.remove(effects, i) end
			end
		end
	end
	g.done(fix, "removed " .. name)
end

return g
