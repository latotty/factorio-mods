-- T33. The fluid recycler gives back less gas from plastic bars and no oil from rocket fuel
-- The fluid recycler (liquid_recycler, Ribbonia) gives back 25% of each item's basic recipe as fluid, whichever recipe
-- made the item, and takes no productivity itself. Two of those made oil from nothing (found 2026-11-27):
-- * Plastic bar -> 2.5 petroleum gas. Ribbonia's simple molten plastic turns 200 petroleum gas (+10 hot fluoroketone)
--   into 200 molten plastic, and 10 molten plastic casts a bar: 50 gas back per 200 in, so once molten plastic and
--   casting productivity together reach x4 (the casting plant alone has +75%, plastic productivity research is
--   infinite) petroleum gas came from nothing. At +300% on both steps a bar costs 0.625 gas, so it now gives back
--   20 gas at 2.5% (0.5 per bar): a full cycle returns 80% of the gas. The user's pick.
-- * Rocket fuel -> 7.5 light oil + 12.5 oxygen. Vesta makes 2 rocket fuel from 2 oxygen, 4 lithium brine (from water)
--   and 5 hydrogen sulfide (30 petroleum gas + 1 sulfur make 50): 1.5 gas per rocket fuel, while the 7.5 light oil
--   it gives back cracks into 5 gas. That needs no productivity at all, and several rocket fuel recipes use no oil,
--   so this recovery recipe is removed.
-- Every other recovery recipe stays. Only does anything with the fluid recycler installed.

if not mods["liquid_recycler"] then return end

local g = require("lib.guard")
local fix = "T33 fluid recycler leaks"

local plastic = g.recipe(fix, "plastic-bar-fluid-recovery", "plastic-bar=1", "petroleum-gas=20@0.125")
plastic.results = {{type = "fluid", name = "petroleum-gas", amount = 20, independent_probability = 0.025}}
g.done(fix, "plastic-bar-fluid-recovery gives " .. g.list(plastic.results))

g.recipe(fix, "ske-rocket-fuel-from-vesta", "hydrogen-sulfide=5, kr-oxygen=2, lithium-brine=4", "rocket-fuel=2")
g.recipe(fix, "rocket-fuel-fluid-recovery", "rocket-fuel=1", "kr-oxygen=50@0.25, light-oil=30@0.25")
g.remove_recipe(fix, "rocket-fuel-fluid-recovery")
