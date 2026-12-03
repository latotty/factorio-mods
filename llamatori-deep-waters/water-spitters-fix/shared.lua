-- Ported from Water Spitters Fix 0.0.6 by NotDesync (MIT per its LICENSE file; the portal lists LGPLv3), https://mods.factorio.com/mod/water-spitters-fix
-- Changes for Factorio 2.1 and our pack: see README.md in this mod.

local M = {}

---@param animation table
---@param scale number
---@param speed? number
---@param tint Color
---@return table
local function create_animation(animation, scale, speed, tint)
	local result = table.deepcopy(animation)

	for _, layer in ipairs(result.layers) do
		layer.scale = scale

		if speed then
			layer.animation_speed = speed
		end

		if layer.tint then
			layer.tint = table.deepcopy(tint)
		end
	end

	return result
end

---@param source UnitPrototype
---@param scale number
---@param speed number
---@param tint Color
---@return table
function M.create_run_animation(source, scale, speed, tint)
	return create_animation(source.run_animation, scale, speed, tint)
end

---@param source UnitPrototype
---@param scale number
---@param tint Color
---@return table
function M.create_attack_animation(source, scale, tint)
	return create_animation(source.attack_parameters.animation, scale * 0.9, 0.4, tint)
end

return M
