-- T14. Seas stay ship-only (house rule)
-- Wooden platforms (wooden_platform, needed by our Deep waters port) carry belts, inserters, pipes and turrets.
-- They could be placed on Fulgora's oil sea, Aquilo's ocean and Gleba's wetlands too, which would let belts
-- cross what Spoiled Trenches and Aquilo Trenches mean to be ship-only. Limit them to water.
-- Floating electric poles: with cargo-ships-floating-electric-pole's two startup settings off, that mod gives
-- the sea tiles an "offshore_pole" layer the pole may not touch, but only the four tiles it knows
-- (talandar_cargo_ships_tweaks forced the settings on, we don't use it). Fulgora's two "-2" oil-sea tiles,
-- Aquilo's brash ice and our Aquilo trench were left out, so poles still went there. Every water tile that
-- Fulgora or Aquilo generates now gets the layer.

local g = require("lib.guard")
local expect, setting, done = g.expect, g.setting, g.done

local fix = "T14 wooden platforms only on water"
setting(fix, "floating_pole_fulgora", false)
setting(fix, "floating_pole_aquilo", false)
local item = data.raw.item["wooden-platform"]
if not item then g.fail(fix, "item wooden-platform", "present", "missing") end
local tile = item.place_as_tile
expect(fix, "wooden-platform tile_condition", table.concat(tile.tile_condition or {}, ", "),
	"water, deepwater, water-green, deepwater-green, water-mud, water-shallow, oil-ocean-shallow, oil-ocean-shallow-2, "
		.. "oil-ocean-deep, oil-ocean-deep-2, ammoniacal-ocean, ammoniacal-ocean-2, brash-ice, wetland-light-green-slime, "
		.. "wetland-green-slime, wetland-light-dead-skin, wetland-dead-skin, wetland-pink-tentacle, wetland-red-tentacle, "
		.. "wetland-yumako, wetland-jellynut, wetland-blue-slime, gleba-deep-lake")
tile.tile_condition = { "water", "deepwater", "water-green", "deepwater-green", "water-mud", "water-shallow" }
done(fix, "wooden platforms only on water")

fix = "T14 floating poles off Fulgora and Aquilo"
if not data.raw["collision-layer"]["offshore_pole"] then
	g.fail(fix, "collision-layer offshore_pole (cargo-ships-floating-electric-pole)", "present", "missing")
end
local pole = data.raw["electric-pole"]["floating-electric-pole"]
local rule = pole and pole.tile_buildability_rules and pole.tile_buildability_rules[1]
local blocked = {}
for layer, on in pairs(rule and rule.colliding_tiles and rule.colliding_tiles.layers or {}) do
	if on then blocked[#blocked + 1] = layer end
end
table.sort(blocked)
expect(fix, "floating-electric-pole colliding_tiles layers", table.concat(blocked, ", "), "offshore_pole")
local open = {}
for _, planet in pairs({ "fulgora", "aquilo" }) do
	local mgs = data.raw.planet[planet] and data.raw.planet[planet].map_gen_settings
	local tiles = mgs and mgs.autoplace_settings and mgs.autoplace_settings.tile and mgs.autoplace_settings.tile.settings
	if not tiles then g.fail(fix, "planet " .. planet .. " tile autoplace settings", "present", "missing") end
	for name in pairs(tiles) do
		local layers = data.raw.tile[name] and data.raw.tile[name].collision_mask and data.raw.tile[name].collision_mask.layers
		if layers and layers.water_tile and not layers.offshore_pole then open[#open + 1] = name end
	end
end
table.sort(open)
expect(fix, "Fulgora and Aquilo water tiles without offshore_pole", table.concat(open, ", "),
	"aquilo-trench, brash-ice, oil-ocean-deep-2, oil-ocean-shallow-2")
for _, name in pairs(open) do
	local t = data.raw.tile[name]
	t.collision_mask = table.deepcopy(t.collision_mask) -- the mask table may be shared with tiles elsewhere
	t.collision_mask.layers.offshore_pole = true
end
done(fix, "offshore_pole added to " .. table.concat(open, ", ") .. "; every Fulgora and Aquilo water tile has it")
