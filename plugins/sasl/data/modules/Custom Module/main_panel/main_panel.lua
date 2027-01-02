-- this is actual panel. here will be placed all gauges for panel.png and 2D popup panels

size = { 2048, 2048 }


-- MFD power, lighting, keys and radar panel of cockpit v1. 2026-12-23: moved here from xtlua (T154.kontur), same behaviour.
local K = "tu154m/custom/mfd/"
local EFIS = "sim/cockpit2/EFIS/"

local cockpit_v1 = globalPropertyi("tu154b2/custom/b2/kontur_on") -- 1 = cockpit v1, 0 = cockpit v2
local frame_time = globalPropertyf("tu154b2/custom/time/frame_time")
local startup_running = globalPropertyi("sim/operation/prefs/startup_running")
local kln_on = globalPropertyi("tu154b2/custom/switchers/ovhd/kln_on")
local uns2_on = globalPropertyf("tu154m/custom/uns2_on")
local vbe_1_on = globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_1_on")
local vbe_2_on = globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_2_on")
local ubs_power_l = globalPropertyf("tu154m/custom/ubs/left_power")
local ubs_power_r = globalPropertyf("tu154m/custom/ubs/right_power")

-- weather radar
local radar_on = globalPropertyf(K .. "weather_sys")
local radar_panel_lit = globalPropertyf(K .. "weather_lit")
local radar_gain_l = globalPropertyf(K .. "rru_l")
local radar_gain_r = globalPropertyf(K .. "rru_r")
local radar_mode = globalPropertyi("tu154b2/custom/switchers/console/rls_mode")
local radar_fail = globalPropertyi("tu154b2/custom/failures/radar_fail")
local bus36_left = globalPropertyf("tu154b2/custom/elec/bus36_volt_left")
local tilt_set = globalPropertyf("tu154/mfd/tilt_set")

-- X-Plane's own map pictures
local map_tcas = globalPropertyi(EFIS .. "EFIS_tcas_on")
local map_tcas_fo = globalPropertyi(EFIS .. "EFIS_tcas_on_copilot")
local map_weather = globalPropertyi(EFIS .. "EFIS_weather_on")
local map_weather_fo = globalPropertyi(EFIS .. "EFIS_weather_on_copilot")
local map_fix = globalPropertyi(EFIS .. "EFIS_fix_on")
local map_ndb = globalPropertyi(EFIS .. "EFIS_ndb_on")
local map_mode = globalPropertyi("sim/cockpit/switches/EFIS_map_submode")
local map_mode_fo = globalPropertyi(EFIS .. "map_mode_copilot")

local function mfd_side(side, bus, brightness, glow)
	return {
		power = globalPropertyf(K .. side .. "_power"), -- overhead switch
		lamp = globalPropertyf(K .. "light/" .. side .. "_power"),
		off = globalPropertyf(K .. side .. "_onoff"), -- 0 = MFD running, 1 = off
		key_lights = globalPropertyf(K .. "button_lights_" .. string.sub(side, 1, 1)),
		bus27 = globalPropertyf(bus),
		brightness = globalPropertyf(K .. brightness), -- DIM keys
		glow = globalProperty(glow), -- screen glow
		on_time = 0,
	}
end
local mfd_left = mfd_side("left", "tu154b2/custom/elec/bus27_volt_left", "kntr_1_brt_sw", "sim/cockpit2/switches/instrument_brightness_ratio[14]")
local mfd_right = mfd_side("right", "tu154b2/custom/elec/bus27_volt_right", "kntr_2_brt_sw", "sim/cockpit2/switches/instrument_brightness_ratio[15]")
local kontur_chosen = globalPropertyi(K .. "kontur") -- tablet, Navigation row: 1 = Kontur instead of the MFD 640
set(mfd_left.glow, 0.6)
set(mfd_right.glow, 0.6)

-- Groza panel (cockpit v2) and HSI source. 2026-12-23: moved here from xtlua (T154.btwo)
local groza_out = globalPropertyf("tu154m/custom/b2/groza_ext")
local groza_turn = globalPropertyf("tu154m/custom/b2/groza_rot")
local hsi_source = globalPropertyi("sim/cockpit/switches/HSI_selector")

-- 2026-12-23: moved here from xtlua (T154.zmisc), same behaviour
local B = "tu154b2/custom/"
local M = "tu154m/custom/"
local BRIGHTNESS = "sim/cockpit2/switches/instrument_brightness_ratio"
local uns1_on = globalPropertyf(M .. "uns1_on")
local bus27_l = globalPropertyf(B .. "elec/bus27_volt_left")
local bus27_r = globalPropertyf(B .. "elec/bus27_volt_right")
local gns_light = globalPropertyf(B .. "lights/gns430_lit")
local gns_knob = globalProperty(BRIGHTNESS .. "[16]")
-- 2026-12-29 (user): KLN night glow (kln_LIT.png), only with the KLN on and the sun low; full daylight = sun above 6 deg, as in save_state.lua
createGlobalPropertyf(B .. "lights/kln_lit", 0)
createGlobalPropertyf(B .. "lights/kln_button_lit", 0) -- 2026-12-29 (user): power button circle and PUSH ON, lit already by the overhead switch
local kln_glow = {
	lit = globalPropertyf(B .. "lights/kln_lit"),
	button = globalPropertyf(B .. "lights/kln_button_lit"),
	on = globalPropertyi("custom/KLN90/kln_state"), -- 1 = KLN running
	sun = globalPropertyf("sim/graphics/scenery/sun_pitch_degrees"),
}
-- 2026-12-30 (user): VHF 1/2 faces glow only when the set is powered and the sun is low, same rule as the KLN
createGlobalPropertyf(B .. "lights/vhf1_face", 0)
createGlobalPropertyf(B .. "lights/vhf2_face", 0)
local vhf_glow = {
	{ lit = globalPropertyf(B .. "lights/vhf1_face"), power = globalPropertyf(B .. "radio/vhf1_cc") },
	{ lit = globalPropertyf(B .. "lights/vhf2_face"), power = globalPropertyf(B .. "radio/vhf2_cc") },
}
local fire_system_cc = globalPropertyf(B .. "fire/fire_sys_cc")
local speed_mid_needle = globalPropertyf(B .. "gauges/speed/speed_mid_needle")
local speed_mid_1000 = globalPropertyf(M .. "gauges/speed/speed_mid_1000")
local variometers = {
	{ on = globalPropertyi(B .. "switchers/ovhd/var_left"), knob = globalPropertyf(B .. "gauges/vsi/vsi_brt_left"), light = globalPropertyf(M .. "gauges/vsi/vsi_lit_left") },
	{ on = globalPropertyi(B .. "switchers/ovhd/var_right"), knob = globalPropertyf(B .. "gauges/vsi/vsi_brt_right"), light = globalPropertyf(M .. "gauges/vsi/vsi_lit_right") },
}
local panel_lights = { -- X-Plane brightness channel = our light
	{ globalProperty(BRIGHTNESS .. "[24]"), globalPropertyf(B .. "lights/ovhd_panel_int") },
	{ globalProperty(BRIGHTNESS .. "[28]"), globalPropertyf(B .. "lights/mid_left_panel_int") },
	{ globalProperty(BRIGHTNESS .. "[31]"), globalPropertyf(B .. "lights/ovhd_front_panel_flood") },
	{ globalProperty(BRIGHTNESS .. "[20]"), globalPropertyf(B .. "lights/front_panel_flood") },
}
local ovhd_light = panel_lights[1][2]
local ark_1_light = globalPropertyf(B .. "lights/ark1_all_lit")
local ark_2_light = globalPropertyf(B .. "lights/ark2_all_lit")

-- КУРС-МП test: runs for a minute after switching on, the VOR needle shows 0 and there is no distance
local kurs_mp = {
	{ on = globalPropertyi(B .. "switchers/ovhd/curs_np_on_1"), bus36 = globalPropertyf(B .. "elec/bus36_volt_left"), test = globalPropertyf(M .. "radios/kursmp_test1"),
		bearing = globalPropertyf(B .. "radio/vor_bear_1"), distance = globalPropertyf("sim/cockpit/radios/nav1_dme_dist_m"), time = 0 },
	{ on = globalPropertyi(B .. "switchers/ovhd/curs_np_on_2"), bus36 = globalPropertyf(B .. "elec/bus36_volt_right"), test = globalPropertyf(M .. "radios/kursmp_test2"),
		bearing = globalPropertyf(B .. "radio/vor_bear_2"), distance = globalPropertyf("sim/cockpit/radios/nav2_dme_dist_m"), time = 0 },
}
local frame_period = globalPropertyf("sim/operation/misc/frame_rate_period")

-- water level: free only on the ground with the wheel blocks set; otherwise it can not rise, and does not change at all with the belts sign on
local water_level = globalPropertyf(B .. "misc/water_level")
local belts_sign = globalPropertyi(B .. "switchers/ovhd/sign_belts")
local on_ground = globalPropertyi("sim/flightmodel/failures/onground_all")
local wheel_blocks = globalPropertyi(B .. "anim/gear_blocks")
local water_kept = 0

-- ear effect (option in the settings, off by default)
local ear_effect = globalPropertyf(M .. "t154cfg/ear_effect") -- made by xtlua T154.config_i
local felt_altitude = globalPropertyf("sim/cockpit2/oxygen/indicators/pilot_felt_altitude_ft")
local head_x = globalPropertyf("sim/graphics/view/pilots_head_x")
local cabin_vvi = globalPropertyf(B .. "gauges/airbleed/cabin_vvi_new")
local openings = {}
for _, name in ipairs({ "cockpit_window_left", "cockpit_window_right", "pax_door_1", "pax_door_2", "pax_door_3" }) do
	openings[#openings + 1] = globalPropertyf(B .. "anim/" .. name)
end
local ear_time, ear_started = 0, false
local cockpit_lights = globalPropertyf("sim/cockpit/electrical/cockpit_lights")

-- 2026-12-24: moved here from xtlua (T154.zmisc3), same behaviour
-- artificial horizons: smooth movement; without power they follow slowly, and only when the plane moves
local ground_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local horizons = {}
for i, side in ipairs({ { "L", "left" }, { "R", "right" } }) do
	local h = { on = globalPropertyi(B .. "switchers/ovhd/pkp_" .. side[2] .. "_on"), bus36 = globalPropertyf(B .. "elec/bus36_volt_" .. side[2]) }
	for _, axis in ipairs({ "pitch_", "roll_" }) do
		h[#h + 1] = { from = globalPropertyf(B .. "gauges/ahz/" .. axis .. side[1]), shown = globalPropertyf(M .. "gauges/ahz/" .. axis .. side[1] .. "_new") }
		set(h[#h].shown, math.random(0, 2))
	end
	horizons[i] = h
end
local absu_smooth = globalPropertyi(B .. "switchers/console/absu_smooth_on")
local absu_smooth_cap = globalPropertyi(B .. "switchers/console/absu_smooth_on_cap")
local sync_baro = globalPropertyf(M .. "t154cfg/sync_baro") -- made by xtlua T154.config_i
local press_knob_left = globalPropertyf(M .. "uvo15_press_knob")
local press_knob_right = globalPropertyf(M .. "vem72_press_knob")
local tks_course = globalPropertyi(B .. "switchers/ovhd/tks_course_set")
local tks_corrector = globalPropertyi(B .. "switchers/ovhd/tks_mode_right")

-- ===== commands =====
local function on_press(name, description, action)
	sasl.registerCommandHandler(sasl.createCommand(name, description), 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then action() end
		return 0
	end)
end
local function toggle(value) set(value, get(value) > 0 and 0 or 1) end
local function step(value, by, low, high) set(value, math.max(low, math.min(high, get(value) + by))) end

-- ТКС: works while the command is held
local function while_held(name, action, release)
	sasl.registerCommandHandler(sasl.createCommand(name, name:sub(6)), 0, function(phase)
		if phase == SASL_COMMAND_CONTINUE then action()
		elseif phase == SASL_COMMAND_END and release then release() end
		return 0
	end)
end
while_held("t154/TKS_set_left", function() set(tks_course, -1) end, function() set(tks_course, 0) end)
while_held("t154/TKS_set_right", function() set(tks_course, 1) end, function() set(tks_course, 0) end)
while_held("t154/TKS_correct_main", function() set(tks_corrector, 1) end)
while_held("t154/TKS_correct_control", function() set(tks_corrector, 0) end)

on_press("tu154/mfd/l/power", "MFD L power switch (МФИ N1)", function() toggle(mfd_left.power) end)
on_press("kontur/ovhd_onoff_l", "Kontur L OVHD ONOFF", function() toggle(mfd_left.power) end) -- old name, kept for users' key assignments
on_press("tu154/mfd/r/power", "MFD R power switch (МФИ N2)", function() toggle(mfd_right.power) end)
on_press("kontur/ovhd_onoff_r", "Kontur R OVHD ONOFF", function() toggle(mfd_right.power) end) -- old name
on_press("tu154/mfd/tilt_up", "WX radar tilt up", function() step(tilt_set, 0.25, -15, 15) end)
on_press("tu154/mfd/tilt_dn", "WX radar tilt down", function() step(tilt_set, -0.25, -15, 15) end)
on_press("tu154/mfd/l/dim_up", "MFD L DIM +", function() step(mfd_left.brightness, 0.05, 0, 1) end)
on_press("tu154/mfd/l/dim_dn", "MFD L DIM -", function() step(mfd_left.brightness, -0.05, 0, 1) end)
on_press("tu154/mfd/r/dim_up", "MFD R DIM +", function() step(mfd_right.brightness, 0.05, 0, 1) end)
on_press("tu154/mfd/r/dim_dn", "MFD R DIM -", function() step(mfd_right.brightness, -0.05, 0, 1) end)

-- the MFD keys themselves (tu154/mfd/l/..., tu154/mfd/r/...) are created by mfd640.lua

-- 2026-12-27: map ranges of the Kontur units (kontur.lua, taws/scr_map_side.lua)
createGlobalPropertyi(K .. "range_l", 3)
createGlobalPropertyi(K .. "range_r", 3)

-- buttons of the Kontur screens (option of cockpit v1): kontur.lua
for _, button in ipairs({ { "onoff", "ONOFF" }, { "rls", "RLS" }, { "nav", "NAV" }, { "tcas", "TCAS" }, { "taws", "TAWS" }, { "zoomin", "Zoom In" },
	{ "zoomout", "Zoom Out" }, { "btn1", "BTN1" }, { "btn2", "BTN2" }, { "btn3", "BTN3" }, { "info", "INFO" } }) do
	sasl.createCommand("kontur/" .. button[1] .. "_btn_l", "Kontur L " .. button[2] .. " Button")
	sasl.createCommand("kontur/" .. button[1] .. "_btn_r", "Kontur R " .. button[2] .. " Button")
end

-- ===== logic =====
local LIGHT_DELAY = 3 -- seconds from power to key lights and screen glow

-- lamp, key lights and screen glow follow the MFD's own power
local function mfd_lights(mfd, passed)
	local running = get(mfd.power) > 0 and get(mfd.bus27) > 18
	mfd.on_time = running and mfd.on_time + passed or 0
	set(mfd.off, running and 0 or 1)
	set(mfd.lamp, running and 1 or 0)
	local lit = mfd.on_time > LIGHT_DELAY
	set(mfd.key_lights, lit and 0.6 or 0)
	set(mfd.glow, lit and get(mfd.brightness) or 0)
end

local function mfd_dark(mfd)
	mfd.on_time = 0
	set(mfd.off, 1)
	set(mfd.lamp, 0)
end

-- nothing shows X-Plane's own map pictures in v1; the Groza cockpit switches some of them on
local function xplane_maps_off()
	set(map_tcas, 0)
	set(map_tcas_fo, 0)
	set(map_weather, 0)
	set(map_weather_fo, 0)
	set(map_mode, 1)
	set(map_mode_fo, 1)
end

-- moved from T154.zmisc: power, lights and gauges; runs after all instruments of this panel
local function panel_power_and_lights()
	local power = get(bus27_l) > 5 or get(bus27_r) > 5
	local kln = power and get(kln_on) > 0
	set(uns1_on, kln and 1 or 0)
	set(gns_light, kln and get(gns_knob) or 0)
	-- KLN night glow: starts at 6 deg of sun height, full at 3 deg and below
	local dusk = math.max(0, math.min(1, (6 - get(kln_glow.sun)) / 3))
	set(kln_glow.lit, (get(kln_glow.on) or 0) > 0 and dusk or 0)
	set(kln_glow.button, kln and dusk or 0) -- kln = plane powered and the overhead switch on
	for _, v in ipairs(vhf_glow) do set(v.lit, get(v.power) > 0 and dusk or 0) end
	if power then set(fire_system_cc, 0) end
	for _, v in ipairs(variometers) do set(v.light, power and get(v.on) > 0 and get(v.knob) or 0) end
	for _, p in ipairs(panel_lights) do set(p[1], get(p[2])) end
	set(ark_1_light, get(ovhd_light) * 2)
	set(ark_2_light, get(ovhd_light) * 2)
	set(speed_mid_1000, get(speed_mid_needle) > 360 and 1 or 0)
end

local function move_horizons(passed)
	for _, h in ipairs(horizons) do
		local speed = 0
		if get(h.bus36) > 5 and get(h.on) > 0 then speed = 5
		elseif get(ground_speed) > 0.8 then speed = 2 end
		if speed > 0 then
			for _, axis in ipairs(h) do
				local shown = get(axis.shown)
				set(axis.shown, shown + (get(axis.from) - shown) * passed * speed)
			end
		end
	end
end

local function caps_and_knobs()
	if get(absu_smooth_cap) < 1 then set(absu_smooth, 0) end
	local sync = get(sync_baro)
	if sync == 1 then set(press_knob_right, get(press_knob_left))
	elseif sync == 2 then set(press_knob_left, get(press_knob_right)) end
end

local function kurs_mp_test(k)
	k.no_distance = false
	if get(k.on) > 0 and get(k.bus36) > 5 then
		if get(k.test) > 0 then
			k.time = k.time + get(frame_period)
			k.no_distance = true
		end
		if k.time < 60 then
			set(k.test, 1)
			set(k.bearing, 0)
		elseif k.time > 61 then
			set(k.test, 0)
		end
	else
		k.time = 0
		set(k.test, 0)
	end
end

local function water()
	local level = get(water_level)
	local filling = get(on_ground) > 0 and get(wheel_blocks) > 0
	if filling or (get(belts_sign) < 1 and level <= water_kept) then
		water_kept = level
	else
		set(water_level, water_kept)
	end
end

-- these X-Plane values are written after X-Plane has calculated its own, as xtlua did
local function after_flight_model()
	for _, k in ipairs(kurs_mp) do
		if k.no_distance then set(k.distance, 0) end
	end
	if get(cockpit_lights) > 0.3 then set(cockpit_lights, 0.3) end
	if get(ear_effect) > 0 and get(head_x) > -1.3 then
		for _, opening in ipairs(openings) do
			if get(opening) >= 0.1 then return end
		end
		local vvi = math.abs(get(cabin_vvi))
		if vvi > 60 then
			if not ear_started then
				ear_time = vvi / 8.42 * 0.6
				ear_started = true
			end
			if ear_time > 0 then set(felt_altitude, 155000) end
		else
			ear_started = false
			ear_time = 0
		end
		if ear_time > 0 then ear_time = ear_time - get(frame_period) end
	end
end
local AFTER_FLIGHT_MODEL = 1
if sasl.registerFlightLoop and sasl.scheduleFlightLoop then
	sasl.scheduleFlightLoop(sasl.registerFlightLoop(AFTER_FLIGHT_MODEL, function()
		after_flight_model()
		return -1 -- again in the next frame
	end), -1)
end

-- moved from T154.zmisc: start values
local start_values = {}
for name, value in pairs({ ["payload/crew_num"] = 4, ["payload/cabin_num"] = 4, ["payload/tank_3L"] = 5405, ["payload/tank_3R"] = 5405, ["payload/tank_4"] = 4000 }) do
	start_values[#start_values + 1] = { globalPropertyi(B .. name), value }
end
local cabin_diff_set = globalPropertyf(B .. "switchers/sard/sard_diff_set")
local msrp_year_ten = globalPropertyi(B .. "switchers/eng/msrp_year_ten")
local msrp_year_one = globalPropertyi(B .. "switchers/eng/msrp_year_one")
local brightness_19 = globalProperty(BRIGHTNESS .. "[19]")
local running_on = {}
for i, name in ipairs({ M .. "uns1_on", M .. "uns2_on", K .. "left_power", K .. "right_power", M .. "ubs/left_power", M .. "ubs/right_power", K .. "weather_mode",
	B .. "kontur/srpbz", M .. "switchers/eng/szt_1", M .. "switchers/eng/szt_2", M .. "switchers/eng/szt_3" }) do
	running_on[i] = globalPropertyf(name)
end
local throttle_off = {}
for i = 1, 3 do throttle_off[i] = globalPropertyi(B .. "buttons/console/absu_throt_off_" .. i) end

local function start_cold() -- autothrottle of all engines off
	if get(startup_running) < 1 then
		for _, button in ipairs(throttle_off) do set(button, 1) end
	end
end
local function start_msrp_year()
	set(msrp_year_ten, get(msrp_year_one))
	set(msrp_year_one, 0)
end
local function start_before_instruments()
	if get(startup_running) > 0 then
		for _, value in ipairs(running_on) do set(value, 1) end
	end
	start_cold()
	start_msrp_year()
end
local function start_after_instruments()
	start_cold()
	start_msrp_year()
	set(brightness_19, 1)
	for _, v in ipairs(start_values) do set(v[1], v[2]) end
	set(cabin_diff_set, 0.59)
end

-- once, when the plane is loaded
local loaded = false
local function plane_load()
	set(map_fix, 0)
	set(map_weather, 0)
	set(map_ndb, 0)
	set(map_tcas, 0)
	set(mfd_left.off, 0)
	set(mfd_right.off, 0)
	-- both ВБЭ always load off, also with engines running
	set(vbe_1_on, 0)
	set(vbe_2_on, 0)
	if get(startup_running) > 0 then set(radar_on, 1) end
	loaded = true
end

local cockpit_before = -1
local radar_restart = 0 -- seconds left with the radar switched off
local map_timer = 0

local function cockpit_v1_logic(passed)
	-- coming from v2: radar off for a moment and on again, as done by hand
	if cockpit_before == 0 and get(radar_on) > 0 then
		set(radar_on, 0)
		radar_restart = 0.5
	end
	if radar_restart > 0 then
		radar_restart = radar_restart - passed
		if radar_restart <= 0 then set(radar_on, 1) end
	end
	mfd_lights(mfd_left, passed)
	mfd_lights(mfd_right, passed)
	set(radar_gain_r, get(radar_gain_l)) -- one GAIN knob for both sides
	set(radar_panel_lit, (get(radar_on) > 0 and get(bus36_left) > 0 and get(radar_fail) == 0) and 1 or 0)
	set(radar_mode, 1)
	set(uns2_on, get(kln_on))
	map_timer = map_timer - passed
	if map_timer <= 0 or cockpit_before ~= 1 then
		map_timer = 0.5
		xplane_maps_off()
	end
end

local function cockpit_v2_logic()
	set(mfd_left.power, 0)
	set(mfd_right.power, 0)
	set(ubs_power_l, 0)
	set(ubs_power_r, 0)
	radar_restart = 0
	if cockpit_before ~= 0 then
		mfd_dark(mfd_left)
		mfd_dark(mfd_right)
	end
end

-- 2027-01-02 (user): rain for the three radars (mfd640.lua, kontur.lua, radar/radar.lua). In many kinds of weather getWeatherAtLocation does not know where
-- the showers are (the same answer everywhere), so the amount of rain comes from X-Plane's own weather radar output (RADR, points around
-- the plane, over the network connection inside this computer). Where there is no point yet the old answer stays. Runs only while a radar needs it.
local rain_feed = { clock = 0, asked = -1000 }
do
	local F = rain_feed
	local POINTS = "60"   -- per frame
	local KEEP = 300      -- seconds a point is valid
	local REACH = 6       -- minutes of arc to the nearest known point
	local floor = math.floor
	local plane_lat = globalPropertyd("sim/flightmodel/position/latitude")
	local plane_lon = globalPropertyd("sim/flightmodel/position/longitude")
	local rain, seen, count = {}, {}, 0
	local ok, ffi = pcall(require, "ffi")
	local net, socket, address, packet, numbers, windows
	local sent, heard, next_note, notes, got = -1000, -1000, 0, 0, 0

	local function key(i, j) return (i + 5400) * 21600 + j % 21600 end -- minutes of latitude, longitude

	local function open()
		windows = ffi.os == "Windows"
		if windows then
			pcall(ffi.cdef, "uintptr_t socket(int, int, int);")
			pcall(ffi.cdef, "int sendto(uintptr_t, const char *, int, int, const void *, int);")
			pcall(ffi.cdef, "int recv(uintptr_t, char *, int, int);")
			pcall(ffi.cdef, "int ioctlsocket(uintptr_t, long, unsigned long *);")
			pcall(ffi.cdef, "int closesocket(uintptr_t);")
			net = ffi.load("ws2_32")
		else
			pcall(ffi.cdef, "int socket(int, int, int);")
			pcall(ffi.cdef, "ssize_t sendto(int, const void *, size_t, int, const void *, unsigned int);")
			pcall(ffi.cdef, "ssize_t recv(int, void *, size_t, int);")
			pcall(ffi.cdef, "int close(int);")
			net = ffi.C
		end
		local port = 49000
		local prefs = io.open(sasl.getXPlanePath() .. "/Output/preferences/X-Plane.prf", "r")
		if prefs then
			port = tonumber(string.match(prefs:read("*a"), "_rcv_port (%d+)")) or port
			prefs:close()
		end
		address = ffi.new("uint8_t[16]")
		if ffi.os == "OSX" then address[0], address[1] = 16, 2 else address[0] = 2 end
		address[2], address[3], address[4], address[7] = floor(port / 256), port % 256, 127, 1
		packet, numbers = ffi.new("char[256]"), ffi.new("float[6]")
		local s = net.socket(2, 2, windows and 17 or 0)
		if windows then
			if s == ffi.cast("uintptr_t", -1) then error("no socket") end
			net.ioctlsocket(s, ffi.cast("long", 0x8004667E), ffi.new("unsigned long[1]", 1)) -- do not wait for data
		elseif s < 0 then error("no socket") end
		socket = s
	end

	local function request(points)
		local text = "RADR\0" .. points .. string.rep("\0", 10 - #points)
		net.sendto(socket, text, #text, 0, address, 16)
		sent = F.clock
	end

	local function receive()
		local flags = windows and 0 or ffi.os == "OSX" and 0x80 or 0x40 -- do not wait for data
		for _ = 1, 500 do
			local n = tonumber(net.recv(socket, packet, 256, flags))
			if n < 0 then return end
			if n >= 29 and ffi.string(packet, 4) == "RADR" then
				ffi.copy(numbers, packet + 5, 24)
				local lon, lat, amount = numbers[0], numbers[1], numbers[5]
				if lat >= -90 and lat <= 90 and lon >= -180 and lon <= 180 and amount >= 0 and amount < 1000 then
					local k = key(floor(lat * 60 + 0.5), floor(lon * 60 + 0.5))
					if not seen[k] then count = count + 1 end
					rain[k], seen[k] = math.min(1, amount), F.clock
					heard, got = F.clock, got + 1
				end
			end
		end
	end

	local function forget() rain, seen, count = {}, {}, 0 end

	local function amount_at(lat, lon) -- the nearest known point, nil = none
		if count == 0 then return nil end
		local i, j, old = floor(lat * 60 + 0.5), floor(lon * 60 + 0.5), F.clock - KEEP
		for r = 0, REACH do
			local best, value = 1e9
			for di = -r, r do
				for dj = -r, r, (di == -r or di == r or r == 0) and 1 or 2 * r do
					local k = key(i + di, j + dj)
					local t = seen[k]
					if t and t > old and di * di + dj * dj < best then best, value = di * di + dj * dj, rain[k] end
				end
			end
			if value then return value end
		end
	end

	local function note() -- a few lines for Log.txt after the start
		if notes >= 10 or F.clock < next_note then return end
		next_note, notes = F.clock + 30, notes + 1
		local a, b, c, d, wet, most = 999, -999, 999, -999, 0, 0
		for k, v in pairs(rain) do
			local i, j = floor(k / 21600) - 5400, (k + 10800) % 21600 - 10800
			a, b, c, d = math.min(a, i / 60), math.max(b, i / 60), math.min(c, j / 60), math.max(d, j / 60)
			if v > 0.005 then wet = wet + 1 end
			if v > most then most = v end
		end
		print(string.format("RADAR RAIN: packets=%d points=%d with_rain=%d most=%.3f lat %.2f..%.2f lon %.2f..%.2f plane %.2f %.2f",
			got, count, wet, most, a, b, c, d, get(plane_lat), get(plane_lon)))
	end

	local function work()
		local wanted = F.clock - F.asked < 60 or get(cockpit_v1) > 0 and get(radar_panel_lit) > 0
		if not wanted then
			if F.running then request("0") F.running = false forget() end
			if socket then receive() forget() end
			return
		end
		if not socket then open() end
		if not F.running then F.running, next_note, heard = true, F.clock + 10, -1000 request(POINTS)
		elseif F.clock - heard > 10 and F.clock - sent > 10 then request(POINTS) end
		local lat, lon = get(plane_lat), get(plane_lon)
		if F.lat and (math.abs(lat - F.lat) > 0.5 or math.abs((lon - F.lon + 180) % 360 - 180) > 1) or count > 150000 then forget() end -- new place
		F.lat, F.lon = lat, lon
		receive()
		note()
	end

	local function stopped(why)
		F.broken = true
		forget()
		print("RADAR RAIN: not available, the radars use the old answer: " .. tostring(why))
	end

	function F.update(passed)
		F.clock = F.clock + passed
		if F.broken then return end
		local fine, why = pcall(work)
		if not fine then stopped(why) end
	end

	function F.close()
		if not socket then return end
		pcall(function()
			request("0")
			if windows then net.closesocket(socket) else net.close(socket) end
		end)
		socket = nil
	end

	if not ok then
		stopped(ffi)
	elseif sasl.weather and sasl.weather.getWeatherAtLocation then
		local old_answer = sasl.weather.getWeatherAtLocation
		sasl.weather.getWeatherAtLocation = function(lat, lon, altitude)
			F.asked = F.clock
			local w = old_answer(lat, lon, altitude)
			local amount = amount_at(lat, lon)
			if amount then
				if type(w) ~= "table" then w = {} end
				w.precipRate = amount
			end
			return w
		end
	end
end
function onModuleDone() rain_feed.close() end

function update()
	local first = not loaded
	if first then
		start_before_instruments()
		plane_load()
	end
	if get(groza_out) < 1 then set(groza_turn, 0) end -- pushed in: can not be turned
	set(hsi_source, 0) -- always NAV 1
	if get(cockpit_v1) > 0 then
		cockpit_v1_logic(get(frame_time))
		cockpit_before = 1
	else
		cockpit_v2_logic()
		cockpit_before = 0
	end
	-- 2026-12-27: Kontur chosen: mfd640.lua sees its power switched off, so the MFD screens are dark and not calculated.
	-- Its transponder / WX panel part goes on working. The overhead switches keep their position.
	local kontur = get(kontur_chosen) > 0
	local power_l, power_r = get(mfd_left.power), get(mfd_right.power)
	if kontur then
		set(mfd_left.power, 0)
		set(mfd_right.power, 0)
	end
	rain_feed.update(get(frame_period))
	updateAll(components)
	if kontur then
		set(mfd_left.power, power_l)
		set(mfd_right.power, power_r)
	end
	panel_power_and_lights()
	kurs_mp_test(kurs_mp[1])
	kurs_mp_test(kurs_mp[2])
	water()
	move_horizons(get(frame_time))
	caps_and_knobs()
	if first then start_after_instruments() end
end


components = {
	
--[[	
	test_hud {
	
		position = {1600, 0, 400, 400},
	
	},
--]]	
	vers {},
	
	sc_controls {}, -- управление через SmartCopilot
	
	achs1 {}, -- часы
	clock24 {}, -- часы на задней боковой панели
	mech_aneroid {}, -- мембранные приборы
	svs {}, -- система СВС
	termo {}, -- термометры
	uvid_15fk {}, -- футовый высотомер
	mach_meters {}, -- измерители числа М
	uap14 {}, -- указатель АУАСП
	eup53 {}, -- указатель поворота
	agr {}, -- резервный авиагоризонт
	pkp {}, -- левый авиагоризонт
	pkp { -- правый авиагоризонт
		pitch_corr_hdl = globalPropertyf("tu154b2/custom/gauges/ahz/pitch_corr_R"), -- коррекция тангажа на АГР + вправо
		pkp_on = globalPropertyi("tu154b2/custom/switchers/ovhd/pkp_right_on"), -- выключатель
		
		pkp_fail = globalPropertyi("tu154b2/custom/bkk/pkp_fail_right"), -- сигнал с БКК - отказ ПКП
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"), -- питание
		bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_right"), -- питание
		
		res_pitch = globalPropertyf("tu154b2/custom/gauges/ahz/pitch_R"), -- тангаж на АГР + нос вверх
		pitch_int = globalPropertyf("tu154b2/custom/gyro/ahz_pitch_int_R"), -- тангаж на АГР + вверх
		res_roll = globalPropertyf("tu154b2/custom/gauges/ahz/roll_R"), -- крен на АГР + в право
		res_roll_bkk = globalPropertyf("tu154b2/custom/bkk/pkp_roll_right"), -- крен для БКК + в право
		ahz_flag = globalPropertyf("tu154b2/custom/gauges/ahz/ahz_flag_R"), -- тангаж на АГР + нос вверх
		
		course_plank = globalPropertyf("tu154b2/custom/gauges/ahz/course_plank_R"), -- курсовая планка АГД КВС + в право
		gs_plank = globalPropertyf("tu154b2/custom/gauges/ahz/gs_plank_R"), -- глиссадная планка АГД КВС + вверх
		
		dir_roll = globalPropertyf("tu154b2/custom/gauges/ahz/dir_roll_R"), -- директор крена АГД КВС + в право
		dir_pitch = globalPropertyf("tu154b2/custom/gauges/ahz/dir_pitch_R"), -- директор тангажа на АГД КВС + вверх
		
		dir_roll_flag = globalPropertyf("tu154b2/custom/gauges/ahz/dir_roll_flag_R"), -- флаг отказа директора крена АГД КВС
		dir_pitch_flag = globalPropertyf("tu154b2/custom/gauges/ahz/dir_pitch_flag_R"), -- флаг отказа директора тангажа АГД КВС

		
		absu_pnp_mode = globalPropertyi("tu154b2/custom/absu/absu_pnp_mode_1"), -- режим индикации ПНП. 0 = off, 1 = НВУ, 2 = VOR1, 3 = VOR2, 4 = ПС
		absu_at_dif = globalPropertyf("tu154b2/custom/absu_at_dif_right"), -- разность скоростей для индикации на ПКП
		speed_plank = globalPropertyf("tu154b2/custom/gauges/ahz/speed_plank_R"), -- изменение скорости АГД 2П + вверх
		
		power_cc = globalPropertyf("tu154b2/custom/bkk/pkp_right_power_cc"), -- отребление тока ПКП
		fail = globalPropertyi("sim/operation/failures/rel_cop_ahz"),
		
	},
	mgv {}, -- контрольный авиагоризонт без вывода индикации
	bkk {}, -- блок контроля кренов БКК
	
	-- 2026-11-29: Universal MFD-640 screens of cockpit v1 (mfd640.lua); the Kontur nav_draw / radar_test are gone
	-- 2026-12-22 (user): drawn before the altimeters, so the captain MFD never covers them on the panel texture
	mfd640 {
		position = {0, 0, 2048, 2048},
	},
	
	-- electronic altimeter
	vbe_altimeter { -- левый электронный высотомер
		position = {733, 839, 424, 424},
	},
	
	-- electronic altimeter
	vbe_altimeter { -- правый электронный высотомер
		position = {1166, 839, 424, 424},
		gauge_num = 1,
		static_fail = globalPropertyi("sim/operation/failures/rel_static2"),
		pressure = globalPropertyf("tu154b2/custom/gauges/alt/vbe_press_right"),  -- pressure in hPa
		brt_knob = globalPropertyf("tu154b2/custom/gauges/alt/vbe_brt_right"),  -- brightness knob
		press_knob = globalPropertyi("tu154b2/custom/gauges/alt/vbe_press_knob_right"),  -- pressure knob
		fl_knob = globalPropertyi("tu154b2/custom/gauges/alt/vbe_fl_knob_right"),  -- flight level knob
		mode_button = globalPropertyi("tu154b2/custom/gauges/alt/vbe_mode_but_right"),  -- mode button
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"), -- напряжение сети 27
		bus115_volt = globalPropertyf("tu154b2/custom/elec/bus115_3_volt"), -- напряжение на сети 115в
		vbe_on = globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_2_on"),  -- power switcher
		vbe_mode = globalPropertyi("tu154b2/custom/gauges/alt/vbe_mode_right"),  -- meters/feet mode
		vbe_std = globalPropertyi("tu154b2/custom/gauges/alt/vbe_std_right"),  -- включение стандартного давления
		alt_mtr = globalPropertyf("tu154b2/custom/gauges/alt/vbe_alt_right"),  -- indicated altitude in meters
		vbe_flightlevel = globalPropertyf("tu154b2/custom/gauges/alt/vbe_flightlevel_right"),  -- эшелон
		fail = globalPropertyi("sim/operation/failures/rel_cop_alt"), -- 
	},
	
	rv5 {},
	
	rv5 {
		altitude = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot"),  -- altitude, measured by gauge
		dh_set = globalPropertyf("tu154b2/custom/gauges/alt/radioalt_dh_right"),  -- DH angle
		test_btn = globalPropertyf("tu154b2/custom/gauges/alt/radioalt_button_right"),  -- DH angle
		rv_on = globalPropertyf("tu154b2/custom/switchers/ovhd/rv5_2_on"),  -- switcher
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"),
		bus115_volt = globalPropertyf("tu154b2/custom/elec/bus115_3_volt"),
		rv_angle = globalPropertyf("tu154b2/custom/gauges/alt/radioalt_needle_right"),  -- RV needle
		rv_flag = globalPropertyi("tu154b2/custom/gauges/alt/radioalt_flag_right"),  -- RV flag
		rv_lamp = globalPropertyf("tu154b2/custom/lights/small/rv5_right_dh"),  -- RV lamp
		rv5_dh_signal = globalPropertyi("tu154b2/custom/misc/rv5_dh_signal_right"),
		rv_сс = globalPropertyf("tu154b2/custom/elec/rv5_right_cc"),  -- RV current
		rv5_alt = globalPropertyf("tu154b2/custom/misc/rv5_alt_right"),  -- высота на правом высотомере
		rv_fail = globalPropertyi("tu154b2/custom/failures/rv2_fail"),  -- fail
		light_lim = globalPropertyf("sim/custom/b2/rv5_2_lit_lim")
	},
	
	
	msrp_clock { -- часы МСРП
		position = {12, 762, 195, 84},
	},
	
	door_panel {}, -- индкаторы дверей и люков
	
	tcas {
		position = {0, 0, 2048, 2048},
	},

	taws {
		position = {1034, 1270, 666, 513},
	},

	-- 2026-12-27: Kontur screens of cockpit v1, only while the tablet has "Kontur + KLN"; after taws: drawn over its side view
	kontur {
		position = {0, 0, 2048, 2048},
	},

	tks {},
	
	pnp {}, -- ПНП КВС
	
	pnp { -- ПНП 2П
		gauge_num = 1, -- right
		course_ga = globalPropertyf("tu154b2/custom/tks/course_ga_2"), -- курс на ГА
		course_bgmk = globalPropertyf("tu154b2/custom/tks/course_bgmk_2"), -- курс на БГМК
		gyro_fail = globalPropertyi("tu154b2/custom/tks/fail_right"), -- флаг отказа
		
		obs = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_set_R"),  -- set the course
		obs_side = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_set_L"),  -- set the course
		
		-- controls
		pnp_mode = globalPropertyi("tu154b2/custom/switchers/ovhd/curs_pnp_mode_2"), -- режим курс ПНП. 0 - ГМК, 1 - ГПК
		pkp_obs_knob = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_knob_R"), -- ручка настройки курса

		-- results
		pkp_gyro_course = globalPropertyf("tu154b2/custom/gauges/compas/pkp_gyro_course_R"), -- курс гироскопа ПКП
		pkp_obs = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_R"), -- курс полета на ПКП
		pkp_helper_course = globalPropertyf("tu154b2/custom/gauges/compas/pkp_helper_course_R"), -- устанвока курса желтой стрелкой на ПКП
		pkp_slip_angle = globalPropertyf("tu154b2/custom/gauges/compas/pkp_slip_angle_R"), -- угол сноса на ПКП
		pkp_course_plank = globalPropertyf("tu154b2/custom/gauges/compas/pkp_course_plank_R"), -- курсовая планка ПКП КВС + отклонение планки вправо
		pkp_gs_plank = globalPropertyf("tu154b2/custom/gauges/compas/pkp_gs_plank_R"), -- глиссадная планка ПКП КВС + отклонение планки вверх
		pkp_gs_flag = globalPropertyi("tu154b2/custom/gauges/compas/pkp_gs_flag_R"), -- флаг отказа глиссадной планки
		pkp_course_flag = globalPropertyi("tu154b2/custom/gauges/compas/pkp_course_flag_R"), -- флаг отказа курсовой планки
		pkp_main_flag = globalPropertyi("tu154b2/custom/gauges/compas/pkp_main_flag_R"), -- флаг отказа курса
		pkp_obs_flag = globalPropertyi("tu154b2/custom/gauges/compas/pkp_obs_flag_R"), -- флаг отказа счетчика курса
		pkp_obs_one = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_one_R"), -- счетчик курса. единицы
		pkp_obs_ten = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_ten_R"), -- счетчик курса. десятки
		pkp_obs_hundr = globalPropertyf("tu154b2/custom/gauges/compas/pkp_obs_hundr_R"), -- счетчик курса. сотни		
		
		absu_pnp_mode = globalPropertyi("tu154b2/custom/absu/absu_pnp_mode_2"), -- режим индикации ПНП. 0 = off, 1 = НВУ, 2 = VOR1, 3 = VOR2, 4 = ПС
		absu_pnp_mode_2 = globalPropertyi("tu154b2/custom/absu/absu_pnp_mode_1"), -- режим индикации ПНП. 0 = off, 1 = НВУ, 2 = VOR1, 3 = VOR2, 4 = ПС
	
		pnp_sp_lamp = globalPropertyf("tu154b2/custom/lights/small/pnp_sp_right"), -- 
		pnp_vor_lamp = globalPropertyf("tu154b2/custom/lights/small/pnp_vor_right"), -- 
		pnp_nv_lamp = globalPropertyf("tu154b2/custom/lights/small/pnp_nv_right"), -- 
		
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_left"),
		bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_right"),
		fail_ga = globalPropertyf("sim/operation/failures/rel_cop_dgy"),
		tks_on = globalPropertyi("tu154b2/custom/switchers/ovhd/tks_on_2"), 
	
	}, 
	
	rmi {}, -- radiocompas Cpt
	
	rmi {
	
		-- sources
		course_bgmk = globalPropertyf("tu154b2/custom/tks/course_bgmk_1"), -- курс на БГМК
		-- power
		bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_pts250_2"), -- напряжение сети 36в
		-- results
		radiocomp_scale = globalPropertyf("tu154b2/custom/gauges/compas/radiocomp_scale_right"), -- шкала курса на радиокомпасе
		bearing_1 = globalPropertyf("tu154b2/custom/gauges/compas/bearing_1_right"), -- стрелка направления 1 радиокомпаса
		bearing_2 = globalPropertyf("tu154b2/custom/gauges/compas/bearing_2_right"), -- стрелка направления 2 радиокомпаса
		source_1_switch = globalPropertyi("tu154b2/custom/gauges/compas/source_1_switch_right"), -- переключатель стрелки 1 радиокомпаса. 0 - пусто, 1 - АРК1, 2 - АРК2, 3 - VOR1, 4 - VOR2, 5 - РСБН
		source_2_switch = globalPropertyi("tu154b2/custom/gauges/compas/source_2_switch_right"), -- переключатель стрелки 2 радиокомпаса
	
	},
	
	diss {}, -- dopler's system
	
	usvp {}, -- true and ground speed
	
	rsbn {}, -- short range radio navigation system
	
	radio { -- radio panel
		position = {0, 0, 2048, 2048},
	
	},
	
	nvu {}, -- navigation calculator
	
	absu {}, -- autopilot
	
	misc_lamps {}, -- various lamps
	
	radar {
		position = {0, 0, 2048, 2048},
	},

	radar_v1 {},
	
	vent {},
	
	water_panel {},
	
	gns430 {},
	
	-- --ins_test {},
	
	misc_fails {},
	
}