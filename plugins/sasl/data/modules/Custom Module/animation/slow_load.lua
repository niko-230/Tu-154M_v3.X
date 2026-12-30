-- Slow loading of passengers, cargo and fuel (button in the loading window) and the refuelling panel outside.
-- 2026-12-23: moved here from xtlua (T154.zmisc2), same behaviour. Replaces B's old slow loading, which was switched off.

local B = "tu154b2/custom/"
local M = "tu154m/custom/"
local G = M .. "t154gnd/"

defineProperty("frame_time", globalPropertyf(B .. "time/frame_time"))
local frame_period = globalPropertyf("sim/operation/misc/frame_rate_period")
local bus27_left = globalPropertyf(B .. "elec/bus27_volt_left")
local bus27_right = globalPropertyf(B .. "elec/bus27_volt_right")
local bus36_left = globalPropertyf(B .. "elec/bus36_volt_left")
local bus36_right = globalPropertyf(B .. "elec/bus36_volt_right")
local ground_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local on_ground = globalPropertyi("sim/flightmodel/failures/onground_all")
local wheel_blocks = globalPropertyi(B .. "anim/gear_blocks")

-- buttons and results
local slow_button = globalPropertyf(M .. "payload/load_slow_btn_new") -- made by xtlua T154.ipad
local fast_button = globalPropertyi(B .. "payload/load_fast_btn")
local loading_now = globalPropertyf(M .. "start_smooth_loading")
local fuel_missing = globalPropertyf(M .. "fuel_req")
local fuel_from_truck = globalPropertyf(M .. "fuel_load_total")
local tanks_ready = globalPropertyf(M .. "fueling_cpmlt")
local cargo_missing = globalPropertyf(M .. "cargo_req")
local cargo_loaded = globalPropertyf(M .. "cargo_load")
local pax_missing = globalPropertyf(M .. "pax_req")
local pax_loaded = globalPropertyf(M .. "pax_load")
local tablet_page = globalPropertyf(M .. "t154_efb/page") -- made by xtlua T154.ipad

-- vehicles and doors
local fuel_truck_call = globalPropertyi(B .. "anim/fuel_tanker_call")
local fuel_truck = globalPropertyf(B .. "anim/fuel_tanker") -- 0 = at the plane
local catering = globalPropertyi(B .. "anim/catering_call")
local ladder_1 = globalPropertyi(B .. "anim/ladder_1_call")
local ladder_2 = globalPropertyi(B .. "anim/ladder_2_call")
local SLIDER = "sim/cockpit2/switches/custom_slider_on"
local door_cargo_1 = globalProperty(SLIDER .. "[2]")
local door_cargo_2 = globalProperty(SLIDER .. "[3]")
local door_1 = globalProperty(SLIDER .. "[4]")
local door_2 = globalProperty(SLIDER .. "[5]")
local door_kitchen = globalProperty(SLIDER .. "[6]")

-- fuel tanks. need = kg to have in the tank, ready = 1 when it is there
local FUEL = "sim/flightmodel/weight/m_fuel"
local function tank(name, index, order)
	return {
		fuel = globalProperty(FUEL .. "[" .. index .. "]"),
		order = globalPropertyi(B .. "payload/" .. order), -- set in the loading window or on the tablet
		breaker = globalPropertyf(G .. "rp_azs_tank" .. name), -- refuelling panel
		lamp = globalPropertyf(G .. "rp_tank" .. name .. "_lamp"),
		need = 0,
		ready = 0,
	}
end
local tank1 = tank("1", 0, "tank_1")
local tank4 = tank("4", 1, "tank_4")
local tank2R = tank("2R", 2, "tank_2R")
local tank2L = tank("2L", 3, "tank_2L")
local tank3R = tank("3R", 4, "tank_3R")
local tank3L = tank("3L", 5, "tank_3L")
local tanks = { tank1, tank4, tank2R, tank2L, tank3R, tank3L }
local wing_tanks = { tank2R, tank2L, tank3R, tank3L }
local fuel_total = globalPropertyf("sim/flightmodel/weight/m_fuel_total")
local fuel_2 = globalPropertyf("sim/flightmodel/weight/m_fuel2") -- X-Plane's other names for tanks 4 and 2R
local fuel_3 = globalPropertyf("sim/flightmodel/weight/m_fuel3")

-- passengers and cargo: now = weight on board, order = what was ordered
local STATION = "sim/flightmodel/weight/m_stations"
local cargo_1 = { now = globalProperty(STATION .. "[0]"), order = globalPropertyi(B .. "payload/cargo_1"), ready = 0 }
local cargo_2 = { now = globalProperty(STATION .. "[1]"), order = globalPropertyi(B .. "payload/cargo_2"), ready = 0 }
local kitchen = { now = globalProperty(STATION .. "[2]"), order = globalPropertyi(B .. "payload/kitchens"), ready = 0 }
local cargo = { cargo_1, cargo_2, kitchen }
local zones = {}
for i, zone in ipairs({ 1, 2, 4, 5, 6 }) do
	zones[i] = { now = globalProperty(STATION .. "[" .. (i + 3) .. "]"), order = globalPropertyi(B .. "payload/zone_" .. zone), ready = 0 }
end
local PAX_WEIGHT = 75

-- refuelling panel
local panel_cap = globalPropertyf(G .. "refuel_panel_cap")
local panel_light_switch = globalPropertyf(G .. "rp_lit_sw")
local panel_light = globalPropertyf(G .. "rp_lit")
local panel_on = globalPropertyf(G .. "rp_main_sw")
local panel_test = globalPropertyf(G .. "rp_test_push")
local panel_mode = globalPropertyf(G .. "rp_main_mode") -- 0..3
local panel_mode_tank4 = globalPropertyf(G .. "rp_4t_mode") -- 0..2
local panel_breaker_lamp = globalPropertyf(G .. "rp_to_azs_lamp")
local CAP_IN_FLIGHT = 0.03

local FLOW = 13.333 -- kg per second
local TRUCK_FULL = 17600 -- kg, then the truck goes away for more

local start_asked = false
local refuelling = false -- by the truck
local truck_called = false
local truck_away = 0 -- seconds left
local truck_away_set = false
local wing_tanks_ready = 0
local doors_closed = false
local test_counter = 0

local function sum(list, key)
	local total = 0
	for _, item in ipairs(list) do total = total + get(item[key]) end
	return total
end
local function add(property, amount) set(property, get(property) + amount) end
local function switch_off(property) if get(property) > 0 then set(property, 0) end end
local function tanks_not_ready() for _, t in ipairs(tanks) do t.ready = 0 end end
local function fuel_difference()
	local need = 0
	for _, t in ipairs(tanks) do need = need + t.need end
	return math.abs(need - get(fuel_total))
end

-- the order of filling: 1, then 3L and 3R to 1725 kg, then 2 and 3 together, 4 at the end
local function fill_tanks(passed, by_truck)
	local function fill(t, flow)
		add(t.fuel, flow * passed)
		if by_truck then add(fuel_from_truck, flow * passed) end
	end
	if get(tank1.fuel) < tank1.need then
		fill(tank1, FLOW)
		return
	end
	local left, right = get(tank3L.fuel), get(tank3R.fuel)
	if left < 1725 and right < 1725 and left < tank3L.need and right < tank3R.need then
		fill(tank3L, FLOW / 2)
		fill(tank3R, get(tank3L.fuel) < 1725 and FLOW / 2 or FLOW)
	else
		local flow = 13.33325 / (4 - wing_tanks_ready)
		if left < tank3L.need then fill(tank3L, flow) end
		if right < tank3R.need and (by_truck or get(tank3R.breaker) > 0) then fill(tank3R, flow) end
		for _, t in ipairs({ tank2R, tank2L }) do
			if get(t.fuel) < t.need then
				if by_truck and get(fuel_3) < get(t.fuel) then set(fuel_3, get(t.fuel)) end
				fill(t, flow)
			end
		end
	end
	local wings_full = true
	for _, t in ipairs(wing_tanks) do
		if by_truck then wings_full = wings_full and t.ready > 0
		else wings_full = wings_full and get(t.fuel) > t.need end
	end
	if wings_full and get(tank4.fuel) < tank4.need then
		if by_truck and get(fuel_2) < get(tank4.fuel) then set(fuel_2, get(tank4.fuel)) end
		fill(tank4, 13.33325)
	end
end

-- everything ordered is counted from zero again and the doors are opened
local function start_loading()
	for _, zone in ipairs(zones) do set(zone.now, 0) end
	for _, c in ipairs(cargo) do set(c.now, 0) end

	local ordered = sum(cargo, "order")
	if ordered - get(cargo_loaded) > 0 then
		set(cargo_missing, ordered - get(cargo_loaded))
	else
		set(cargo_loaded, ordered)
		set(cargo_missing, 0)
	end
	ordered = sum(zones, "order") * PAX_WEIGHT
	if ordered - get(pax_loaded) > 0 then
		set(pax_missing, ordered - get(pax_loaded))
	else
		set(pax_loaded, ordered)
		set(pax_missing, 0)
	end
	for _, t in ipairs(tanks) do
		if get(t.fuel) > t.need then set(t.fuel, t.need) end
	end
	if get(cargo_missing) > 0 then
		if get(cargo_1.order) > 0 then set(door_cargo_1, 1) end
		if get(cargo_2.order) > 0 then set(door_cargo_2, 1) end
	end
	if get(kitchen.order) - get(kitchen.now) > 5 then
		set(catering, 1)
		set(door_kitchen, 1)
	end
	if get(pax_missing) > 0 and get(door_2) == 0 then set(door_2, 1) end
	set(fuel_from_truck, 0)
	if get(panel_on) < 1 then refuelling = true end
	set(loading_now, 1)
	tanks_not_ready()
	truck_called = false
	start_asked = false
end

local function load_cargo(passed)
	for i, c in ipairs({ cargo_1, cargo_2 }) do
		if get(c.order) > get(c.now) then
			add(c.now, 6 * passed)
		else
			switch_off(i == 1 and door_cargo_1 or door_cargo_2)
			c.ready = 1
		end
	end
	if get(kitchen.order) > get(kitchen.now) then
		add(kitchen.now, 0.4 * passed)
	else
		kitchen.ready = 1
		set(catering, 0)
		set(door_kitchen, 0)
	end
	if get(cargo_missing) > 0 then
		set(cargo_loaded, sum(cargo, "now"))
		set(cargo_missing, sum(cargo, "order") - get(cargo_loaded))
	end
end

-- passengers come when the truck is done; the zones behind (3-5 here) partly wait for the front ones
local function load_passengers(passed)
	for i, zone in ipairs(zones) do
		if get(zone.order) * PAX_WEIGHT > get(zone.now) then
			if i <= 2 then add(zone.now, (3.5 + get(door_1)) * passed)
			elseif i == 3 or (zones[1].ready > 0 and zones[2].ready > 0) then add(zone.now, 3.5 * passed) end
		else
			if i == 2 and zones[1].ready > 0 then switch_off(door_1) end
			zone.ready = 1
		end
	end
	if zones[2].ready > 0 and zones[3].ready > 0 and zones[4].ready > 0 and zones[5].ready > 0 then switch_off(door_2) end
	set(pax_loaded, sum(zones, "now"))
	if get(pax_missing) > 0 then
		set(pax_missing, sum(zones, "order") * PAX_WEIGHT - get(pax_loaded))
	elseif not doors_closed then
		for _, item in ipairs({ catering, door_kitchen, ladder_1, ladder_2, door_1, door_2 }) do switch_off(item) end
		doors_closed = true
	end
end

local function truck_refuelling(passed)
	if get(tank1.fuel) > tank1.need - 1 then tank1.ready = 1 end
	if get(tank4.fuel) > tank4.need - 1 and tank2R.ready > 0 and tank2L.ready > 0 and tank3R.ready > 0 and tank3L.ready > 0 then tank4.ready = 1 end
	for _, t in ipairs(wing_tanks) do
		if get(t.fuel) > t.need - 1 then t.ready = 1 end
	end
	if get(wheel_blocks) < 1 then set(wheel_blocks, 1) end

	if get(fuel_truck) == 0 and get(fuel_from_truck) < TRUCK_FULL then
		fill_tanks(passed, true)
	else
		if get(fuel_from_truck) > TRUCK_FULL then -- the truck goes for more fuel
			truck_called = false
			set(fuel_truck_call, 0)
			if not truck_away_set then
				truck_away = 50
				truck_away_set = true
			end
			if truck_away < 5 then set(fuel_from_truck, 0) end
		else
			truck_away_set = false
			truck_away = 0
			if not truck_called then
				set(fuel_truck_call, 1)
				truck_called = true
			end
		end
		if truck_away > 0 then truck_away = truck_away - passed end
	end
end

local function slow_loading(passed)
	if get(on_ground) > 0 then
		local panel = get(panel_on) > 0
		if get(slow_button) > 0 then
			start_asked = true
			if not panel then
				for _, t in ipairs(tanks) do t.need = get(t.order) end
			end
		end
		if start_asked then start_loading() end

		local ready = tank2R.ready + tank2L.ready + tank3R.ready + tank3L.ready
		wing_tanks_ready = math.min(ready, 3)
		ready = ready + tank1.ready + tank4.ready
		local loaded = cargo_1.ready + cargo_2.ready + kitchen.ready
		for _, zone in ipairs(zones) do loaded = loaded + zone.ready end
		if fuel_difference() < 300 then ready = 6 end
		set(tanks_ready, ready)
		if get(loading_now) > 0 then set(fuel_missing, panel and 0 or fuel_difference()) end

		if loaded == 8 then
			set(loading_now, 0)
			set(cargo_missing, 0)
			set(pax_missing, 0)
			set(pax_loaded, 0)
			set(cargo_loaded, 0)
		end
		if panel then
			refuelling = false
			tanks_not_ready()
		end
		if ready == 6 and refuelling then
			refuelling = false
			switch_off(fuel_truck_call)
			tanks_not_ready()
		end
		if truck_called and get(fuel_truck_call) < 1 and refuelling then -- the truck was sent away by hand
			refuelling = false
			tanks_not_ready()
		end

		if get(loading_now) > 0 then
			if get(wheel_blocks) < 1 then set(wheel_blocks, 1) end
			load_cargo(passed)
			if not refuelling then load_passengers(passed) end
		else
			for _, c in ipairs(cargo) do c.ready = 0 end
			for _, zone in ipairs(zones) do zone.ready = 0 end
			doors_closed = false
		end
		if refuelling then truck_refuelling(passed) end
	end

	if get(fast_button) > 0 then
		set(loading_now, 0)
		refuelling = false
		set(pax_loaded, 0)
		set(cargo_loaded, 0)
	end
	if get(ground_speed) > 2 then
		refuelling = false
		switch_off(loading_now)
		switch_off(cargo_missing)
		switch_off(pax_missing)
	end
end

-- ===== refuelling panel =====
local MODES = { -- kg by the position of the mode switch
	[0] = { t2 = 2060, t3 = 3785 },
	[1] = { t2 = 3310, t3 = 5035 },
	[2] = { t2 = 5420, t3 = 5405 },
	[3] = { t2 = 9500, t3 = 5405, t4 = { [0] = 2000, [1] = 4000, [2] = 6595 } },
}

local function lamp_to(lamp, lit, step)
	if lit then
		if get(lamp) < 1 then add(lamp, step) end
	elseif get(lamp) > 0 then
		add(lamp, -step)
	end
end

local function panel_orders()
	local mode = MODES[get(panel_mode)]
	if mode then
		tank1.need = 3300 * get(tank1.breaker)
		tank2R.need = mode.t2 * get(tank2R.breaker)
		tank2L.need = mode.t2 * get(tank2L.breaker)
		tank3R.need = mode.t3 * get(tank3R.breaker)
		tank3L.need = mode.t3 * get(tank3L.breaker)
		if not mode.t4 then tank4.need = 0
		elseif mode.t4[get(panel_mode_tank4)] then tank4.need = mode.t4[get(panel_mode_tank4)] * get(tank4.breaker) end
	end
	for _, t in ipairs(tanks) do set(t.order, math.floor(t.need)) end
end

local function panel_lamps(step)
	lamp_to(panel_breaker_lamp, sum(tanks, "breaker") > 0, step)
	if get(panel_test) < 1 then
		test_counter = 0
		for _, t in ipairs(tanks) do lamp_to(t.lamp, get(t.fuel) < t.need, step) end
	else -- test: all lamps off for a moment, then the full tanks light
		if test_counter < 6 then test_counter = test_counter + 0.3 * step end
		for _, t in ipairs(tanks) do
			if test_counter < 2 then lamp_to(t.lamp, false, step)
			elseif get(t.fuel) >= t.need then lamp_to(t.lamp, true, step) end
		end
	end
end

local function refuelling_panel(passed)
	local cap = get(panel_cap)
	if get(ground_speed) > 30 then
		if cap > CAP_IN_FLIGHT + 0.0001 then set(panel_cap, CAP_IN_FLIGHT) end
	elseif math.abs(cap - CAP_IN_FLIGHT) < 0.0001 then
		set(panel_cap, 1)
	end

	local on = get(panel_on) > 0
	local power36 = get(bus36_left) + get(bus36_right) > 5
	if on then panel_orders() end
	if on and get(tablet_page) == 11 then set(tablet_page, 12) end
	set(panel_light, (get(bus27_left) > 5 or get(bus27_right) > 5) and get(panel_light_switch) > 0 and 1 or 0)
	if on and power36 then
		panel_lamps(10 * get(frame_time))
		if get(fuel_truck) == 0 then fill_tanks(passed, false) end
	else
		for _, t in ipairs(tanks) do set(t.lamp, 0) end
		set(panel_breaker_lamp, 0)
	end
end

function update()
	local passed = get(frame_period)
	slow_loading(passed)
	refuelling_panel(passed)
end
