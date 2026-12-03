-- T28. Ribbonia's rules cover the modded versions of what it bans
-- Ribbonia's AI bans things on Ribbonia with its "AI madness" surface property (mad-ai, 1 on Ribbonia, 0 elsewhere):
-- no recycling, no "crude, uncivilised robotry", and processing units, low density structures and molten iron and
-- copper must come from fusion plasma or molten plastic. Its banlist only knows vanilla names, so in this pack:
--   * logistic chests: it bans every logistic chest, then lets vanilla storage and passive provider chests back by
--     name. K2's storage and passive provider strongboxes and warehouses stayed banned. Now the rule goes by chest
--     mode: storage and passive provider chests are allowed, every other mode is banned.
--   * recycling: it bans machines with "recycler" in the name, so the AoP salvager (a recycler) slipped through.
--     Now every machine that can recycle is banned, and so are K2's crusher salvage recipes (inserter -> parts).
--   * advanced circuits: it bans the advanced circuit recipe to force molten plastic, but in K2SO the plastic goes
--     into circuits through electronic components and no recipe makes circuits from molten plastic, so circuits
--     could only be imported. Now (the user's pick) the circuit recipe is allowed and the plastic-bar electronic
--     component recipes are banned instead; Ribbonia's own simple molten plastic tech unlocks the molten one.
--   * forced plasma/plastic recipes: it bans the vanilla recipes by name. Ore melting has other names here
--     (iron-ore-melting, copper-ore-melting, plus K2's enriched ore melting), and K2, K2's matter, Paracelsin and
--     Vesta add other processing unit and low density structure recipes. Those are banned on Ribbonia too.
--     Left alone: the plasma and molten plastic recipes, Ribbonia's own, lava melting (Ribbonia leaves vanilla's
--     alone), barrel emptying, asteroid squeezing, and recipes other planets' conditions already keep off Ribbonia.
-- Only does anything with Ribbonia installed.

if not mods["ribbonia"] then return end

local g = require("lib.guard")
local fix = "T28 Ribbonia rules"

if not data.raw["surface-property"]["mad-ai"] then g.fail(fix, "surface property mad-ai (Ribbonia)", "present", "missing") end

local function banned(p)
	for _, c in pairs(p.surface_conditions or {}) do
		if c.property == "mad-ai" then return true end
	end
	return false
end
local function ban(p)
	p.surface_conditions = table.deepcopy(p.surface_conditions or {})
	table.insert(p.surface_conditions, {property = "mad-ai", max = 0})
end
local function unban(p)
	local kept = {}
	for _, c in pairs(p.surface_conditions or {}) do
		if c.property ~= "mad-ai" then kept[#kept + 1] = table.deepcopy(c) end
	end
	p.surface_conditions = #kept > 0 and kept or nil
end
local function sorted(t) table.sort(t) return table.concat(t, ", ") end

-- logistic chests by mode
local allowed_modes = {storage = true, ["passive-provider"] = true}
local unbanned_chests, banned_chests = {}, {}
for name, c in pairs(data.raw["logistic-container"]) do
	if allowed_modes[c.logistic_mode] then
		if banned(c) then unban(c); unbanned_chests[#unbanned_chests + 1] = name end
	elseif not banned(c) then
		ban(c); banned_chests[#banned_chests + 1] = name
	end
end
g.expect(fix, "storage and passive provider chests Ribbonia banned", sorted(unbanned_chests),
	"kr-passive-provider-strongbox, kr-passive-provider-warehouse, kr-storage-strongbox, kr-storage-warehouse")
g.expect(fix, "other logistic chests Ribbonia left allowed", sorted(banned_chests), "")

-- every machine that can recycle
local banned_machines = {}
for _, t in ipairs({"furnace", "assembling-machine"}) do
	for name, m in pairs(data.raw[t] or {}) do
		local recycles = false
		for _, cat in pairs(m.crafting_categories or {}) do
			if cat == "recycling" or cat == "recycling-or-hand-crafting" then recycles = true end
		end
		if recycles and not banned(m) then ban(m); banned_machines[#banned_machines + 1] = name end
	end
end
-- the __rigor-module copies are the machines with a rigor module inside
g.expect(fix, "recycling machines Ribbonia left allowed", sorted(banned_machines),
	"aop-salvager, aop-salvager__rigor-module, recycler__rigor-module, steam-recycler__rigor-module")

-- K2's crusher salvage (inserter -> parts) is recycling too
local salvage = {}
for name, r in pairs(data.raw.recipe) do
	if string.sub(name, 1, 9) == "kr-crush-" and not r.hidden then
		if not banned(r) then ban(r) end
		salvage[#salvage + 1] = name
	end
end
g.expect(fix, "K2 crusher salvage recipes", sorted(salvage), "kr-crush-bulk-inserter, kr-crush-burner-inserter, "
	.. "kr-crush-fast-inserter, kr-crush-inserter, kr-crush-kr-superior-inserter, kr-crush-kr-superior-long-inserter, "
	.. "kr-crush-long-handed-inserter, kr-crush-stack-inserter")

-- advanced circuits: allowed again, the plastic is forced through electronic components below
local circuit = data.raw.recipe["advanced-circuit"]
g.expect(fix, "advanced-circuit (Ribbonia's own ban)", tostring(circuit ~= nil and banned(circuit)), "true")
g.expect(fix, "advanced-circuit ingredients", g.list(circuit.ingredients),
	"copper-cable=4, electronic-circuit=4, kr-electronic-components=2")
unban(circuit)

-- recipes for the items Ribbonia forces through plasma or molten plastic. Every visible recipe that makes one must
-- be listed here, so a new one stops loading until it is sorted into ban or keep.
local forced = {
	["processing-unit"] = {
		ban = {"kr-bio-processing-circuit", "kr-matter-to-processing-unit", "paracelsin-processing-units-from-nitric-acid",
			"ske-processors-from-lithium"},
		keep = {"plasma-processing-unit", "processing-unit", "cerys-processing-units-from-nitric-acid"},
	},
	["low-density-structure"] = {
		ban = {"casting-low-density-structure-aluminum", "kr-matter-to-low-density-structure", "ske-lds-from-vesta"},
		keep = {"low-density-structure-molten-plastic", "ribbonia-low-density-structure", "low-density-structure",
			"casting-low-density-structure", "low-density-structure-from-aluminum"},
	},
	["molten-iron"] = {
		ban = {"iron-ore-melting", "molten-enriched-iron"},
		keep = {"plasma-molten-iron", "plasma-kr-molten-enriched-iron", "molten-iron-from-lava",
			"kr-molten-rare-metals-from-lava", "empty-molten-iron-barrel", "squeeze-metallic-asteroid-chunk", "sphalerite-melting"},
	},
	["molten-copper"] = {
		ban = {"copper-ore-melting", "molten-enriched-copper"},
		keep = {"plasma-molten-copper", "plasma-kr-molten-enriched-copper", "molten-copper-from-lava", "melt-box",
			"empty-molten-copper-barrel", "tetrahedrite-melting"},
	},
	["kr-electronic-components"] = {
		ban = {"kr-electronic-components", "kr-easy-electronic-components", "kr-electronic-components-with-lithium",
			"kr-crush-bulk-inserter", "kr-crush-stack-inserter", "kr-crush-kr-superior-inserter", "kr-crush-kr-superior-long-inserter"},
		keep = {"kr-electronic-components-molten-plastic", "kr-easy-electronic-components-molten-plastic",
			"kr-electronic-components-with-lithium-molten-plastic", "razi-orbital-scrap-sorting"},
	},
	["advanced-circuit"] = {
		ban = {},
		keep = {"advanced-circuit", "ribbonia-beacon", "fod-fulgoran-spaceship-corpse-chunk-crushing"},
	},
}
local banned_recipes = {}
for item, lists in pairs(forced) do
	local listed = {}
	for _, n in ipairs(lists.ban) do listed[n] = "ban" end
	for _, n in ipairs(lists.keep) do listed[n] = "keep" end
	local found = {}
	for name, r in pairs(data.raw.recipe) do
		local recycling = false
		for _, cat in pairs(r.categories or {}) do
			if string.find(cat, "recycling", 1, true) then recycling = true end
		end
		local makes = false
		for _, x in pairs(r.results or {}) do
			if x.name == item then makes = true end
		end
		if makes and not r.hidden and not recycling then
			found[#found + 1] = name
			if not listed[name] then
				g.fail(fix, "recipes that make " .. item, "only the listed ones", "new recipe " .. name .. ": sort it into ban or keep")
			end
		end
	end
	for name, how in pairs(listed) do
		local r = data.raw.recipe[name]
		if not r or r.hidden then g.fail(fix, "recipe " .. name .. " (makes " .. item .. ")", "present", "missing or hidden") end
		if how == "ban" and not banned(r) then ban(r); banned_recipes[#banned_recipes + 1] = name end
	end
end
g.expect(fix, "processing-unit (Ribbonia's own ban)", tostring(banned(data.raw.recipe["processing-unit"])), "true")
g.expect(fix, "low-density-structure (Ribbonia's own ban)", tostring(banned(data.raw.recipe["low-density-structure"])), "true")

g.done(fix, "allowed on Ribbonia: advanced-circuit, " .. sorted(unbanned_chests) .. "; banned on Ribbonia: "
	.. sorted(banned_machines) .. ", " .. sorted(salvage) .. ", " .. sorted(banned_recipes))
