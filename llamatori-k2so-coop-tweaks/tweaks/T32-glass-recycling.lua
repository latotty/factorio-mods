-- T32. Glass recycling gives the usual 25%
-- Recycling a K2 glass gave 1 sand, but glass is 16 sand -> 8 glass now (2 sand each), so that was 50% instead of
-- the usual 25% (the recycling recipe was made while glass still cost 4 sand). Above +100% glass productivity (an
-- advanced furnace with productivity module 4s gets +110%, legendary modules +250%) glass multiplied itself.
-- Found 2026-11-27 by a longer loop-finder run. Now it gives 1 sand half the time: 0.5 on average, the usual 25%,
-- so even +300% only breaks even.

local g = require("lib.guard")
local fix = "T32 glass recycling"

g.recipe(fix, "kr-glass", "kr-sand=16", "kr-glass=8")
local r = g.recipe(fix, "glass-recycling", "kr-glass=1", "kr-sand=1")
r.results = {{type = "item", name = "kr-sand", amount = 1, independent_probability = 0.5}}
g.done(fix, "glass-recycling gives " .. g.list(r.results))
