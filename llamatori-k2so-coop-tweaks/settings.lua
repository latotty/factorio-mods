-- llamatori-k2so-coop-tweaks: map settings. What and why: README.md.

-- T39: how full UTL's fuel stops fill a train (control.lua)
if mods["UTLogistics"] then
	data:extend({
		{
			type = "int-setting",
			name = "llamatori-utl-refuel-to",
			setting_type = "runtime-global",
			default_value = 100,
			minimum_value = 1,
			maximum_value = 100,
			order = "a[utl-refuel-to]",
		},
	})
end
