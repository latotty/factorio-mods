-- Ported from Water Spitters Fix 0.0.6 by NotDesync (MIT per its LICENSE file; the portal lists LGPLv3), https://mods.factorio.com/mod/water-spitters-fix
-- Changes for Factorio 2.1 and our pack: see README.md in this mod.

---@class StartupSetting<T>
---@field name string
---@field prototype table
---@field get fun(): T

local startup_settings = {}

local prototypes = {}

---@param value string
---@return Resistance[]
local function parse_resistances(value)
	local resistances = {}

	for damage_type, decrease, percent in value:gmatch("([%w_-]+)%s*=%s*([%d%.]+)%s*,%s*([%d%.]+)") do
		resistances[#resistances + 1] = {
			type = damage_type,
			decrease = tonumber(decrease),
			percent = tonumber(percent),
		}
	end

	return resistances
end

---@generic T
---@param name string
---@param setting_type string
---@param options table
---@param parser? fun(value: any): T
---@return StartupSetting<T>
local function define(name, setting_type, options, parser)
	local prototype = {
		type = setting_type .. "-setting",
		name = name,
		setting_type = "startup",
	}

	for key, value in pairs(options) do
		prototype[key] = value
	end

	local setting = {
		name = name,
		prototype = prototype,

		get = function()
			local value = settings.startup[name].value
			return parser and parser(value) or value
		end,
	}

	prototypes[#prototypes + 1] = prototype

	return setting
end

startup_settings.water_bug_spawner_resistances = define(
	"water-bug-spawner-resistances",
	"string",
	{
		default_value = "physical=3,40 explosion=5,10 fire=0,80",
		allow_blank = true,
	},
	parse_resistances
)

function startup_settings.register()
	data:extend(prototypes)
end

return startup_settings
