-- Runs control.lua against stubbed Factorio APIs and simulates the GUI events.
-- Usage (from the mod folder): lua5.2 test/run.lua
package.path = "./?.lua;" .. package.path

local failures, checks = 0, 0
local function check(label, got, want)
  checks = checks + 1
  if got ~= want then
    failures = failures + 1
    print(string.format("FAIL %s: got %s, want %s", label, tostring(got), tostring(want)))
  end
end

---------------------------------------------------------------- stubs
local E = {
  on_gui_opened = 1, on_gui_closed = 2, on_gui_selection_state_changed = 3, on_gui_value_changed = 4,
  on_gui_text_changed = 5, on_gui_confirmed = 6, on_player_left_game = 7, on_player_removed = 8,
}
defines = {
  events = E,
  gui_type = { entity = 1, none = 0 },
  relative_gui_type = { pump_gui = "pump_gui" },
  relative_gui_position = { right = "right" },
}
local handlers, nth, init, config_changed = {}, nil, nil, nil
script = {
  on_event = function(id, f) handlers[id] = f end,
  on_nth_tick = function(_, f) nth = f end,
  on_init = function(f) init = f end,
  on_configuration_changed = function(f) config_changed = f end,
}
prototypes = { mod_data = { ["mod-configurable-valves"] = { data = { valves = { ["configurable-valve"] = { name = "configurable-valve" } } } } } }
settings = { startup = {
  ["configurable-valve-default-threshold-overflow"] = { value = 75 },
  ["configurable-valve-default-threshold-top_up"] = { value = 25 },
} }
storage = {}

-- GUI elements: children are reachable by name, like LuaGuiElement.
local Element = {}
local function new_element(params, parent)
  local e = { _children = {}, _parent = parent, valid = true, style = {}, enabled = true, text = "", selected_index = 0, slider_value = 0 }
  for k, v in pairs(params) do e[k] = v end
  if params.value then e.slider_value = params.value end
  return setmetatable(e, Element)
end
Element.__index = function(t, k)
  -- Factorio methods are called with a dot (element.add{...}), so hand back a bound function
  if Element[k] then return function(...) return Element[k](t, ...) end end
  for _, c in ipairs(rawget(t, "_children")) do if c.name == k then return c end end
end
function Element.add(self, params)
  assert(params.type, "type missing")
  if params.name then assert(self[params.name] == nil, "duplicate name " .. params.name) end
  if params.anchor then assert(params.anchor.gui and params.anchor.position, "bad anchor") end
  local c = new_element(params, self)
  table.insert(self._children, c)
  return c
end
local function invalidate(e) e.valid = false; for _, c in ipairs(e._children) do invalidate(c) end end
function Element.destroy(self)
  invalidate(self)
  for i, c in ipairs(self._parent._children) do if c == self then table.remove(self._parent._children, i) break end end
end

-- Control behaviour copies conditions in and out, like the real API.
local function copy(t)
  if type(t) ~= "table" then return t end
  local r = {}
  for k, v in pairs(t) do r[k] = copy(v) end
  return r
end
local function new_entity(name, type_, condition, ghost_name)
  local stored = { circuit_condition = condition, circuit_enable_disable = true }
  local behaviour = setmetatable({}, {
    __index = function(_, k) return copy(stored[k]) end,
    __newindex = function(_, k, v) stored[k] = copy(v) end,
  })
  return {
    valid = true, name = name, type = type_, ghost_name = ghost_name, _stored = stored,
    get_or_create_control_behavior = function() return behaviour end,
  }
end

local players = {}
local function new_player(index)
  local p = { index = index, gui = { relative = new_element({ type = "root" }) } }
  players[index] = p
  return p
end
game = { players = players, get_player = function(i) return players[i] end }

dofile("control.lua")

---------------------------------------------------------------- helpers
local P = new_player(1)
local Q = new_player(2)
local function frame(p) return p.gui.relative.llwz_configurable_valves_gui end
local function find(p, name)
  local function walk(e)
    if e.name == name then return e end
    for _, c in ipairs(e._children) do local r = walk(c) if r then return r end end
  end
  return frame(p) and walk(frame(p))
end
local function open(p, entity) handlers[E.on_gui_opened]{ player_index = p.index, gui_type = 1, entity = entity } end
local function close(p) handlers[E.on_gui_closed]{ player_index = p.index, gui_type = 1 } end
local function pick(p, index)
  local e = find(p, "llwz_configurable_valves_gui_mode"); e.selected_index = index
  handlers[E.on_gui_selection_state_changed]{ player_index = p.index, element = e }
end
local function slide(p, value)
  local e = find(p, "llwz_configurable_valves_gui_slider"); e.slider_value = value
  handlers[E.on_gui_value_changed]{ player_index = p.index, element = e }
end
local function type_text(p, text)
  local e = find(p, "llwz_configurable_valves_gui_field"); e.text = text
  handlers[E.on_gui_text_changed]{ player_index = p.index, element = e }
end
local function confirm(p)
  handlers[E.on_gui_confirmed]{ player_index = p.index, element = find(p, "llwz_configurable_valves_gui_field") }
end
local function cond(entity) return entity._stored.circuit_condition end
local I = { type = "virtual", name = "signal-I" }
local O = { type = "virtual", name = "signal-O" }

---------------------------------------------------------------- tests
init()
check("init storage", type(storage.open), "table")
check("idle tick", (pcall(nth)), true)

-- not a valve: no panel
open(P, new_entity("pump", "pump", { comparator = ">", first_signal = I, constant = 5 }))
check("plain pump: no panel", frame(P), nil)

-- open an overflow valve
local v = new_entity("configurable-valve", "pump", { comparator = ">", first_signal = I, constant = 80 })
open(P, v)
check("panel built", frame(P) ~= nil, true)
check("anchor gui", frame(P).anchor.gui, "pump_gui")
check("mode overflow", find(P, "llwz_configurable_valves_gui_mode").selected_index, 1)
check("slider 80", find(P, "llwz_configurable_valves_gui_slider").slider_value, 80)
check("field 80", find(P, "llwz_configurable_valves_gui_field").text, "80")
check("slider enabled", find(P, "llwz_configurable_valves_gui_slider").enabled, true)

-- slider
slide(P, 65)
check("slider writes constant", cond(v).constant, 65)
check("slider keeps comparator", cond(v).comparator, ">")
check("slider updates field", find(P, "llwz_configurable_valves_gui_field").text, "65")

-- typing
type_text(P, "4"); type_text(P, "42")
check("typed constant", cond(v).constant, 42)
check("typed slider", find(P, "llwz_configurable_valves_gui_slider").slider_value, 42)
type_text(P, "")
check("empty field keeps constant", cond(v).constant, 42)
nth()
check("tick does not overwrite half-typed field", find(P, "llwz_configurable_valves_gui_field").text, "")
confirm(P)
check("confirm restores field", find(P, "llwz_configurable_valves_gui_field").text, "42")
type_text(P, "150")
check("clamped to 100", cond(v).constant, 100)
confirm(P)
check("confirm shows clamped", find(P, "llwz_configurable_valves_gui_field").text, "100")
slide(P, 42)

-- modes
pick(P, 2)
check("top up comparator", cond(v).comparator, "<")
check("top up signal", cond(v).first_signal.name, "signal-O")
check("top up keeps threshold", cond(v).constant, 42)
pick(P, 3)
check("one way first", cond(v).first_signal.name, "signal-I")
check("one way second", cond(v).second_signal.name, "signal-O")
check("one way no constant", cond(v).constant, nil)
check("one way slider disabled", find(P, "llwz_configurable_valves_gui_slider").enabled, false)
check("one way field empty", find(P, "llwz_configurable_valves_gui_field").text, "")
slide(P, 10)
check("slider ignored in one way", cond(v).second_signal.name, "signal-O")
pick(P, 1)
check("overflow from one way uses default", cond(v).constant, 75)
check("field refilled after one way", find(P, "llwz_configurable_valves_gui_field").text, "75")
check("slider re-enabled after one way", find(P, "llwz_configurable_valves_gui_slider").enabled, true)
check("overflow has no second signal", cond(v).second_signal, nil)
pick(P, 4)
check("picking Custom changes nothing", cond(v).constant, 75)
check("picking Custom snaps back", find(P, "llwz_configurable_valves_gui_mode").selected_index, 1)
pick(P, 3); pick(P, 2)
check("top up from one way uses its default", cond(v).constant, 25)

-- change made elsewhere (condition editor, hotkeys, another player)
v._stored.circuit_condition = { comparator = "≥", first_signal = I, constant = 50 }
nth()
check("hand-written shows Custom", find(P, "llwz_configurable_valves_gui_mode").selected_index, 4)
check("custom slider disabled", find(P, "llwz_configurable_valves_gui_slider").enabled, false)
check("custom shows its number", find(P, "llwz_configurable_valves_gui_field").text, "50")
v._stored.circuit_condition = { comparator = ">", first_signal = I, constant = 30 }
nth()
check("hotkey change followed", find(P, "llwz_configurable_valves_gui_field").text, "30")
check("hotkey change mode", find(P, "llwz_configurable_valves_gui_mode").selected_index, 1)

-- second player on the same valve
open(Q, v)
slide(Q, 55)
nth()
check("other player's change shows", find(P, "llwz_configurable_valves_gui_slider").slider_value, 55)

-- close
close(P)
check("closed: frame gone", frame(P), nil)
check("closed: storage cleared", storage.open[1], nil)
check("Q still open", storage.open[2] ~= nil, true)

-- ghost valve, and reopening twice does not duplicate the frame
local g = new_entity("entity-ghost", "entity-ghost", { comparator = "<", first_signal = O, constant = 20 }, "configurable-valve")
open(P, g); open(P, g)
check("ghost opens panel", find(P, "llwz_configurable_valves_gui_mode").selected_index, 2)
check("one frame only", #P.gui.relative._children, 1)

-- valve removed while open
g.valid = false
nth()
check("invalid valve: panel removed", frame(P), nil)

-- player leaves, config change
handlers[E.on_player_left_game]{ player_index = 2 }
check("left player cleared", storage.open[2], nil)
open(P, v)
config_changed()
check("config change clears frames", frame(P), nil)
check("config change clears storage", next(storage.open), nil)

print(string.format("%d checks, %d failures", checks, failures))
os.exit(failures == 0 and 0 or 1)
