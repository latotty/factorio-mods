-- A panel beside the Configurable Valves window: mode drop-down, threshold slider and number field.
-- The setting itself stays in the valve's circuit condition, so blueprints, copy-paste, undo,
-- the valve's hotkeys and the plain condition editor all keep working alongside this panel.

local valve = require("scripts.valve")

local FRAME = "llwz_configurable_valves_gui"
local MODE = "llwz_configurable_valves_gui_mode"
local SLIDER = "llwz_configurable_valves_gui_slider"
local FIELD = "llwz_configurable_valves_gui_field"
local CUSTOM = #valve.modes + 1 -- drop-down index shown for hand-written conditions

local mode_index = {}
for i, mode in ipairs(valve.modes) do mode_index[mode] = i end

-- Valve entity names come from the valve mod's own registry, so valves other mods register work too.
-- Prototypes are the same on every client, so caching them in a local is multiplayer-safe.
local valve_names
local function is_valve(entity)
  if not (entity and entity.valid) then return false end
  if not valve_names then
    valve_names = {}
    for name in pairs(prototypes.mod_data["mod-configurable-valves"].data.valves) do valve_names[name] = true end
  end
  local name = entity.type == "entity-ghost" and entity.ghost_name or entity.name
  return valve_names[name] == true
end

local function default_threshold(mode)
  local setting = settings.startup["configurable-valve-default-threshold-" .. mode]
  return setting and tonumber(setting.value) or 80
end

---@return table? refs {entity, mode, slider, field}
local function open_refs(player_index)
  local refs = storage.open[player_index]
  if refs and refs.entity.valid and refs.mode.valid then return refs end
end

local function destroy(player)
  local frame = player.gui.relative[FRAME]
  if frame then frame.destroy() end
  storage.open[player.index] = nil
end

---Show the valve's current setting. While the player has typed something that is not a number yet
---(refs.typing, e.g. an emptied field), the field is left alone unless force_text is set.
local function refresh(refs, force_text)
  local condition = refs.entity.get_or_create_control_behavior().circuit_condition or {}
  local mode = valve.mode(condition)
  refs.mode.selected_index = mode and mode_index[mode] or CUSTOM
  local editable = valve.has_threshold(mode)
  refs.slider.enabled = editable
  refs.field.enabled = editable
  local threshold = (editable or (mode == nil and not condition.second_signal)) and condition.constant or nil
  if threshold and refs.slider.slider_value ~= valve.clamp(threshold) then
    refs.slider.slider_value = valve.clamp(threshold)
  end
  if force_text or not refs.typing then
    refs.typing = false
    local text = threshold and tostring(threshold) or ""
    if refs.field.text ~= text then refs.field.text = text end
  end
end

local function build(player, entity)
  destroy(player)
  local frame = player.gui.relative.add{
    type = "frame",
    name = FRAME,
    direction = "vertical",
    caption = { "llwz-configurable-valves-gui.title" },
    anchor = {
      gui = defines.relative_gui_type.pump_gui,
      position = defines.relative_gui_position.right,
      ghost_mode = "both",
    },
  }
  local inner = frame.add{ type = "frame", style = "inside_shallow_frame_with_padding", direction = "vertical" }
  inner.add{ type = "label", style = "caption_label", caption = { "llwz-configurable-valves-gui.mode" } }
  local mode = inner.add{
    type = "drop-down",
    name = MODE,
    items = {
      { "configurable-valves.overflow" },
      { "configurable-valves.top_up" },
      { "configurable-valves.one_way" },
      { "llwz-configurable-valves-gui.custom" },
    },
    tooltip = { "llwz-configurable-valves-gui.mode-tooltip" },
  }
  -- the drop-down spans the slider row below it, which sets the panel's width
  mode.style.horizontally_stretchable = true
  mode.style.minimal_width = 120
  mode.style.bottom_margin = 8
  inner.add{ type = "label", style = "caption_label", caption = { "llwz-configurable-valves-gui.threshold" } }
  local row = inner.add{ type = "flow", direction = "horizontal" }
  row.style.vertical_align = "center"
  row.style.horizontal_spacing = 8
  local slider = row.add{
    type = "slider",
    name = SLIDER,
    minimum_value = 0,
    maximum_value = 100,
    value_step = 1,
    discrete_values = true,
    tooltip = { "llwz-configurable-valves-gui.threshold-tooltip" },
  }
  slider.style.width = 96 -- the default slider is about 160 wide and made the panel too wide
  local field = row.add{
    type = "textfield",
    name = FIELD,
    numeric = true,
    allow_decimal = false,
    allow_negative = false,
    lose_focus_on_confirm = true,
    tooltip = { "llwz-configurable-valves-gui.threshold-tooltip" },
  }
  field.style.width = 50
  field.style.horizontal_align = "center"
  row.add{ type = "label", caption = "%" }

  local refs = { entity = entity, mode = mode, slider = slider, field = field }
  storage.open[player.index] = refs
  refresh(refs, true)
end

---Change the valve's condition and show the result.
local function apply(refs, change)
  local behaviour = refs.entity.get_or_create_control_behavior()
  local condition = behaviour.circuit_condition or {}
  local new = change(condition, valve.mode(condition))
  if new then
    behaviour.circuit_enable_disable = true
    behaviour.circuit_condition = new
  end
  refresh(refs)
end

local function set_threshold(refs, value)
  apply(refs, function(condition, mode)
    if not valve.has_threshold(mode) then return end
    condition.constant = valve.clamp(value)
    return condition
  end)
end

script.on_event(defines.events.on_gui_opened, function(event)
  if event.gui_type ~= defines.gui_type.entity or not is_valve(event.entity) then return end
  local player = game.get_player(event.player_index)
  if player then build(player, event.entity) end
end)

script.on_event(defines.events.on_gui_closed, function(event)
  if event.gui_type ~= defines.gui_type.entity then return end
  local player = game.get_player(event.player_index)
  if player then destroy(player) end
end)

script.on_event(defines.events.on_gui_selection_state_changed, function(event)
  if event.element.name ~= MODE then return end
  local refs = open_refs(event.player_index)
  if not refs then return end
  local picked = valve.modes[event.element.selected_index]
  refs.typing = false
  apply(refs, function(condition, mode)
    if not picked or picked == mode then return end -- "Custom" or no change: just show what is set
    local current = valve.has_threshold(mode) and condition.constant or nil
    return valve.condition(picked, current, valve.has_threshold(picked) and default_threshold(picked) or nil)
  end)
end)

script.on_event(defines.events.on_gui_value_changed, function(event)
  if event.element.name ~= SLIDER then return end
  local refs = open_refs(event.player_index)
  if not refs then return end
  refs.typing = false
  set_threshold(refs, event.element.slider_value)
end)

script.on_event(defines.events.on_gui_text_changed, function(event)
  if event.element.name ~= FIELD then return end
  local refs = open_refs(event.player_index)
  if not refs then return end
  local value = tonumber(event.element.text)
  refs.typing = value == nil
  if value then set_threshold(refs, value) end
end)

script.on_event(defines.events.on_gui_confirmed, function(event)
  if event.element.name ~= FIELD then return end
  local refs = open_refs(event.player_index)
  if refs then refresh(refs, true) end
end)

-- Follow changes made elsewhere while the panel is open: the plain condition editor, the valve's
-- hotkeys, copy-paste, or another player. Does nothing while no valve window is open.
script.on_nth_tick(15, function()
  if not next(storage.open) then return end
  for player_index in pairs(storage.open) do
    local refs = open_refs(player_index)
    if refs then
      refresh(refs)
    else
      local player = game.get_player(player_index)
      if player then destroy(player) else storage.open[player_index] = nil end
    end
  end
end)

script.on_event(defines.events.on_player_left_game, function(event)
  local player = game.get_player(event.player_index)
  if player then destroy(player) end
end)

script.on_event(defines.events.on_player_removed, function(event)
  storage.open[event.player_index] = nil
end)

script.on_init(function()
  storage.open = {}
end)

script.on_configuration_changed(function()
  storage.open = {}
  for _, player in pairs(game.players) do destroy(player) end
end)
