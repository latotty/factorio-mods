-- T12. One cargo landing pad per planet, unloading range in its place (house rule)
-- Maraxsis adds an infinite tech for one more cargo landing pad per planet each level. Several pads remove the
-- late-game puzzle of feeding one pad; a bay's throughput is capped by inserter space or robot speed, so
-- unloading range is what helps at mega-base scale. Delete Maraxsis' tech and move Unloading Bay Range Tech's
-- infinite range tech into its slot: Maraxsis' prerequisites and science packs, but its own gentler cost.
-- Rubia's +1 landing pad tech is deleted too, and no technology may add landing pads.

local g = require("lib.guard")
local num, fail, expect, done = g.num, g.fail, g.expect, g.done

local fix = "T12 landing pad tech replaced by unloading range"
local T = data.raw.technology
local old, new = T["cargo-landing-pad-capacity"], T["landing-pad-unloading-bay-range"]
if not old then fail(fix, "technology cargo-landing-pad-capacity (Maraxsis)", "present", "missing") end
if not new then fail(fix, "technology landing-pad-unloading-bay-range (Unloading Bay Range Tech)", "present", "missing") end
local function effects(t)
	local e = {}
	for _, x in pairs(t.effects or {}) do e[#e + 1] = x.type .. "=" .. num(x.modifier) end
	return table.concat(e, ", ")
end
local function packs(t)
	local p = {}
	for _, x in pairs(t.unit and t.unit.ingredients or {}) do p[#p + 1] = (x[1] or x.name) .. "=" .. num(x[2] or x.amount) end
	table.sort(p)
	return table.concat(p, ", ")
end
local function cost(t) return tostring(t.max_level) .. " " .. tostring(t.unit and t.unit.count_formula) .. " " .. num(t.unit and t.unit.time) .. "s" end
expect(fix, "cargo-landing-pad-capacity effects", effects(old), "cargo-landing-pad-count=1")
expect(fix, "cargo-landing-pad-capacity cost", cost(old), "infinite 5^(L-1)*5000 60s")
expect(fix, "landing-pad-unloading-bay-range effects", effects(new), "max-cargo-bay-unloading-distance=10")
expect(fix, "landing-pad-unloading-bay-range cost", cost(new), "infinite 1.5^L*500 60s")
expect(fix, "landing-pad-unloading-bay-range prerequisites", table.concat(new.prerequisites or {}, ", "), "landing-pad-unloading-bay")
for name, t in pairs(T) do
	for _, p in pairs(t.prerequisites or {}) do
		if p == "cargo-landing-pad-capacity" then fail(fix, "technologies requiring cargo-landing-pad-capacity", "none", name) end
	end
end
local prereqs = { "landing-pad-unloading-bay" }
for _, p in pairs(old.prerequisites or {}) do prereqs[#prereqs + 1] = p end
new.prerequisites = prereqs
new.unit.ingredients = table.deepcopy(old.unit.ingredients)
new.order = old.order
T["cargo-landing-pad-capacity"] = nil
done(fix, "cargo-landing-pad-capacity deleted, unloading range tech now needs " .. packs(new))

-- Rubia's postgame tech (Operation craptonite man) gives one more pad too: deleted, nothing replaces it.
-- Then no technology may add landing pads, so a new mod doing it stops loading here instead of slipping in.
-- Rubia also adds a placeholder "rubia-unknown-technology-<name>" for it; its script syncs every placeholder with
-- the real tech and crashes on load if the real one is gone, so the placeholder goes too.
local rubia_names = { "rubia-cargo-landing-pad-capacity", "rubia-unknown-technology-rubia-cargo-landing-pad-capacity" }
local rubia = T[rubia_names[1]]
for _, n in pairs(rubia_names) do
	if not T[n] then fail(fix, "technology " .. n .. " (Rubia)", "present", "missing") end
end
expect(fix, "rubia-cargo-landing-pad-capacity effects", effects(rubia), "cargo-landing-pad-count=1")
for name, t in pairs(T) do
	for _, p in pairs(t.prerequisites or {}) do
		for _, n in pairs(rubia_names) do
			if p == n then fail(fix, "technologies requiring " .. n, "none", name) end
		end
	end
end
for _, n in pairs(rubia_names) do T[n] = nil end
for name, t in pairs(T) do
	for _, e in pairs(t.effects or {}) do
		if e.type == "cargo-landing-pad-count" then fail(fix, "technologies adding cargo landing pads", "none", name) end
	end
end
done(fix, "rubia-cargo-landing-pad-capacity and its unknown-technology placeholder deleted; no technology adds landing pads")
