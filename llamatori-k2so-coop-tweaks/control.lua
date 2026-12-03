-- llamatori-k2so-coop-tweaks: runtime part. What and why: README.md (T21, T39).

-- T21. Ruins only on whitelisted planets (house rule)
-- Abandoned Ruins (AbandonedRuins_updated_fork 1.6.0) records false for planets its "all planets" setting
-- excludes, then only checks that a planet has an entry, so every planet passes: ruins spawned on modded planets
-- and on station surfaces such as Fulgora Orbital Defence's manufactory. The whitelist lives here instead: every
-- other planet is registered as "no spawning" for the active ruin set, through the mod's own remote interface.
-- That registration is not saved by the ruins mod, so it is repeated on every load.
local RUIN_PLANETS = { nauvis = true, vulcanus = true, gleba = true, fulgora = true, aquilo = true }

local function block_ruins()
	local iface = remote.interfaces["AbandonedRuins"]
	if not (iface and iface.no_spawning_on) then return end
	local set = settings.global["current-ruin-set"] and settings.global["current-ruin-set"].value
	if not set or set == "__none__" then return end
	for name, loc in pairs(prototypes.space_location) do
		-- planets are space locations of type "planet"; a planet's surface carries the planet's name
		if loc.type == "planet" and not RUIN_PLANETS[name] then remote.call("AbandonedRuins", "no_spawning_on", name, set) end
	end
end

-- T39. UTL refuel target (house rule)
-- UTLogistics 0.0.29 sends a low train to a fuel station with the wait "fuel full OR 30 s inactivity", fixed in its
-- code (scripts/trains/schedule.lua, FUEL_WAIT), so every refuel fills the locomotives completely. The map setting
-- "UTL: Refuel to (%)" lets the train go once its emptiest locomotive reaches that level, measured the way UTL
-- measures it (scripts/trains/fuel.lua). The train is let go by changing its "fuel full" condition to "0 s passed",
-- so it leaves the stop the normal way and UTL's own bookkeeping (it knows its stops by station name) is untouched.
-- The target is at least UTL's "Refuel below" + 10 points: a train let go right at "Refuel below" burned a little
-- on the way back, reached the depot just under it, and UTL raised "could not refuel completely" and sent it to
-- refuel again (tested: 70/70 left at 70.3 %, arrived at 69.8 %). 100 % = UTL unchanged. Anything else than UTL's
-- exact fuel stop is left alone.
local REFUEL_SETTING = "llamatori-utl-refuel-to"
local REFUEL_MARGIN = 10
local REFUEL_CHECK_TICKS = 30
local UTL_FUEL_INACTIVITY = 30 * 60

local function refuel_target()
	local setting = settings.global[REFUEL_SETTING]
	if not setting then return 100 end
	local target = setting.value
	-- UTL's effective "Refuel below" (map setting, or the value changed in the UTL manager)
	local ok, threshold = pcall(remote.call, "utl", "get_team_config", "player", "fuel_threshold")
	if not (ok and type(threshold) == "number") then
		threshold = settings.global["utl-fuel-threshold"] and settings.global["utl-fuel-threshold"].value or 0
	end
	return math.min(100, math.max(target, threshold + REFUEL_MARGIN))
end

-- like UTL: a locomotive's level is the mean of its fuel slots, each filled count / stack size; no fuel slots = full
-- Adapted from UTLogistics 0.0.29 by Marcel1853 (Apache-2.0, licenses/T39-UTLogistics-*), scripts/trains/fuel.lua:
-- its fraction() and Fuel.lowest() merged into one function by us, same measurement.
local function lowest_fuel(train)
	local lowest = 1
	for _, list in pairs({ train.locomotives.front_movers, train.locomotives.back_movers }) do
		for _, locomotive in pairs(list) do
			local inventory = locomotive.get_fuel_inventory()
			local size = inventory and #inventory or 0
			if size > 0 then
				local sum = 0
				for i = 1, size do
					local stack = inventory[i]
					if stack.valid_for_read then sum = sum + stack.count / stack.prototype.stack_size end
				end
				if sum / size < lowest then lowest = sum / size end
			end
		end
	end
	return lowest
end

-- the schedule index of UTL's fuel stop wait, when the train is standing at one; nil otherwise
local function utl_fuel_stop(train)
	if not (train.valid and train.state == defines.train_state.wait_station) then return nil end
	local stop = train.station
	if not (stop and stop.valid and stop.unit_number) then return nil end
	-- UTL's fuel wait first (cheap), then ask UTL whether the stop is one of its fuel stations
	local schedule = train.get_schedule()
	local index = schedule and schedule.current
	local record = index and schedule.get_record({ schedule_index = index })
	if not (record and record.temporary and record.station == stop.backer_name) then return nil end
	local wait = record.wait_conditions
	if not (wait and #wait == 2 and wait[1].type == "fuel_full" and wait[2].type == "inactivity"
		and wait[2].ticks == UTL_FUEL_INACTIVITY and wait[2].compare_type == "or") then return nil end
	local iface = remote.interfaces["utl"]
	if not (iface and iface.get_station) then return nil end
	local station = remote.call("utl", "get_station", stop.unit_number)
	if not (station and station.config and station.config.mode == "fuel") then return nil end
	return index
end

local function refuel_track(train)
	storage.refuel_waiting = storage.refuel_waiting or {}
	if utl_fuel_stop(train) then storage.refuel_waiting[train.id] = train end
end

local function refuel_scan()
	storage.refuel_waiting = {}
	for _, train in pairs(game.train_manager.get_trains({})) do refuel_track(train) end
end

local function refuel_check()
	local waiting = storage.refuel_waiting
	if not (waiting and next(waiting)) then return end
	local target = refuel_target()
	if target >= 100 then return end
	for id, train in pairs(waiting) do
		local index = train.valid and utl_fuel_stop(train)
		if not index then
			waiting[id] = nil
		elseif lowest_fuel(train) >= target / 100 then
			train.get_schedule().change_wait_condition({ schedule_index = index }, 1, { type = "time", ticks = 0 })
			waiting[id] = nil
		end
	end
end

script.on_init(function()
	block_ruins()
	refuel_scan()
end)
script.on_load(block_ruins)
script.on_configuration_changed(function()
	block_ruins()
	refuel_scan()
end)
script.on_event(defines.events.on_runtime_mod_setting_changed, function(e)
	if e.setting == "current-ruin-set" then block_ruins() end
end)
script.on_event(defines.events.on_train_changed_state, function(e)
	local train = e.train
	if train.state == defines.train_state.wait_station then
		refuel_track(train)
	elseif storage.refuel_waiting then
		storage.refuel_waiting[train.id] = nil
	end
end)
script.on_nth_tick(REFUEL_CHECK_TICKS, refuel_check)
