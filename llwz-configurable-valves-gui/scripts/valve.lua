-- A Configurable Valves valve is a pump whose circuit condition is its setting:
--   overflow  I > threshold   (input side fill %)
--   top up    O < threshold   (output side fill %)
--   one way   I > O
-- These rules match configurable-valves' scripts/configuration.lua (deduce_type).

local valve = {}

valve.modes = { "overflow", "top_up", "one_way" }

local INPUT = { type = "virtual", name = "signal-I" }
local OUTPUT = { type = "virtual", name = "signal-O" }

local function signal_name(signal)
  return signal and signal.name
end

---@param condition CircuitCondition
---@return "overflow"|"top_up"|"one_way"|nil nil = a condition someone wrote by hand
function valve.mode(condition)
  local first = signal_name(condition.first_signal)
  local second = signal_name(condition.second_signal)
  local comparator = condition.comparator
  if first == "signal-I" and not second and comparator == ">" then return "overflow" end
  if first == "signal-O" and not second and comparator == "<" then return "top_up" end
  if first == "signal-I" and second == "signal-O" and comparator == ">" then return "one_way" end
  return nil
end

---@param mode string?
---@return boolean
function valve.has_threshold(mode)
  return mode == "overflow" or mode == "top_up"
end

---Whole percent between 0 and 100.
---@param value number
---@return integer
function valve.clamp(value)
  return math.max(0, math.min(100, math.floor(value + 0.5)))
end

---The condition for a mode. Keeps the current threshold when it is a usable percentage.
---@param mode "overflow"|"top_up"|"one_way"
---@param current number? the current constant
---@param default number the valve mod's default threshold for this mode
---@return CircuitCondition
function valve.condition(mode, current, default)
  if mode == "one_way" then
    return { comparator = ">", first_signal = INPUT, second_signal = OUTPUT }
  end
  local threshold = default
  if current and current >= 0 and current <= 100 then threshold = current end
  if mode == "overflow" then
    return { comparator = ">", first_signal = INPUT, constant = threshold }
  end
  return { comparator = "<", first_signal = OUTPUT, constant = threshold }
end

return valve
