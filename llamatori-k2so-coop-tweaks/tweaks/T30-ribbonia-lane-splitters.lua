-- T30. Pressed lane splitters are a cheaper extra, not the only way (the user's idea)
-- Ribbonia's "ribbonia-yoink-lane-splitters" setting (on by default) turns every lane splitter recipe into
-- 1 splitter -> 2 lane splitters in its pneumatic press (the fluid recycler) and moves them all into its own Lane
-- balancers tech, so lane splitters waited for Ribbonia science, and a running save lost them until then.
-- We turn that setting off (mod-settings.dat), so the normal recipes and unlocks stay, and add the press recipes as
-- extras ("<lane splitter>-pressing"), unlocked by the same Lane balancers tech Ribbonia would have made (same name,
-- cost, prerequisite and icon). Crafting time is twice the normal recipe's, as Ribbonia does it.
-- Only does anything with Ribbonia installed.

if not mods["ribbonia"] then return end

local g = require("lib.guard")
local fix = "T30 pressed lane splitters"

g.setting(fix, "ribbonia-yoink-lane-splitters", false)
if data.raw.technology["ribbonia-tech-lane-splitter"] then
	g.fail(fix, "technology ribbonia-tech-lane-splitter", "missing (setting off)", "present")
end
if not data.raw["recipe-category"]["pneumatic-pressing"] then
	g.fail(fix, "recipe category pneumatic-pressing (Liquid Recycler)", "present", "missing")
end
g.technology(fix, "ribbonia-tech-rocket-part")

local made, effects = {}, {}
for name, item in pairs(data.raw.item) do
	if string.find(name, "lane%-splitter$") and not item.hidden then
		local splitter = string.gsub(name, "lane%-", "")
		local r = data.raw.recipe[name]
		if data.raw.item[splitter] and r and not r.hidden then
			local icons = item.icons and table.deepcopy(item.icons) or {{icon = item.icon, icon_size = item.icon_size or 64}}
			icons[#icons + 1] = {icon = "__liquid_recycler__/graphics/squeezing.png", icon_size = 64, scale = 0.25, shift = {8, 8}}
			local pressed = {
				type = "recipe",
				name = name .. "-pressing",
				localised_name = {"", {"?", {"entity-name." .. name}, {"item-name." .. name}}, " (pressed)"},
				icons = icons,
				subgroup = item.subgroup,
				order = (item.order or "") .. "-pressing",
				categories = {"pneumatic-pressing"},
				ingredients = {{type = "item", name = splitter, amount = 1}},
				results = {{type = "item", name = name, amount = 2}},
				main_product = name,
				energy_required = (r.energy_required or 0.5) * 2,
				surface_conditions = table.deepcopy(r.surface_conditions),
				enabled = false,
				allow_productivity = false,
				auto_recycle = false,
			}
			data:extend({pressed})
			made[#made + 1] = pressed.name
			effects[#effects + 1] = {type = "unlock-recipe", recipe = pressed.name}
		end
	end
end
table.sort(made)
g.expect(fix, "pressed lane splitter recipes", table.concat(made, ", "), "express-lane-splitter-pressing, "
	.. "fast-lane-splitter-pressing, kr-superior-lane-splitter-pressing, lane-splitter-pressing, turbo-lane-splitter-pressing")
table.sort(effects, function(a, b) return a.recipe < b.recipe end)

data:extend({{
	type = "technology",
	name = "ribbonia-tech-lane-splitter",
	icons = {
		{icon = "__base__/graphics/technology/logistics-1.png", icon_size = 256},
		{icon = "__liquid_recycler__/graphics/squeezing.png", icon_size = 64, scale = 2},
	},
	prerequisites = {"ribbonia-tech-rocket-part"},
	unit = {
		count = 1500,
		ingredients = {
			{"automation-science-pack", 1}, {"logistic-science-pack", 1}, {"production-science-pack", 1},
			{"space-science-pack", 1}, {"ribbonia-alien-science-pack", 1},
		},
		time = 60,
	},
	effects = effects,
	order = "a-f-a",
}})

g.done(fix, "added " .. table.concat(made, ", ") .. " in the Lane balancers tech")
