-- Landfill and rail supports stay off Nauvis' deep water (what Depths of Nauvis' "deep sea mechanic" did).
local setting = data.raw["bool-setting"]["deepsea-on-nauvis"]
setting.forced_value = true
setting.default_value = true
setting.hidden = true
