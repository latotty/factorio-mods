-- The flow limit valve: a copy of the pump that runs on a hidden "drive" fluid instead of
-- electricity. A fluid power source that doesn't burn its fluid gives
--   energy per tick = fluid_usage_per_tick * temperature * heat capacity,
-- so with the usage fixed for 100 degrees, a drive at 25 degrees gives a quarter of the power and
-- the valve pumps at a quarter of its speed, steadily every tick. The script sets the temperature
-- from the limit (control.lua) and keeps the drive topped up.

local util = require("util")

local NAME = "llwz-flow-limit-valve"
local DRIVE = NAME .. "-drive"
local MAX_TEMPERATURE = 100 -- drive temperature = percent of the valve's top speed
local HEAT_CAPACITY = 1 -- J per unit per degree: with the 1 W valve, 100 units last about 2.8 hours
local TINT = { r = 1, g = 0.7, b = 0.35, a = 1 }

local icons = { { icon = "__base__/graphics/icons/pump.png", icon_size = 64, tint = TINT } }

local function tint(directions)
  if not directions then return end
  for _, direction in pairs({ "north", "east", "south", "west" }) do
    local graphic = directions[direction]
    if graphic then
      for _, layer in pairs(graphic.layers or { graphic }) do
        if not layer.draw_as_shadow then layer.tint = TINT end
      end
    end
  end
end

local valve = table.deepcopy(data.raw.pump.pump)
valve.name = NAME
valve.icons = icons
valve.icon = nil
valve.minable = { mining_time = 0.2, result = NAME }
valve.placeable_by = nil
valve.next_upgrade = nil
valve.fast_replaceable_group = "pump" -- can be placed straight over a pump
-- the power section can't be hidden from the tooltip and window, so keep its number small; the
-- speed only depends on the share of this power the valve gets
valve.energy_usage = "1W"
tint(valve.animations)
valve.energy_source = {
  type = "fluid",
  burns_fluid = false,
  scale_fluid_usage = false,
  destroy_non_fuel_fluid = false,
  maximum_temperature = MAX_TEMPERATURE,
  -- set by hand: the game's own value is rounded down and made valves run 0.012% slow; 0.05% to
  -- spare, and control.lua reads the stored value back to aim exactly
  fluid_usage_per_tick = util.parse_energy(valve.energy_usage) / (MAX_TEMPERATURE * HEAT_CAPACITY) * 1.0005,
  render_no_power_icon = false,
  render_no_network_icon = false,
  hide_from_stats = true,
  fluid_box = { volume = 100, pipe_connections = {}, filter = DRIVE, production_type = "input" },
}

local item = table.deepcopy(data.raw.item.pump)
item.name = NAME
item.icons = icons
item.icon = nil
item.place_result = NAME
item.order = (item.order or "") .. "-b[flow-limit-valve]"

data:extend({
  valve,
  item,
  {
    type = "recipe",
    name = NAME,
    enabled = false,
    energy_required = 2,
    ingredients = {
      { type = "item", name = "pump", amount = 1 },
      { type = "item", name = "electronic-circuit", amount = 2 },
    },
    results = { { type = "item", name = NAME, amount = 1 } },
  },
  {
    type = "fluid",
    name = DRIVE,
    icons = icons,
    default_temperature = 0,
    max_temperature = MAX_TEMPERATURE,
    heat_capacity = HEAT_CAPACITY .. "J",
    base_color = { 1, 0.6, 0.2 },
    flow_color = { 1, 0.7, 0.35 },
    auto_barrel = false,
    hidden = true,
    hidden_in_factoriopedia = true,
  },
  -- the limit is kept in the valve's circuit condition, "flow limit < N" (or "< signal"), so
  -- blueprints, copy-paste and undo carry it; this signal is never sent, so it reads as 0
  {
    type = "virtual-signal",
    name = NAME,
    icons = icons,
    subgroup = "virtual-signal",
    order = "z[llwz-flow-limit-valve]",
    hidden = true,
  },
})
