-- Ported from Water Spitters Fix 0.0.6 by NotDesync (MIT per its LICENSE file; the portal lists LGPLv3), https://mods.factorio.com/mod/water-spitters-fix
-- Changes for Factorio 2.1 and our pack: see README.md in this mod.

local sizes = {
	"small",
	"medium",
	"big",
	"behemoth",
}

for _, size in pairs(sizes) do
	local stream = table.deepcopy(
		data.raw.stream["acid-stream-spitter-" .. size]
	)

	stream.name = "acid-stream-water-spitter-" .. size

	-- Preserve the damage/sticker action.
	local area_action = stream.initial_action[2]

	-- Rebuild the impact action from scratch.
	stream.initial_action = {
		{
			type = "direct",
			ignore_collision_condition = true,
			action_delivery = {
				type = "instant",
				target_effects = {
					{
						type = "create-fire",
						entity_name = "acid-splash-fire-spitter-" .. size,
						show_in_tooltip = true,
					},
				},
			},
		},

		area_action,
	}

	data:extend({ stream })
end
