-- Ported from Water Spitters Fix 0.0.6 by NotDesync (MIT per its LICENSE file; the portal lists LGPLv3), https://mods.factorio.com/mod/water-spitters-fix
-- Changes for Factorio 2.1 and our pack: see README.md in this mod.

local water_util = require("water-spitters-fix.shared")

local definitions = {
	small = {
		tint = { r = 0.12, g = 0.00, b = 0.45, a = 0.25 },
		scale = 0.4,
		speed = 0.6,
	},
	medium = {
		tint = { r = 0.16, g = 0.00, b = 0.50, a = 0.25 },
		scale = 0.7,
		speed = 0.48,
	},
	big = {
		tint = { r = 0.20, g = 0.00, b = 0.55, a = 0.25 },
		scale = 1.0,
		speed = 0.37,
	},
	behemoth = {
		tint = { r = 0.24, g = 0.00, b = 0.60, a = 0.25 },
		scale = 1.25,
		speed = 0.3,
	},
}

local spawner = data.raw["unit-spawner"]["water-biter-spawner"]

-- base mod defines the ranged water spitters as water-biter
-- patch mods can't perform migrations, so we just have to accept old water spitters becoming water biters
for size, definition in pairs(definitions) do
	local name = size .. "-water-biter"
	local original = data.raw.unit[name]
	local vanilla_biter = data.raw.unit[size .. "-biter"]
	local vanilla_spitter = data.raw.unit[size .. "-spitter"]

	if not original or not vanilla_biter or not vanilla_spitter then
		goto continue
	end

	-- Preserve the original ranged unit as a water spitter.
	local water_spitter = table.deepcopy(original)
	water_spitter.name = size .. "-water-spitter"

	-- fix attack group pollution to that of vanilla spitters
	water_spitter.absorptions_to_join_attack = table.deepcopy(vanilla_spitter.absorptions_to_join_attack)

	water_spitter.attack_parameters.range = vanilla_spitter.attack_parameters.range
	water_spitter.attack_parameters.min_range = vanilla_spitter.attack_parameters.min_range

	water_spitter.attack_parameters.ammo_type.action.action_delivery.stream = "acid-stream-water-spitter-" .. size

	data:extend({ water_spitter })



	-- Replace the original ranged unit with a melee water biter.
	local water_biter = table.deepcopy(vanilla_biter)
	water_biter.name = name

	-- Inherit the resistances already defined for water spitters
	water_biter.resistances = table.deepcopy(water_spitter.resistances)

	water_biter.collision_mask = {
		layers = {
			["is_object"] = true,
			["train"] = true,
		},
		not_colliding_with_itself = true,
	}

	water_biter.run_animation = water_util.create_run_animation(
		original,
		definition.scale,
		definition.speed,
		definition.tint
	)

	water_biter.attack_parameters.animation = water_util.create_attack_animation(
		original,
		definition.scale,
		definition.tint
	)

	water_biter.icon = "__water_spitters__/graphics/icons/spitter-" .. size .. ".png"

	data.raw.unit[name] = water_biter

	-- Replace the original spawner entry and add the melee variant.
	if spawner then
		for _, result in ipairs(spawner.result_units) do
			if result[1] == name then
				---@diagnostic disable-next-line: assign-type-mismatch
				result[1] = water_spitter.name

				table.insert(spawner.result_units, {
					water_biter.name,
					table.deepcopy(result[2]),
				})

				break
			end
		end
	end

	::continue::
end

-- Combat Mechanics Overhaul turns every spitter's acid stream into a projectile that walls stop, in its
-- data-final-fixes. Our water spitters are made above, in our own data-final-fixes, which runs after CMO's, so their
-- acid stayed a stream and flew over walls. Do the same conversion for them, with CMO's values (our pack, 2026-11-27).
if mods["combat-mechanics-overhaul"] and settings.startup["spitter-spit-blockable"]
	and settings.startup["spitter-spit-blockable"].value then
	for size in pairs(definitions) do
		local unit = data.raw.unit[size .. "-water-spitter"]
		if unit then
			local attack = unit.attack_parameters
			local delivery = attack.ammo_type.action.action_delivery
			assert(delivery.type == "stream",
				"llamatori-deep-waters: " .. unit.name .. " no longer fires a stream, recheck the wall-blocking conversion")
			local stream = data.raw.stream[delivery.stream]
			local projectile = {
				type = "projectile",
				name = delivery.stream .. "-blockable",
				flags = { "not-on-map" },
				hidden = true,
				acceleration = 0.005,
				action = table.deepcopy(stream.initial_action),
				animation = stream.particle,
				shadow = stream.shadow,
				collision_box = { { -0.05, -0.25 }, { 0.05, 0.25 } },
				hit_collision_mask = {
					layers = { projectile = true, flying = true, player = true, train = true },
					not_colliding_with_itself = true,
				},
				force_condition = "not-friend",
				direction_only = false,
				rotatable = true,
			}
			for _, action in pairs(projectile.action or {}) do
				if action.force == "enemy" then action.force = "not-same" end
			end
			data:extend({ projectile })
			attack.type = "projectile"
			attack.ammo_type.target_type = "position"
			attack.ammo_type.action.action_delivery = {
				type = "projectile",
				projectile = projectile.name,
				starting_speed = delivery.starting_speed or 0.5,
				max_range = delivery.max_range or ((attack.range or 16) * 1.5),
			}
			attack.min_attack_distance = nil
			if attack.cooldown then attack.cooldown = attack.cooldown * 0.75 end
			if attack.warmup then attack.warmup = attack.warmup * 0.75 end
		end
	end
end
