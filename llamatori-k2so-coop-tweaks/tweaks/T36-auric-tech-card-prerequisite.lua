-- T36. The Auric tech card research waits for gold plates
-- Secretas gives its "Auric tech card" research (golden-science-pack, trigger: craft 20 gold plates) the Secretas
-- discovery tech as its prerequisite. xy-k2so-enhancements-nulls-fork (patches/technology.lua) removes it and adds
-- nothing, so on a new map the research shows as available from the start, although no gold plate can be made
-- before the Steam recycler research. Its prerequisite is now the Steam recycler, which unlocks both gold plate
-- recipes. Reported in play (2026-11-30).
-- Only does anything with Secretas and xy-k2so-enhancements-nulls-fork installed.

if not (mods["secretas"] and mods["xy-k2so-enhancements-nulls-fork"]) then return end

local g = require("lib.guard")
local fix = "T36 Auric tech card prerequisite"

local t = g.technology(fix, "golden-science-pack")
g.expect(fix, "golden-science-pack prerequisites", table.concat(t.prerequisites or {}, ", "), "")
local trigger = t.research_trigger or {}
local item = type(trigger.item) == "table" and trigger.item.name or trigger.item
g.expect(fix, "golden-science-pack trigger", tostring(trigger.type) .. " " .. tostring(item) .. " x" .. tostring(trigger.count),
	"craft-item gold-plate x20")

-- the Steam recycler must still be the only way to gold plates
local makers = {}
for name, r in pairs(data.raw.recipe) do
	if not r.hidden then
		for _, res in pairs(r.results or {}) do
			if res.name == "gold-plate" then makers[#makers + 1] = name end
		end
	end
end
table.sort(makers)
g.expect(fix, "visible recipes making gold plate", table.concat(makers, ", "), "gold-plate, gold-plate-alt")
local recycler = g.technology(fix, "steam-recycler")
local unlocks = ", " .. g.unlocks(recycler) .. ", "
g.expect(fix, "steam-recycler unlocks both gold plate recipes",
	tostring(unlocks:find(", gold%-plate, ") ~= nil and unlocks:find(", gold%-plate%-alt, ") ~= nil), "true")

t.prerequisites = {"steam-recycler"}
g.done(fix, "golden-science-pack now needs steam-recycler")
