-- Flow limit valve: keeps each valve's drive fluid at the temperature that makes it pump at its
-- limit (see data.lua), refills it, follows signals, and shows the limit in the status line and in a
-- panel beside the valve window.
--
-- The limit lives in the valve's circuit condition:
--   no condition (or one of your own)  no limit, full speed
--   "flow limit < N"                   at most N fluid per second
--   "flow limit < signal"              at most the signal's value per second
-- The flow limit signal is never sent, so it reads as 0: the condition is true (valve on) for any
-- limit above 0, and false (valve off) at 0.

local NAME = "llwz-flow-limit-valve"
local DRIVE = NAME .. "-drive"
local SIGNAL = { type = "virtual", name = NAME }
local MAX_TEMPERATURE = 100
local HEAT_CAPACITY = 1 -- must match data.lua
local OVERSHOOT = 1.0001 -- aim a hair above the limit so the speed readout shows the round number
local REFILL_BELOW = 50 -- drive units; 100 last about 2.8 hours

local FRAME = NAME
local MODE = NAME .. "-mode"
local SLIDER = NAME .. "-slider"
local FIELD = NAME .. "-field"
local PICK = NAME .. "-signal"
local MODES = { "off", "fixed", "signal" }
local MODE_INDEX = { off = 1, fixed = 2, signal = 3 }
local DEFAULT_SIGNAL = { type = "virtual", name = "signal-F" }
local SPECIAL = { ["signal-each"] = true, ["signal-anything"] = true, ["signal-everything"] = true }
local RED, GREEN = defines.wire_connector_id.circuit_red, defines.wire_connector_id.circuit_green
local CHECK_PER_RUN = 25 -- valves re-checked every 60 ticks (settings changed elsewhere, refill)

-- Statuses that only reflect the limit (a valve below full speed reports low power, one at 0 is
-- disabled by its condition); anything else is shown as the game has it.
local SHOW_LIMIT = {
  [defines.entity_status.working] = true,
  [defines.entity_status.normal] = true,
  [defines.entity_status.low_power] = true,
  [defines.entity_status.no_power] = true,
  [defines.entity_status.disabled_by_control_behavior] = true,
}

-- Per prototype: the drive's fluid box index and how far the stored fluid usage is from exact.
-- Computed from prototypes only, so the same on every client.
local calibration = {}
local function calibrate(valve)
  local found = calibration[valve.name]
  if found then return found end
  local proto = valve.prototype
  local index
  for i = 1, valve.fluids_count do
    local box = valve.get_fluid_box_prototype(i)
    if box and box.filter and box.filter.name == DRIVE then index = i end
  end
  local usage = proto.fluid_energy_source_prototype.fluid_usage_per_tick
  found = { index = index, factor = usage * MAX_TEMPERATURE * HEAT_CAPACITY / proto.energy_usage }
  calibration[valve.name] = found
  return found
end

local function is_valve(entity)
  if not (entity and entity.valid) then return false end
  if entity.type == "entity-ghost" then return entity.ghost_name == NAME end
  return entity.name == NAME
end

---Top speed in fluid per second, quality included.
local function top_speed(entity)
  local proto = entity.type == "entity-ghost" and entity.ghost_prototype or entity.prototype
  return proto.get_pumping_speed(entity.quality) * 60
end

---"off", "fixed" or "signal", and the condition.
local function setting(entity)
  local behaviour = entity.get_control_behavior()
  if not (behaviour and behaviour.circuit_enable_disable) then return "off" end
  local condition = behaviour.circuit_condition
  local first = condition and condition.first_signal
  if not (first and first.type == "virtual" and first.name == NAME) then return "off" end
  return condition.second_signal and "signal" or "fixed", condition
end

---Limit in fluid per second, or nil for no limit (ghosts in signal mode: nil, no wires yet).
local function limit_of(entity, mode, condition)
  if mode == "fixed" then return math.max(0, condition.constant or 0) end
  if mode == "signal" and entity.type ~= "entity-ghost" then
    return math.max(0, entity.get_signal(condition.second_signal, RED, GREEN) or 0)
  end
  return nil
end

local function signal_icon(signal)
  local tags = {
    item = "item", fluid = "fluid", virtual = "virtual-signal", entity = "entity", recipe = "recipe",
    ["space-location"] = "space-location", ["asteroid-chunk"] = "asteroid-chunk", quality = "quality",
  }
  local tag = tags[signal.type or "item"]
  return tag and ("[" .. tag .. "=" .. signal.name .. "]") or signal.name
end

local function set_status(entry, mode, condition, limit)
  local valve = entry.valve
  local key
  if mode == "off" or not SHOW_LIMIT[valve.status] then
    key = "game"
  else
    key = mode .. ":" .. limit .. ":" .. (condition.second_signal and condition.second_signal.name or "")
  end
  if entry.status_key == key then return end
  entry.status_key = key
  if key == "game" then
    valve.custom_status = nil
    return
  end
  local label = mode == "fixed" and { "llwz-flow-limit-valve.status-fixed", tostring(limit) }
    or { "llwz-flow-limit-valve.status-signal", signal_icon(condition.second_signal), tostring(limit) }
  valve.custom_status = {
    diode = limit > 0 and defines.entity_status_diode.green or defines.entity_status_diode.yellow,
    label = label,
  }
end

---Bring a valve's drive in line with its setting: temperature, refill, status, signal tracking.
local function apply(valve)
  if not (valve and valve.valid and valve.name == NAME) then return end
  local unit = valve.unit_number
  local entry = storage.valves[unit]
  if not entry then
    entry = { valve = valve }
    storage.valves[unit] = entry
    script.register_on_object_destroyed(valve)
  end
  local mode, condition = setting(valve)
  local limit = limit_of(valve, mode, condition)
  local cal = calibrate(valve)
  local temperature = MAX_TEMPERATURE
  if limit then
    temperature = math.min(MAX_TEMPERATURE, MAX_TEMPERATURE * limit / top_speed(valve) * OVERSHOOT / cal.factor)
  end
  -- the stored temperature comes back as a float, so compare with what was set last
  local drive = valve.get_fluid(cal.index)
  if not drive or drive.amount < REFILL_BELOW or entry.temperature ~= temperature then
    valve.set_fluid(cal.index, { name = DRIVE, amount = 100, temperature = temperature })
    entry.temperature = temperature
  end
  set_status(entry, mode, condition, limit or 0)
  storage.signal_valves[unit] = mode == "signal" and entry or nil
end

local function forget(unit)
  storage.valves[unit] = nil
  storage.signal_valves[unit] = nil
end

local function apply_all()
  for unit, entry in pairs(storage.valves) do
    if not entry.valve.valid then forget(unit) end
  end
  for _, surface in pairs(game.surfaces) do
    for _, valve in pairs(surface.find_entities_filtered{ name = NAME }) do
      local entry = storage.valves[valve.unit_number]
      if entry then entry.temperature = nil end -- recalibrate after a mod change
      apply(valve)
    end
  end
end

---------------------------------------------------------------------------------------------------
-- Panel

local function open_refs(player_index)
  local refs = storage.open[player_index]
  if refs and refs.entity.valid and refs.mode.valid then return refs end
end

local function destroy_panel(player)
  local frame = player.gui.relative[FRAME]
  if frame then frame.destroy() end
  storage.open[player.index] = nil
end

---Show the valve's current setting. While the player is typing something that is not a number yet
---(refs.typing), the field is left alone unless force_text is set.
local function refresh(refs, force_text)
  local entity = refs.entity
  local mode, condition = setting(entity)
  local top = math.floor(top_speed(entity) + 0.5)
  refs.mode.selected_index = MODE_INDEX[mode]
  refs.fixed_row.visible = mode == "fixed"
  refs.signal_row.visible = mode == "signal"
  if refs.slider.get_slider_maximum() ~= top then refs.slider.set_slider_minimum_maximum(0, top) end
  if mode == "fixed" then
    local limit = condition.constant or 0
    refs.last_limit = limit
    local shown = math.min(limit, top)
    if refs.slider.slider_value ~= shown then refs.slider.slider_value = shown end
    if force_text or not refs.typing then
      refs.typing = false
      local text = tostring(limit)
      if refs.field.text ~= text then refs.field.text = text end
    end
  elseif mode == "signal" then
    refs.last_signal = condition.second_signal
    refs.pick.elem_value = condition.second_signal
    local value = limit_of(entity, mode, condition)
    refs.signal_value.caption = value and { "llwz-flow-limit-valve.signal-now", tostring(value) }
      or { "llwz-flow-limit-valve.signal-label" }
  end
  refs.top.caption = { "llwz-flow-limit-valve.top-speed", tostring(top) }
end

local function build_panel(player, entity)
  destroy_panel(player)
  local frame = player.gui.relative.add{
    type = "frame",
    name = FRAME,
    direction = "vertical",
    caption = { "llwz-flow-limit-valve.title" },
    anchor = {
      gui = defines.relative_gui_type.pump_gui,
      position = defines.relative_gui_position.right,
      ghost_mode = "both",
      names = { NAME },
    },
  }
  local inner = frame.add{ type = "frame", style = "inside_shallow_frame_with_padding", direction = "vertical" }
  local mode = inner.add{
    type = "drop-down",
    name = MODE,
    items = {
      { "llwz-flow-limit-valve.mode-off" },
      { "llwz-flow-limit-valve.mode-fixed" },
      { "llwz-flow-limit-valve.mode-signal" },
    },
    tooltip = { "llwz-flow-limit-valve.mode-tooltip" },
  }
  mode.style.horizontally_stretchable = true
  mode.style.minimal_width = 160
  mode.style.bottom_margin = 8

  local fixed_row = inner.add{ type = "flow", direction = "horizontal" }
  fixed_row.style.vertical_align = "center"
  fixed_row.style.horizontal_spacing = 8
  local slider = fixed_row.add{
    type = "slider",
    name = SLIDER,
    minimum_value = 0,
    maximum_value = math.floor(top_speed(entity) + 0.5),
    value_step = 1,
    discrete_values = true,
    tooltip = { "llwz-flow-limit-valve.limit-tooltip" },
  }
  slider.style.width = 110
  local field = fixed_row.add{
    type = "textfield",
    name = FIELD,
    numeric = true,
    allow_decimal = false,
    allow_negative = false,
    lose_focus_on_confirm = true,
    tooltip = { "llwz-flow-limit-valve.limit-tooltip" },
  }
  field.style.width = 60
  field.style.horizontal_align = "center"
  fixed_row.add{ type = "label", caption = { "llwz-flow-limit-valve.per-second" } }

  local signal_row = inner.add{ type = "flow", direction = "horizontal" }
  signal_row.style.vertical_align = "center"
  signal_row.style.horizontal_spacing = 8
  local pick = signal_row.add{
    type = "choose-elem-button",
    name = PICK,
    elem_type = "signal",
    tooltip = { "llwz-flow-limit-valve.signal-tooltip" },
  }
  local signal_value = signal_row.add{ type = "label", caption = { "llwz-flow-limit-valve.signal-label" } }

  local top = inner.add{ type = "label", tooltip = { "llwz-flow-limit-valve.top-speed-tooltip" } }
  top.style.top_margin = 4

  local refs = {
    entity = entity, mode = mode, fixed_row = fixed_row, slider = slider, field = field,
    signal_row = signal_row, pick = pick, signal_value = signal_value, top = top,
  }
  storage.open[player.index] = refs
  refresh(refs, true)
end

---Write the valve's condition, then apply it and refresh the panel.
local function set_condition(refs, condition)
  local behaviour = refs.entity.get_or_create_control_behavior()
  behaviour.circuit_condition = condition
  behaviour.circuit_enable_disable = condition.first_signal ~= nil
  if refs.entity.type ~= "entity-ghost" then apply(refs.entity) end
  refresh(refs)
end

local function fixed(limit)
  return { first_signal = SIGNAL, comparator = "<", constant = math.max(0, math.floor(limit + 0.5)) }
end

local function from_signal(signal)
  return { first_signal = SIGNAL, comparator = "<", second_signal = signal }
end

script.on_event(defines.events.on_gui_opened, function(event)
  if event.gui_type ~= defines.gui_type.entity or not is_valve(event.entity) then return end
  local player = game.get_player(event.player_index)
  if player then build_panel(player, event.entity) end
end)

script.on_event(defines.events.on_gui_closed, function(event)
  if event.gui_type ~= defines.gui_type.entity then return end
  local player = game.get_player(event.player_index)
  if player then destroy_panel(player) end
  -- the plain condition editor may have changed the setting
  if event.entity and event.entity.valid and event.entity.name == NAME then apply(event.entity) end
end)

script.on_event(defines.events.on_gui_selection_state_changed, function(event)
  if event.element.name ~= MODE then return end
  local refs = open_refs(event.player_index)
  if not refs then return end
  local picked = MODES[event.element.selected_index]
  local mode = setting(refs.entity)
  refs.typing = false
  if picked ~= mode then
    if picked == "off" then
      set_condition(refs, { comparator = "<", constant = 0 })
    elseif picked == "fixed" then
      set_condition(refs, fixed(refs.last_limit or math.floor(top_speed(refs.entity) / 2)))
    else
      set_condition(refs, from_signal(refs.last_signal or DEFAULT_SIGNAL))
    end
  end
  refresh(refs, true)
end)

script.on_event(defines.events.on_gui_value_changed, function(event)
  if event.element.name ~= SLIDER then return end
  local refs = open_refs(event.player_index)
  if not refs or setting(refs.entity) ~= "fixed" then return end
  refs.typing = false
  set_condition(refs, fixed(event.element.slider_value))
  refresh(refs, true)
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
  if event.element.name ~= FIELD then return end
  local refs = open_refs(event.player_index)
  if not refs or setting(refs.entity) ~= "fixed" then return end
  local value = tonumber(event.element.text)
  refs.typing = value == nil
  if value then set_condition(refs, fixed(value)) end
end)

script.on_event(defines.events.on_gui_confirmed, function(event)
  if event.element.name ~= FIELD then return end
  local refs = open_refs(event.player_index)
  if refs then refresh(refs, true) end
end)

script.on_event(defines.events.on_gui_elem_changed, function(event)
  if event.element.name ~= PICK then return end
  local refs = open_refs(event.player_index)
  if not refs then return end
  local signal = event.element.elem_value
  if not signal or SPECIAL[signal.name] or signal.name == NAME then
    return refresh(refs) -- cleared or not usable as a value: show the current signal again
  end
  if setting(refs.entity) == "signal" then set_condition(refs, from_signal(signal)) end
end)

---------------------------------------------------------------------------------------------------
-- Building, copying, removing, refilling

local function on_built(event)
  apply(event.entity or event.destination)
end

for _, id in ipairs({
  defines.events.on_built_entity,
  defines.events.on_robot_built_entity,
  defines.events.on_space_platform_built_entity,
  defines.events.script_raised_built,
  defines.events.script_raised_revive,
  defines.events.on_entity_cloned,
}) do
  script.on_event(id, on_built, { { filter = "name", name = NAME } })
end

script.on_event(defines.events.on_entity_settings_pasted, function(event)
  local destination = event.destination
  if destination and destination.valid and destination.name == NAME then apply(destination) end
end)

script.on_event(defines.events.on_object_destroyed, function(event)
  if event.type == defines.target_type.entity and event.useful_id then forget(event.useful_id) end
end)

-- Valves set by a signal follow it every 10 ticks.
script.on_nth_tick(10, function()
  for unit, entry in pairs(storage.signal_valves) do
    if entry.valve.valid then apply(entry.valve) else forget(unit) end
  end
end)

-- Every valve is re-checked now and then: settings changed by other means, refill.
script.on_nth_tick(60, function()
  local valves = storage.valves
  local key = storage.next_check
  if key ~= nil and valves[key] == nil then key = nil end
  for _ = 1, CHECK_PER_RUN do
    local entry
    key, entry = next(valves, key)
    if key == nil then break end
    if entry.valve.valid then
      apply(entry.valve) -- only overwrites this key, which next() allows
    else
      forget(key)
      key = nil -- the table changed under next(): start over next time
      break
    end
  end
  storage.next_check = key
end)

-- Follow changes made elsewhere while a panel is open (the plain condition editor, copy-paste,
-- another player). Does nothing while no valve window is open.
script.on_nth_tick(15, function()
  if not next(storage.open) then return end
  for player_index in pairs(storage.open) do
    local refs = open_refs(player_index)
    if refs then
      refresh(refs)
    else
      local player = game.get_player(player_index)
      if player then destroy_panel(player) else storage.open[player_index] = nil end
    end
  end
end)

script.on_event(defines.events.on_player_left_game, function(event)
  local player = game.get_player(event.player_index)
  if player then destroy_panel(player) end
end)

script.on_event(defines.events.on_player_removed, function(event)
  storage.open[event.player_index] = nil
end)

script.on_init(function()
  storage.valves = {}
  storage.signal_valves = {}
  storage.open = {}
end)

script.on_configuration_changed(function()
  storage.valves = storage.valves or {}
  storage.signal_valves = storage.signal_valves or {}
  storage.open = storage.open or {}
  for _, player in pairs(game.players) do destroy_panel(player) end
  storage.open = {}
  storage.next_check = nil
  apply_all()
end)

-- remote.call("llwz-flow-limit-valve", "count") -> number of valves the script looks after
remote.add_interface(NAME, {
  count = function() return table_size(storage.valves) end,
})
