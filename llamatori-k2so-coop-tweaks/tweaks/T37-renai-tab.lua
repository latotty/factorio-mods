-- T37. Renai Transportation gets its own crafting tab
-- Renai's items were spread over two tabs: in Logistics the throwers sat next to their inserters, the bounce pads
-- and hatches had their own row and the belt ramps sat with the belts; in UTL's Trains tab the train ramps sat with
-- the signals and the payload wagon with the wagons. The user asked for them in one place (2026-11-30, option A).
-- A "Renai Transportation" tab next to Trains with four rows: throwers; bounce pads and hatches; belt ramps; train
-- ramps and the payload wagon. Display only, so it is safe for a running save.
-- Items are picked by their Renai icon, among the visible items in the Logistics and Trains tabs, so a Renai update
-- never stops loading: a new item lands in the bounce pad row. Lickmaw balls (Gleba food) stay with Gleba's produce.
-- Only does anything with Renai Transportation installed.

if not mods["RenaiTransportation"] then return end

local g = require("lib.guard")
local fix = "T37 Renai tab"

local GROUP = "llamatori-renai"
local ROWS = {
	throwers = GROUP .. "-throwers",
	pads = GROUP .. "-pads",
	belt_ramps = GROUP .. "-belt-ramps",
	trains = GROUP .. "-trains",
}
local FROM_TABS = { logistics = true, ["utl-trains"] = true }

local function renai_icon(p)
	if p.icon and string.find(p.icon, "__RenaiTransportation__", 1, true) then return true end
	for _, layer in pairs(p.icons or {}) do
		if layer.icon and string.find(layer.icon, "__RenaiTransportation__", 1, true) then return true end
	end
	return false
end

local function row_of(name)
	if name == "RTThrower-EjectorHatchRT" then return "pads" end
	if string.find(name, "^RTThrower%-") then return "throwers" end
	if string.find(name, "BeltRamp", 1, true) then return "belt_ramps" end
	if string.find(name, "TrainRamp", 1, true) or string.find(name, "Wagon", 1, true) then return "trains" end
	return "pads"
end

-- every item type (item, capsule, rail-planner, item-with-entity-data, ...)
local item_types = {}
if defines and defines.prototypes and defines.prototypes.item then
	for type_name in pairs(defines.prototypes.item) do item_types[#item_types + 1] = type_name end
else
	item_types = {"item", "item-with-entity-data", "rail-planner", "capsule"}
end

local subgroups = data.raw["item-subgroup"]
local picked = { throwers = {}, pads = {}, belt_ramps = {}, trains = {} }
local moved = {}
for _, type_name in ipairs(item_types) do
	for name, p in pairs(data.raw[type_name] or {}) do
		local sg = p.subgroup and subgroups[p.subgroup]
		if not p.hidden and sg and FROM_TABS[sg.group] and renai_icon(p) then
			local row = row_of(name)
			-- keep each item's old place as its sort key; burner throwers first, the ejector hatch after the hatch
			-- (space as separator: it sorts before "-", so "a" comes before "a-a")
			local key = (sg.order or "") .. " " .. (p.order or "") .. " " .. name
			if row == "throwers" and string.find(name, "burner", 1, true) then key = "0" .. key end
			if name == "RTThrower-EjectorHatchRT" then key = "cb f-b " .. name end
			local list = picked[row]
			list[#list + 1] = { proto = p, key = key }
			moved[name] = { to = ROWS[row], from = p.subgroup }
		end
	end
end

data:extend({
	{
		type = "item-group",
		name = GROUP,
		order = "ac", -- right after UTL's Trains tab ("ab")
		icon = "__RenaiTransportation__/graphics/icons/BouncePlate.png",
		icon_size = 64,
	},
	{ type = "item-subgroup", name = ROWS.throwers, group = GROUP, order = "a" },
	{ type = "item-subgroup", name = ROWS.pads, group = GROUP, order = "b" },
	{ type = "item-subgroup", name = ROWS.belt_ramps, group = GROUP, order = "c" },
	{ type = "item-subgroup", name = ROWS.trains, group = GROUP, order = "d" },
})

local counts = {}
for _, row in ipairs({"throwers", "pads", "belt_ramps", "trains"}) do
	local list = picked[row]
	table.sort(list, function(a, b) return a.key < b.key end)
	for i, entry in ipairs(list) do
		entry.proto.subgroup = ROWS[row]
		entry.proto.order = string.format("%03d", i)
	end
	counts[#counts + 1] = row .. " " .. #list
end

-- recipes that copied their item's old row (recycling, macerating) follow it; ones with a tab of their own
-- (Crapapult's yeeting recipes) stay
local function item_of(r)
	if r.main_product then return r.main_product end
	if r.results and #r.results == 1 then return r.results[1].name end
	if r.ingredients and #r.ingredients == 1 then return r.ingredients[1].name end
	return nil
end
local recipes = 0
for _, r in pairs(data.raw.recipe) do
	local item = r.subgroup and item_of(r)
	local m = item and moved[item]
	if m and r.subgroup == m.from then
		r.subgroup = m.to
		recipes = recipes + 1
	end
end

g.done(fix, table.concat(counts, ", ") .. " items; " .. recipes .. " recipes that copied their item's row moved too")
