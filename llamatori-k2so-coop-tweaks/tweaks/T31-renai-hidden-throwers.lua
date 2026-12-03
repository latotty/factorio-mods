-- T31. No thrower recipes for inserters you can't get
-- Renai Transportation makes a thrower version of every inserter (1 inserter + 4 copper cable), including inserters
-- this pack hides (K2's superior long inserter, Rubia's long bulk and long stack inserters). Those thrower recipes
-- showed in Renai's thrower tech but could never be crafted. Hide them like their inserters.
-- Only does anything with Renai Transportation installed.

if not mods["RenaiTransportation"] then return end

local g = require("lib.guard")
local fix = "T31 Renai hidden throwers"

local removed = {}
for name, r in pairs(data.raw.recipe) do
	if string.find(name, "^RTThrower%-") and not r.hidden then
		for _, ing in pairs(r.ingredients or {}) do
			local item = data.raw.item[ing.name]
			if item and item.hidden and item.place_result and data.raw.inserter[item.place_result] then
				removed[#removed + 1] = name
			end
		end
	end
end
table.sort(removed)
g.expect(fix, "thrower recipes made from hidden inserters", table.concat(removed, ", "),
	"RTThrower-kr-superior-long-inserter-Recipe, RTThrower-rubia-long-bulk-inserter-Recipe, RTThrower-rubia-long-stack-inserter-Recipe")
for _, name in ipairs(removed) do g.remove_recipe(fix, name) end
