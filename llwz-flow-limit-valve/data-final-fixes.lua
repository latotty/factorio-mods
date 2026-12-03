-- Unlock the valve with the pump: after the pump in every technology that unlocks it (run late so
-- tech changes from other mods are already in), or from the start if the pump is.

local NAME = "llwz-flow-limit-valve"
local found = false
for _, tech in pairs(data.raw.technology) do
  local effects = tech.effects
  if effects then
    for i, effect in ipairs(effects) do
      if effect.type == "unlock-recipe" and effect.recipe == "pump" then
        table.insert(effects, i + 1, { type = "unlock-recipe", recipe = NAME })
        found = true
        break
      end
    end
  end
end
local pump_recipe = data.raw.recipe.pump
if not found or (pump_recipe and pump_recipe.enabled ~= false) then
  data.raw.recipe[NAME].enabled = true
end
