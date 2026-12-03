-- Startup settings from Depths of Nauvis (Talandar99, GPLv3), same names and defaults.
-- Its "deep sea mechanic" setting is gone: deepsea_mechanic only reads it when a mod named depths_of_nauvis is
-- loaded, so settings-updates.lua forces deepsea_mechanic's own "deepsea-on-nauvis" instead.
data:extend({
	{
		type = "bool-setting",
		name = "generate-oil-only-on-water",
		setting_type = "startup",
		default_value = false,
		order = "a",
	},
	{
		type = "bool-setting",
		name = "generate-uranium-only-on-water",
		setting_type = "startup",
		default_value = true,
		order = "b",
	},
})

-- Water Spitters Fix (NotDesync): water bug spawner resistances.
require("water-spitters-fix.startup-settings").register()
