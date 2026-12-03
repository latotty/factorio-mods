-- T11. Repair turret recipe (house rule)
-- Repair Turret keeps its original vanilla-style recipe (15 gears, 10 green circuits, 5 steel) in K2SO, which
-- rebuilds turrets and roboports from K2 parts. As a Muluna reward it gets Muluna aluminium and K2 parts:
-- 10 aluminium plates, 5 steel beams, 10 advanced circuits, 10 repair packs. Its recycling recipe was generated
-- from the old ingredients, so rebuild it as 25% of the new ones. (K2 crushing / macerating only destroy it.)

local g = require("lib.guard")
local expect, recipe, done = g.expect, g.recipe, g.done

local fix = "T11 repair turret recipe"
local r = recipe(fix, "repair-turret", "electronic-circuit=10, iron-gear-wheel=15, steel-plate=5", "repair-turret=1")
local rec = recipe(fix, "repair-turret-recycling", "repair-turret=1",
	"electronic-circuit=2+0.5, iron-gear-wheel=3+0.75, steel-plate=1+0.25")
for _, item in pairs({ "aluminum-plate", "kr-steel-beam", "advanced-circuit", "repair-pack" }) do
	expect(fix, "item " .. item, tostring(data.raw.item[item] ~= nil or data.raw["repair-tool"][item] ~= nil), "true")
end
r.ingredients = {
	{ type = "item", name = "aluminum-plate", amount = 10 },
	{ type = "item", name = "kr-steel-beam", amount = 5 },
	{ type = "item", name = "advanced-circuit", amount = 10 },
	{ type = "item", name = "repair-pack", amount = 10 },
}
local results = {}
for _, i in pairs(r.ingredients) do
	local a = i.amount * 0.25
	results[#results + 1] = { type = "item", name = i.name, amount = math.floor(a), extra_count_fraction = a - math.floor(a) }
end
rec.results = results
done(fix, "10 aluminium, 5 steel beams, 10 advanced circuits, 10 repair packs; recycling rebuilt")
