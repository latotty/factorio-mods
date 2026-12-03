-- T18. Age of Production Classic in K2SO
-- AoP Classic is written for Space Age alone; K2SO's and Null's AoP hooks only check the original mod's name.
-- 1. Drop the machines K2 already does better or that stack on top of K2's endgame: Arc Furnace (K2 Advanced
--    Furnace), Petrochemical Facility (K2 Advanced Chemical Plant), Atomic Enricher (Advanced Centrifuge, Atom
--    Forge), Advanced Assembling Machine (K2's), and the quantum set (assembler, stabilizer, computer). Their
--    techs go, and so do the recipes only they could craft (petrochemistry, uranium sifting).
--    The Core Miner goes too, with its deep-mineral chain and two productivity techs. Placing a second one on a
--    planet crashed Factorio 2.1: AoP Classic 1.9.8 refunds its modules through
--    defines.inventory.assembling_machine_modules, which 2.1 renamed crafter_modules. Its job, endless ore after
--    promethium science, is K2 matter's; the one ore matter lacked, sphalerite, comes from T22.
-- 2. Armory: Classic lists 14 vanilla ammo recipes and none of K2's. Every ammo, gun and throwable capsule an
--    assembler can make also goes in the Armory. Its built-in +50% applies to all of them (2.1 applies machine
--    productivity even where the recipe disallows productivity), so no recipe flags change.
-- 3. Lumber Mill charcoal (10 wood -> 2 carbon) printed K2 matter with the mill's +50%: no productivity.
-- 4. Calcite synthesis (8 stone + 2 carbon + 50 water -> 2 calcite) printed K2 matter even without productivity
--    (3.75 matter in, 4 out). 10 stone (4.45 in), and no productivity: AoP's "prevent loops" setting only
--    disallows it, which keeps modules out but not the synthesizer's or chemical plants' built-in bonus.
-- 5. Spoilage: AoP makes it a "nutrients" fuel (plus its own aop-spoilage category, which it adds to every chemical
--    burner and its Biomass Reactor), so biochambers could burn spoilage and Gleba lost its spoilage pressure.
--    Spoilage goes back to chemical fuel and keeps aop-spoilage: boilers, furnaces and the Biomass Reactor still
--    burn it, biochambers don't.
-- 6. The Biomass Reactor tech (craft 100 biomass) also needs the heating tower tech, which unlocks the heating
--    tower, steam turbine and heat pipes its recipe needs.
-- 7. AoP's biomass and greenhouse share K2's English names: they are "Compost" and "Hydroponic greenhouse" in
--    locale/en (the guard here only checks the prototypes still exist).

local g = require("lib.guard")
local expect, unlocks, remove_recipe, done = g.expect, g.unlocks, g.remove_recipe, g.done
local R, T = data.raw.recipe, data.raw.technology

local fix = "T18 Age of Production"

-- 1. Dropped machines
local techs = {
	["aop-arc-furnace"] = "aop-arc-furnace",
	["aop-petrochemistry"] = "aop-petrochemical-facility, aop-carbon-liquefaction, aop-petroleum-gas-dehydrogenation, aop-solid-fuel-melting",
	["aop-atomic-enricher"] = "aop-atomic-enricher, aop-uranium-sifting",
	["aop-automation-4"] = "aop-advanced-assembling-machine",
	["aop-quantum-machinery"] = "aop-quantum-assembler, aop-quantum-stabilizer, aop-quantum-computer",
	["aop-core-mining"] = "aop-core-miner, aop-core-mining, aop-mineral-slurry, aop-mineral-slurry-processing, "
		.. "aop-vulcanusian-crushing, aop-nauvitian-crushing, aop-gleban-crushing, aop-fulgoran-crushing, "
		.. "aop-maraxsian-crushing, aop-corrundumian-crushing, aop-frozetan-crushing, aop-mulunan-crushing, "
		.. "aop-moshinean-crushing, aop-paracelsian-crushing",
	["aop-core-mining-productivity"] = "",
	["aop-deep-mineral-refining-productivity"] = "",
}
local machines = {
	["aop-arc-furnace"] = "assembling-machine",
	["aop-petrochemical-facility"] = "assembling-machine",
	["aop-atomic-enricher"] = "assembling-machine",
	["aop-advanced-assembling-machine"] = "assembling-machine",
	["aop-quantum-assembler"] = "assembling-machine",
	["aop-quantum-stabilizer"] = "beacon",
	["aop-quantum-computer"] = "lab",
	["aop-core-miner"] = "assembling-machine",
}
-- the Core Miner's products; nothing else makes them
local minerals = { ["aop-deep-mineral"] = "item", ["aop-refined-mineral"] = "item", ["aop-mineral-slurry"] = "fluid" }
for name, list in pairs(techs) do
	-- Rigor Module adds its variants (aop-uranium-sifting__rigor_module_mod__10, ...) to the same tech
	local found = {}
	for r in string.gmatch(unlocks(g.technology(fix, name)), "[^, ]+") do
		if not r:find("__rigor_module_mod__", 1, true) then found[#found + 1] = r end
	end
	expect(fix, name .. " unlocks", table.concat(found, ", "), list)
end
for name, tech in pairs(T) do
	for _, p in pairs(tech.prerequisites or {}) do
		if techs[p] and not techs[name] then g.fail(fix, "technologies requiring " .. p, "none", name) end
	end
end
for name, proto_type in pairs(minerals) do
	local p = data.raw[proto_type][name]
	if not p then g.fail(fix, proto_type .. " " .. name, "present", "missing") end
	p.hidden = true
	p.hidden_in_factoriopedia = true
end
for name, proto_type in pairs(machines) do
	local e, item = data.raw[proto_type][name], data.raw.item[name]
	if not e or not item then g.fail(fix, proto_type .. " " .. name, "entity and item", (e and "entity" or "") .. (item and "item" or "")) end
	for _, p in pairs({ e, item }) do
		p.hidden = true
		p.hidden_in_factoriopedia = true
	end
end
local removed = 0
for name in pairs(techs) do
	local recipes = {}
	for _, e in pairs(T[name].effects or {}) do
		if e.type == "unlock-recipe" then recipes[#recipes + 1] = e.recipe end
	end
	for _, r in pairs(recipes) do remove_recipe(fix, r) removed = removed + 1 end
	T[name] = nil
end
-- recycling, K2 crushing and Paracelsin macerating of the dropped machines and minerals
for name, r in pairs(R) do
	for _, i in pairs(r.ingredients or {}) do
		if (machines[i.name] or minerals[i.name]) and not r.hidden then remove_recipe(fix, name) removed = removed + 1 break end
	end
end
-- nothing left may make the minerals
for name, r in pairs(R) do
	for _, x in pairs(r.results or {}) do
		if minerals[x.name] and not r.hidden then g.fail(fix, "visible recipes making " .. x.name, "none", name) end
	end
end
done(fix, "dropped 8 machines, 8 techs, " .. removed .. " recipes")

-- 2. Armory
local armory = data.raw["assembling-machine"]["aop-armory"]
expect(fix, "aop-armory crafting categories", table.concat(armory and armory.crafting_categories or {}, ", "), "ammunition")
expect(fix, "aop-armory productivity", g.num(armory.effect_receiver.base_effect.productivity), "0.5")
local assembler = { crafting = true, ["advanced-crafting"] = true, ["crafting-with-fluid"] = true, ["centrifuging-or-crafting"] = true }
local function kind(item)
	if data.raw.ammo[item] then return "ammo" end
	if data.raw.gun[item] then return "gun" end
	local c = data.raw.capsule[item]
	if c and c.capsule_action and c.capsule_action.type == "throw" then return "capsule" end
end
local added = 0
for name, r in pairs(R) do
	local results = r.results or {}
	local main = r.main_product or (#results == 1 and results[1].type == "item" and results[1].name)
	local k = main and not r.hidden and kind(main)
	local cats = r.categories or { "crafting" }
	local by_assembler, armoried = false, false
	for _, c in pairs(cats) do
		if assembler[c] then by_assembler = true end
		if c == "ammunition" then armoried = true end
	end
	if k and (by_assembler or armoried) then
		if not armoried then
			r.categories = table.deepcopy(cats)
			table.insert(r.categories, "ammunition")
			added = added + 1
		end
	end
end
done(fix, "Armory: " .. added .. " more recipes")

-- 3. Charcoal
local charcoal = g.recipe(fix, "aop-charcoal", "wood=10", "carbon=2")
expect(fix, "aop-charcoal productivity", tostring(charcoal.allow_productivity), "true")
g.no_productivity(charcoal)
done(fix, "aop-charcoal: no productivity (also built-in)")

-- 4. Calcite synthesis
local calcite = g.recipe(fix, "aop-calcite-synthesis", "carbon=2, stone=8, water=50", "calcite=2")
expect(fix, "aop-calcite-synthesis productivity", tostring(calcite.allow_productivity), "false")
for _, i in pairs(calcite.ingredients) do
	if i.name == "stone" then i.amount = 10 end
end
g.no_productivity(calcite)
done(fix, "aop-calcite-synthesis: 10 stone, no productivity")

-- 5. Spoilage fuel
local spoilage = data.raw.item["spoilage"]
expect(fix, "spoilage fuel categories", table.concat(spoilage.fuel_categories or {}, ", "), "nutrients, aop-spoilage")
expect(fix, "biochamber fuel categories",
	table.concat(data.raw["assembling-machine"]["biochamber"].energy_source.fuel_categories or {}, ", "), "nutrients")
spoilage.fuel_categories = { "chemical", "aop-spoilage" }
done(fix, "spoilage: chemical + aop-spoilage fuel, not nutrients")

-- 6. Biomass Reactor prerequisites
local reactor = g.technology(fix, "aop-biomass-reactor")
expect(fix, "aop-biomass-reactor prerequisites", table.concat(reactor.prerequisites or {}, ", "), "aop-woodworking")
g.technology(fix, "heating-tower")
table.insert(reactor.prerequisites, "heating-tower")
done(fix, "aop-biomass-reactor also needs heating-tower")

-- 7. Renamed in locale/en
if not data.raw.item["aop-biomass"] then g.fail(fix, "item aop-biomass (renamed Compost)", "present", "missing") end
if not data.raw["assembling-machine"]["aop-greenhouse"] then
	g.fail(fix, "assembling-machine aop-greenhouse (renamed Hydroponic greenhouse)", "present", "missing")
end
