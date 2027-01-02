-- Kontur MFI (cockpit v1): the option instead of the Universal MFD-640, chosen on the tablet: MAIN, Navigation, "Kontur + KLN".
-- 2026-12-27: made again in SASL Lua. The pages are the old Kontur pages (pictures in cockpit_3d/generic/KONTUR and TYPE).
-- The radar is controlled from the WX panel; the РРУ knob of the Kontur is a second GAIN knob.
-- Coordinates: "window" = the old Kontur page, 486.5 x 378.3, zero = lower left corner of the screen.

size = {2048, 2048}

local K = "tu154m/custom/mfd/"
local B = "tu154b2/custom/"
local VW, VH = 486.5, 378.3              -- window
local RW, RH = 670.1, 516.1              -- the same on the panel texture
local SX, SY = RW / VW, RH / VH
local CX, CY = 245.5, 33.3               -- the plane symbol in the window; TCAS page: 130 higher
local TCAS_UP = 130
local PX_RANGE = 678                     -- window pixels = range in NM

local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local sin, cos, rad, deg, sqrt = math.sin, math.cos, math.rad, math.deg, math.sqrt
local gl = sasl.gl

local function clamp(v, a, b) return v < a and a or v > b and b or v end

-- ===== values =====
local function num(name) return globalProperty(name) end
local chosen = globalPropertyi(K .. "kontur")
local cockpit_v1 = globalPropertyi(B .. "b2/kontur_on")
local frame_time = globalPropertyf(B .. "time/frame_time")
local dist_mode = globalPropertyf(K .. "dist_mode_l")      -- 1 = nautical miles
local dist_mode_r = globalPropertyf(K .. "dist_mode_r")
local radar_lit = globalPropertyf(K .. "weather_lit")      -- radar on, with power, not failed
local radar_mode = globalPropertyf(K .. "weather_mode")    -- WX panel: 0 TEST, 1 WX, 2 WX/TURB, 3 MAP
local radar_gain = globalPropertyf(K .. "rru_l")
local radar_tilt = globalPropertyf("sim/cockpit2/EFIS/EFIS_weather_tilt") -- 2027-01-02: angle used by the radar (TILT knob, or the real antenna angle in auto), set by radar_v1.lua
local radar_auto = num("sim/cockpit2/EFIS/EFIS_weather_auto_tilt")
local nav_select = globalPropertyi(B .. "switchers/nav_select") -- 0 = UNS, 1 = KLN

local plane_lat = globalProperty("sim/flightmodel/position/latitude")
local plane_lon = globalProperty("sim/flightmodel/position/longitude")
local plane_elev = globalProperty("sim/flightmodel/position/elevation")
local local_x = globalProperty("sim/flightmodel/position/local_x")
local local_y = globalProperty("sim/flightmodel/position/local_y")
local local_z = globalProperty("sim/flightmodel/position/local_z")
local true_hdg = globalPropertyf("sim/flightmodel2/position/true_psi")
local mag_hdg = globalPropertyf("sim/flightmodel2/position/mag_psi")
local ground_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local above_ground = globalPropertyf("sim/flightmodel/position/y_agl") -- metres
local true_speed = globalPropertyf("sim/flightmodel/position/true_airspeed")
local run_time = globalPropertyf("sim/time/total_running_time_sec")
local gmk_course = globalPropertyf(B .. "tks/kln_psi")
local slip_angle = globalPropertyf(B .. "nvu/diss_slip_angle")
local radio_alt = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
local gps_dist = globalPropertyf("sim/cockpit2/radios/indicators/gps_dme_distance_nm")
local gps_time = globalPropertyf("sim/cockpit2/radios/indicators/gps_dme_time_min")
local gps_bearing = globalPropertyf("sim/cockpit2/radios/indicators/gps_bearing_deg_mag")
local gps_course = globalPropertyf("sim/cockpit/radios/gps_course_degtm")
local gps_id = globalPropertys("sim/cockpit2/radios/indicators/gps_nav_id")
local utc_h = globalPropertyi("sim/cockpit2/clock_timer/zulu_time_hours")
local utc_m = globalPropertyi("sim/cockpit2/clock_timer/zulu_time_minutes")
local transponder = globalPropertyf("sim/cockpit/radios/transponder_mode")
local taws_message = globalPropertyi(B .. "taws/taws_message")
local taws_ready = globalPropertyi(B .. "taws/disp_rdy")
local taws_mode = globalPropertyi(B .. "taws/mode_set")
local traffic_det = globalPropertyi(B .. "tcas/traffic_det")
local tcas_screen = globalPropertyi(B .. "tcas/screen_mode")
local tcas_power = globalPropertyf("tu154m/custom/tcas2000/tcas_pwr")
local ils = {}
for i = 1, 2 do
	local r = B .. "radio/nav" .. i
	ils[i] = { cs = num(r .. "_cs"), gs = num(r .. "_gs"), cs_flag = num(r .. "_cs_flag"), gs_flag = num(r .. "_gs_flag") }
end

-- made by other plugins or later: looked up when first needed
local late_tab = {}
local function late(name, kind)
	local t = late_tab[name]
	if t == nil or (t == false and math.random() < 0.02) then
		local ok, p = pcall(kind or globalProperty, name)
		t = ok and p or false
		late_tab[name] = t
	end
	if not t then return nil end
	local ok, v = pcall(get, t)
	return ok and v or nil
end

-- read only for the pages, 10 times a second: { name in the page table, dataref left, dataref right }
local shown_values = {
	{ "tcas_pwr", "tu154m/custom/tcas2000/tcas_pwr" }, { "tcas_mode_set", B .. "tcas/mode_set" }, { "level_mode", B .. "tcas/level_mode" },
	{ "taws_mode_set", B .. "taws/mode_set" }, { "disp_rdy", B .. "taws/disp_rdy" },
	{ "elev_1000", B .. "taws/elev_1000_l", B .. "taws/elev_1000_r" }, { "elev_100", B .. "taws/elev_100_l", B .. "taws/elev_100_r" },
	{ "ahz_flag_L", B .. "gauges/ahz/ahz_flag_L", B .. "gauges/ahz/ahz_flag_R" }, { "ubs", "tu154m/custom/ubs/left_power", "tu154m/custom/ubs/right_power" },
	{ "uns_on", "tu154m/custom/uns1_on", "tu154m/custom/uns2_on" }, { "fail_left", B .. "tks/fail_left" },
	{ "taws_message", B .. "taws/taws_message" }, { "tcas_screen_mode", B .. "tcas/screen_mode" },
	{ "altitude", B .. "svs/altitude" }, { "ground_track_mag_pilot", "sim/cockpit2/gauges/indicators/ground_track_mag_pilot" },
	{ "zulu_time_hours", "sim/cockpit2/clock_timer/zulu_time_hours" }, { "zulu_time_minutes", "sim/cockpit2/clock_timer/zulu_time_minutes" },
	{ "zulu_time_seconds", "sim/cockpit2/clock_timer/zulu_time_seconds" }, { "fms_distance_to_tod_pilot", "sim/cockpit2/radios/indicators/fms_distance_to_tod_pilot" },
	{ "onground_any", "sim/flightmodel/failures/onground_any" }, { "flap_handle_deploy_ratio", "sim/flightmodel2/controls/flap_handle_deploy_ratio" },
	{ "hobbs_time_hours", "sim/cockpit2/clock_timer/hobbs_time_hours" },
	{ "rv_on", B .. "switchers/ovhd/rv5_1_on", B .. "switchers/ovhd/rv5_2_on" }, { "vbe_on", B .. "switchers/ovhd/vbe_1_on", B .. "switchers/ovhd/vbe_2_on" },
	{ "vbe_alt", B .. "gauges/alt/vbe_msl", B .. "gauges/alt/vbe_alt_right" }, { "var_on", B .. "switchers/ovhd/var_left", B .. "switchers/ovhd/var_right" },
	{ "vvi_left", B .. "tcas/vvi_left" }, { "svs_on", B .. "switchers/ovhd/svs_on" }, { "outside_air_temp_deg", "sim/cockpit2/temperature/outside_air_temp_deg" },
	{ "machno", B .. "svs/machno" }, { "phase", B .. "taws/phase" }, { "gears_green_front", B .. "lights/gears_green_front" },
	{ "vbe_press_left", B .. "gauges/alt/vbe_press_left" },
}
for _, v in ipairs(shown_values) do
	v.left = num(v[2])
	v.right = v[3] and num(v[3]) or v.left
end
local icao = globalPropertys("sim/aircraft/view/acf_ICAO")

-- ===== the two units =====
local TEST_END = 17 -- seconds of the start test; after it any key opens the unit
local function new_unit(side, y0, glow, bright)
	local s = string.sub(side, 1, 1)
	return {
		side = side, x0 = 1030.6, y0 = y0,
		lamp = globalPropertyf(K .. "light/" .. side .. "_power"),       -- main_panel.lua: overhead switch on and power there
		key_lights = globalPropertyf(K .. "button_lights_" .. s),
		glow = globalProperty(glow),
		bright = globalPropertyf(K .. bright),
		knob_value = globalPropertyf(K .. "info_knob1_" .. s),
		knob_line = globalPropertyf(K .. "info_knob2_" .. s),
		xp_low = globalProperty("sim/cockpit2/EFIS/EFIS_terrain_altitudes[" .. (side == "left" and 0 or 2) .. "]"),
		xp_high = globalProperty("sim/cockpit2/EFIS/EFIS_terrain_altitudes[" .. (side == "left" and 1 or 3) .. "]"),
		taws_out = globalPropertyf(K .. side .. "_taws"),                 -- for the СРПБЗ files
		range_out = globalPropertyi(K .. "range_" .. s),                  -- for the TAWS side view
		off = false, testing = true, test_time = 0,
		on = 0, test = 0, wx = 0, wx_aux = 0, tcas = 0, tcas_aux = 0, taws = 0, nav = 0, menu = 0, info = 0, time_mode = 0,
		rng_tcas = 2, rng_taws = 2, range = 3, lights = 0.6, held = 0,
		V = {}, list = {}, eval_time = 0,
		terr = { row = 0, hi = -1e9, lo = 1e9, max = 0, min = 0, sig = "" },
	}
end
local units = {
	new_unit("left", 1267.5, "sim/cockpit2/switches/instrument_brightness_ratio[14]", "kntr_1_brt_sw"),
	new_unit("right", 2041.5, "sim/cockpit2/switches/instrument_brightness_ratio[15]", "kntr_2_brt_sw"),
}
local rng_wx = 3 -- one radar: the same range on both units
-- 2027-01-02 (user): modes as in the manual of the real Kontur-10Ц (АВ1.000.179-51РЭ, 3.1.1.4 - 3.1.1.6), one radar for both units:
-- ГОТОВ -> КОНТРОЛЬ -> МЕТЕО -> ЗЕМЛЯ -> МЕТЕО ... with the lower right key, held 4 s = ГОТОВ. The MODE knob of the radar panel
-- does the same when it is turned; what was used last counts.
local READY, TEST, WEATHER, GROUND_MAP = 0, 1, 2, 3
local radar = { state = READY, time = 0, knob = nil }
local radar_out = globalPropertyi(B .. "radar/mode_set")   -- for radar_v1.lua: 2 ready, 1 test, 3 weather, 4 ground
local function radar_set(state) radar.state, radar.time = state, 0 end
local working = false

local function pages_off(u)
	u.nav, u.tcas, u.tcas_aux, u.taws, u.wx, u.wx_aux, u.menu, u.info = 0, 0, 0, 0, 0, 0, 0, 0
end
local function unit_off(u)
	u.off, u.testing, u.test_time, u.test, u.on = true, false, 0, 0, 0
	pages_off(u)
end
local function unit_start(u)
	u.off, u.testing, u.test_time, u.test, u.on = false, true, 0, 0, 0
	u.rng_tcas, u.rng_taws, u.lights = 2, 2, 0.6
	pages_off(u)
end

-- ===== keys =====
local function open_page(u, page)
	u.tcas, u.tcas_aux, u.wx, u.wx_aux, u.taws = 0, 0, 0, 0, 0
	u[page] = 1
end
local function change_range(u, by)
	if u.info > 0 then u.info = by < 0 and 1 or 2 return end
	if u.wx > 0 then rng_wx = clamp(rng_wx + by, 1, 5)
	elseif u.taws > 0 then if get(taws_ready) == 1 then u.rng_taws = clamp(u.rng_taws + by, 1, 7) end
	elseif u.tcas > 0 then u.rng_tcas = clamp(u.rng_tcas + by, 1, 4) end
end
local keys = {
	rls = function(u) if u.info < 1 and u.wx < 1 then open_page(u, "wx") end end,
	tcas = function(u) if u.info < 1 and u.tcas < 1 then open_page(u, "tcas") end end,
	taws = function(u) if u.info < 1 and u.taws < 1 then open_page(u, "taws") end end,
	nav = function(u) u.nav = (u.nav < 1 and (u.tcas > 0 or u.taws > 0 or u.wx > 0)) and 1 or 0 end,
	zoomin = function(u) change_range(u, -1) end,
	zoomout = function(u) change_range(u, 1) end,
	btn1 = function(u) -- ВВОД in the menu
		if u.menu == 2 then set(dist_mode, get(dist_mode) < 1 and 1 or 0)
		elseif u.menu == 3 then u.time_mode = 1 - u.time_mode end
	end,
	btn2 = function(u)
		if u.info > 0 then
			if (u.V.ubs or 0) > 0 then u.info = 3 end
		elseif u.wx > 0 and get(tcas_power) > 0 then u.tcas_aux = 1 - u.tcas_aux end
	end,
	btn3 = function(u)
		if u.info > 0 then u.info, u.nav, u.wx, u.taws = 0, 0, 0, 0
		elseif u.tcas > 0 then u.wx_aux = (u.wx_aux == 0 and get(radar_lit) == 1) and 1 or 0
		elseif u.taws > 0 then u.taws = (u.taws == 1 and get(taws_ready) == 1) and 2 or 1
		elseif u.wx > 0 and u.menu < 1 and get(radar_lit) == 1 then radar_set(radar.state == GROUND_MAP and WEATHER or radar.state + 1) end
	end,
	info = function(u) if u.menu > 0 then u.menu = 0 end end,
}
local function key_command(u, name)
	local s = string.sub(u.side, 1, 1)
	local command = sasl.findCommand("kontur/" .. name .. "_btn_" .. s)
	if not command then return end
	sasl.registerCommandHandler(command, 0, function(phase)
		if not working then return 0 end
		local powered = u.powered
		if phase == SASL_COMMAND_BEGIN then
			u.held = 0
			if not powered then return 0 end
			if name == "onoff" then
				if u.off then unit_start(u) else unit_off(u) end
				return 0
			end
			if u.off then return 0 end
			u.eval_time = 0
			if u.on > 0 then keys[name](u)
			elseif u.testing and u.test_time > TEST_END then -- end of the start test
				u.testing, u.test, u.on = false, 0, 1
				pages_off(u)
				if name == "rls" then u.wx = 1 elseif name == "tcas" then u.tcas = 1 elseif name == "taws" then u.taws = 1 end
			end
		elseif phase == SASL_COMMAND_CONTINUE and name == "btn3" and u.on > 0 then -- held 4 s on the radar page: ГОТОВ
			local before = u.held
			u.held = u.held + get(frame_time)
			if before <= 4 and u.held > 4 and u.wx > 0 and u.info < 1 and u.menu < 1 then radar_set(READY) u.eval_time = 0 end
		elseif phase == SASL_COMMAND_CONTINUE and name == "info" and u.on > 0 then -- the right knob held: menu, then information
			local before = u.held
			u.held = u.held + get(frame_time)
			if before <= 3 and u.held > 3 then u.menu, u.info = 1, 0 end
			if before <= 5 and u.held > 5 then u.menu, u.info = 0, 1 end
			u.eval_time = 0
		end
		return 0
	end)
end
for _, u in ipairs(units) do
	for _, name in ipairs({ "onoff", "rls", "nav", "tcas", "taws", "zoomin", "zoomout", "btn1", "btn2", "btn3", "info" }) do key_command(u, name) end
end

-- right knobs: 10 = one step
local function knob_steps(u, field, value)
	local old = u[field] or value
	local by = 0
	if value - old > 9.9 then by = 1 elseif old - value > 9.9 then by = -1 end
	if by ~= 0 or not u[field] then u[field] = value end
	return by
end
local function menu_knobs(u)
	local line, value = knob_steps(u, "line_last", get(u.knob_line)), knob_steps(u, "value_last", get(u.knob_value))
	if u.menu < 1 then return end
	local last = u.nav > 0 and 3 or 2
	if line ~= 0 then u.menu = clamp(u.menu + line, 1, last) end
	if u.menu > last then u.menu = last end
	if u.menu == 1 and value ~= 0 then u.lights = clamp(u.lights + 0.1 * value, 0, 1) end
end

-- ===== geometry =====
local function heading_between(la1, lo1, la2, lo2)
	local a, b, c, d = rad(la1), rad(lo1), rad(la2), rad(lo2)
	return deg(math.atan2(sin(d - b) * cos(c), cos(a) * sin(c) - sin(a) * cos(c) * cos(d - b)))
end
local function distance_between(la1, lo1, la2, lo2) -- NM
	local a, b, c, d = rad(la1), rad(lo1), rad(la2), rad(lo2)
	local s1, s2 = sin((c - a) / 2), sin((d - b) / 2)
	return 2 * math.asin(min(1, sqrt(s1 * s1 + cos(a) * cos(c) * s2 * s2))) * 3440.065
end
local RANGES = { 10, 20, 40, 100, 200, 320, 640 }
local function range_nm(r) return (RANGES[r] or 40) * (1 - 0.073 * get(dist_mode)) * 1.1 end

-- ===== route: UNS (X-Plane FMS) or KLN 90B, as the MFD-640 =====
local route = { n = 0, act = 0, x = {}, y = {}, lat = {}, lon = {}, ok = {}, id = {}, hold_n = 0, hx = {}, hy = {}, tod = false, kln = false }
local ac = { lat = 0, lon = 0, elev = 0, hdg = 0, x = 0, y = 0, z = 0 }
local function to_screen(lat, lon) -- NM, heading up
	local d = distance_between(ac.lat, ac.lon, lat, lon)
	local b = rad(heading_between(ac.lat, ac.lon, lat, lon) - ac.hdg)
	return d * sin(b), d * cos(b)
end
local function add_point(id, lat, lon)
	local n = route.n + 1
	route.n = n
	route.id[n] = id or ""
	route.lat[n], route.lon[n] = lat or 0, lon or 0
	route.ok[n] = lat ~= nil and lon ~= nil and not (lat == 0 and lon == 0)
end
local function read_uns()
	local n = sasl.countFMSEntries() or 0
	local base = 0
	if n > 0 then
		local _, _, _, _, la, lo = sasl.getFMSEntryInfo(0)
		if la == nil or (la == 0 and lo == 0) then
			local _, _, _, _, ln, lm = sasl.getFMSEntryInfo(n)
			if ln and lm and not (ln == 0 and lm == 0) then base = 1 end
		end
	end
	local ok, active = pcall(sasl.getDestinationFMSEntry)
	for i = 1, n do
		local _, name, _, _, la, lo = sasl.getFMSEntryInfo(i - 1 + base)
		add_point(name, la, lo)
		if ok and active == i - 1 + base then route.act = i end
	end
end
local function read_kln()
	local n = late(B .. "kln90/fpl_n", globalPropertyi) or 0
	local lat, lon = late(B .. "kln90/fpl_lat", globalPropertyfa), late(B .. "kln90/fpl_lon", globalPropertyfa)
	if n < 2 or not lat or not lon then return end
	local ids = {}
	for id in string.gmatch((late(B .. "kln90/fpl_ids", globalPropertys) or "") .. "|", "([^|]*)|") do ids[#ids + 1] = id end
	for i = 1, n do add_point(ids[i], lat[i], lon[i]) end
	route.act = 2
end
local function find_hold() -- UNS: the same fix twice in the plan
	local r = route
	for i = 2, r.n do
		if r.ok[i] and r.ok[i - 1] and r.id[i] == r.id[i - 1] and abs(r.lat[i] - r.lat[i - 1]) < 0.0005 and abs(r.lon[i] - r.lon[i - 1]) < 0.0005 then
			local h = { lat = r.lat[i], lon = r.lon[i], turn = 1, time = 1, dist = 0 }
			if r.ok[i - 2] then h.inbound = heading_between(r.lat[i - 2], r.lon[i - 2], h.lat, h.lon) end
			local U = B .. "uns/hold_"
			if late(U .. "set") == 1 and abs((late(U .. "lat") or 0) - h.lat) < 0.001 and abs((late(U .. "lon") or 0) - h.lon) < 0.001 then
				h.inbound = (late(U .. "inbd") or 0) - (get(mag_hdg) - ac.hdg)
				h.turn = late(U .. "turn") == -1 and -1 or 1
				h.time, h.dist = late(U .. "time") or 1, late(U .. "dist") or 0
			end
			return h.inbound and h or nil
		end
	end
end
local function hold_line()
	route.hold_n = 0
	local h = route.hold
	if not h then return end
	local tas = max(get(true_speed), 60) * 1.943844
	local R = (tas * 0.514444) ^ 2 / (9.81 * math.tan(rad(25))) / 1852
	local L = h.dist > 0 and h.dist or tas * (h.time > 0 and h.time or 1) / 60
	local fx, fy = to_screen(h.lat, h.lon)
	local a = rad(h.inbound - ac.hdg)
	local ux, uy = sin(a), cos(a)
	local sx, sy = uy * h.turn, -ux * h.turn
	local n = 0
	local function add(x, y) n = n + 1 route.hx[n], route.hy[n] = x, y end
	local function arc(cx, cy, px, py)
		local a0 = math.atan2(py - cy, px - cx)
		for k = 1, 16 do
			local q = a0 - h.turn * math.pi * k / 16
			add(cx + R * cos(q), cy + R * sin(q))
		end
	end
	local ax, ay = fx - L * ux, fy - L * uy
	add(ax, ay) add(fx, fy)
	arc(fx + R * sx, fy + R * sy, fx, fy)
	local bx, by = route.hx[n], route.hy[n]
	add(bx - L * ux, by - L * uy)
	arc(ax + R * sx, ay + R * sy, bx - L * ux, by - L * uy)
	route.hold_n = n
end
local route_time = 0
local function route_update(passed)
	route_time = route_time - passed
	if route_time <= 0 then
		route_time = 1
		route.n, route.act, route.hold, route.tod_lat = 0, 0, nil, nil
		route.kln = get(nav_select) == 1
		if route.kln then
			read_kln()
		else
			read_uns()
			route.hold = find_hold()
			if late(B .. "uns/tod_show") == 1 then
				local la, lo = late(B .. "uns/tod_lat") or 0, late(B .. "uns/tod_lon") or 0
				if la ~= 0 or lo ~= 0 then route.tod_lat, route.tod_lon = la, lo end
			end
		end
	end
	for i = 1, route.n do
		if route.ok[i] then route.x[i], route.y[i] = to_screen(route.lat[i], route.lon[i]) end
	end
	hold_line()
	if route.tod_lat then route.tx, route.ty = to_screen(route.tod_lat, route.tod_lon) end
end

-- ===== values of the pages =====
local function degrees_text(value, plus, minus, width)
	local v = abs(value)
	local d = floor(v)
	local m = floor((v - d) * 60)
	local s = floor(((v - d) * 60 - m) * 60 + 0.5)
	if s > 59 then s = 59 end
	return (value > 0 and plus or minus) .. string.format("%" .. width .. "s", (width == "3" and d < 100) and "0" .. d or tostring(d)) .. "," .. m .. "." .. s
end
local common = {}
local slow_time, rv_last, rv_time = 0, 0, 0
local function split_minutes(m)
	if m ~= m or m < 0 or m > 9999 then return nil end
	m = floor(m)
	return floor(m / 60), m % 60
end
local NODATA = { -- "НЕТ СВЧ / РЛС / TCAS / TAWS / НАВ" box: picture number for the missing signals
	["11111"] = 15, ["11110"] = 1, ["10110"] = 2, ["11100"] = 3, ["01110"] = 4, ["10100"] = 5, ["10010"] = 6, ["11000"] = 7, ["01010"] = 8, ["01100"] = 9,
	["00110"] = 10, ["10000"] = 11, ["01000"] = 12, ["00100"] = 13, ["00010"] = 14, ["10110+"] = 16, ["10111"] = 16, ["11101"] = 17, ["01111"] = 18, ["10101"] = 19,
	["10011"] = 20, ["11001"] = 21, ["01011"] = 22, ["01101"] = 23, ["00111"] = 24, ["10001"] = 25, ["01001"] = 26, ["00101"] = 27, ["00011"] = 28,
	["11010"] = 8, ["11011"] = 22,
}
local function common_values()
	local c = common
	c.dist_mode = get(dist_mode)
	set(dist_mode_r, c.dist_mode)
	c.wx_side = 0
	c.weather_lit = get(radar_lit)
	c.weather_sys = c.weather_lit
	c.wx_test_run = radar.state == TEST and 1 or 0
	c.EFIS_weather_mode = c.weather_lit < 1 and 0 or radar.state == GROUND_MAP and 4 or radar.state == WEATHER and 2 or 0
	c.EFIS_weather_auto_tilt = (radar.state >= WEATHER and get(radar_auto) > 0) and 1 or 0
	c.EFIS_weather_tilt_antenna = radar.state == TEST and 15 or get(radar_tilt) -- the antenna goes to +15 for the test
	c.EFIS_weather_gain = get(radar_gain) * 2
	c.course_gmk = get(gmk_course) % 360
	c.course_fpu = (get(gmk_course) + get(slip_angle)) % 360
	c.latitude = degrees_text(ac.lat, "N ", "S ", "2")
	c.longitude = degrees_text(ac.lon, "E", "W", "3")
	local gs = get(ground_speed)
	c.gs_kmh, c.gs_kts = gs * 3.6, gs * 1.94384
	c.acf_ICAO = get(icao)
	c.RXP = 0
	-- active waypoint
	local dist, minutes, dtk, id, xtk = get(gps_dist), get(gps_time), get(gps_course), get(gps_id), nil
	if route.kln then
		id, dist, minutes, dtk = "", 0, 1e9, 0
		if route.n >= 2 and route.ok[1] and route.ok[2] then
			local to = heading_between(ac.lat, ac.lon, route.lat[2], route.lon[2])
			local track = heading_between(route.lat[1], route.lon[1], route.lat[2], route.lon[2])
			id = route.id[2]
			dist = distance_between(ac.lat, ac.lon, route.lat[2], route.lon[2])
			minutes = gs > 5 and dist / (gs * 1.94384) * 60 or 1e9
			dtk = track + get(mag_hdg) - ac.hdg
			xtk = dist * sin(rad(track - to))
		end
	else
		local rel = (dtk - get(gps_bearing) + 540) % 360 - 180
		xtk = dist * sin(rad(rel))
	end
	c.gps_nav_id = id or ""
	c.gps_course_degtm = dtk % 360
	c.gps_dme_distance_nm = dist
	c.gps_dme_km = min(dist * 1.852, 999.9)
	c.zbok_nm = clamp(xtk or 0, -999, 999)
	c.zbok = clamp((xtk or 0) * 1.852, -999, 999)
	local h, m = split_minutes(minutes)
	c.gps_dme_hours, c.gps_dme_min = h or 0, m or 0
	c.gps_dme_hours_eta, c.gps_dme_min_eta = 0, 0
	if h then
		local eta = get(utc_h) * 60 + get(utc_m) + floor(minutes)
		c.gps_dme_hours_eta, c.gps_dme_min_eta = floor(eta / 60) % 24, eta % 60
	end
	-- ILS deviation
	c.crs_fl, c.crs_diff, c.gs_fl, c.gs_diff = 0, 0, 0, 0
	for i = 2, 1, -1 do
		if get(ils[i].cs_flag) < 1 then c.crs_fl, c.crs_diff = 1, get(ils[i].cs) * 5 end
		if get(ils[i].gs_flag) < 1 then c.gs_fl, c.gs_diff = 1, get(ils[i].gs) * 5 end
	end
	-- radio altitude and its rate
	local rv, now = get(radio_alt) * 0.3048, get(run_time)
	c.radioalt = min(rv, 780)
	if rv >= 780 or rv <= 5 then c.vvi_rv = 0 rv_time = 0
	elseif rv_time == 0 or now - rv_time > 5 then rv_last, rv_time = rv, now
	elseif now - rv_time > 0.5 then
		c.vvi_rv = (rv - rv_last) / (now - rv_time)
		rv_last, rv_time = rv, now
	end
	c.sin_wave_2 = sin(now * math.pi)
	local mode_t = get(taws_mode)
	c.no_radar = (c.EFIS_weather_mode < 2 and c.wx_test_run < 1 and "1" or "0") .. (c.weather_lit > 0 and "0" or "1")
		.. (get(tcas_screen) == 100 and "1" or "0") .. ((mode_t == 0 or mode_t == 4) and "1" or "0")
end
local function unit_values(u)
	local V = u.V
	for k, v in pairs(common) do V[k] = v end
	for _, v in ipairs(shown_values) do V[v[1]] = get(v[u.side]) or 0 end
	V.on, V.test, V.wx, V.wx_aux, V.tcas, V.tcas_aux, V.taws, V.nav = u.on, u.test, u.wx, u.wx_aux, u.tcas, u.tcas_aux, u.taws, u.nav
	V.nav_menu, V.info_page, V.gps_time_mod, V.button_lights, V.range = u.menu, u.info, u.time_mode, u.lights, u.range
	V.EFIS_map_submode = u.tcas > 0 and 5 or 1
	-- 2027-01-02 (user): TRAFFIC ALERT as the B donor: TCAS on this screen and working
	local tm = V.tcas_mode_set
	V.traffic_det = (u.tcas + u.tcas_aux > 0 and (tm > 2 or tm == -1)) and get(traffic_det) or 0
	V.nodata = NODATA[V.no_radar .. (V.uns_on < 1 and "1" or "0")] or 0
	if u.taws == 1 then
		-- 2026-12-27 (user): as the B donor, X-Plane's own numbers (feet); without them the hills drawn on the map
		local xp_lo, xp_hi = get(u.xp_low) or 0, get(u.xp_high) or 0
		local hi, lo = u.terr.max * 3.28084, u.terr.min * 3.28084
		if xp_hi > 0 and xp_lo <= xp_hi then hi, lo = xp_hi, xp_lo end
		local unit = V.dist_mode == 1 and 1 or 0.3048
		hi, lo = max(0, hi) * unit, max(0, lo) * unit
		V.max_1000, V.max = floor(hi / 1000), floor(hi % 1000 / 5) * 5
		V.min_1000, V.min = floor(lo / 1000), floor(lo % 1000 / 5) * 5
	elseif u.taws == 2 then
		local s = string.sub(u.side, 1, 1)
		V.max_1000, V.max = late(B .. "taws/max_" .. s .. "_1000") or 0, late(B .. "taws/max_" .. s) or 0
		V.min_1000, V.min = late(B .. "taws/min_" .. s .. "_1000") or 0, late(B .. "taws/min_" .. s) or 0
	end
end

-- ===== pictures: loaded when first shown =====
local PICTURES = sasl.getAircraftPath() .. "/cockpit_3d/generic/"
local loaded = {}
local function picture(name, x, y, w, h)
	local key = x and name .. "," .. x .. "," .. y .. "," .. w .. "," .. h or name
	local p = loaded[key]
	if p == nil then
		local file = PICTURES .. name .. ".png"
		if x then p = loadImage(file, x, y, w, h) else p = loadImage(file) end
		loaded[key] = p or false
	end
	return p
end
local DIGITS = {}
for i, c in ipairs({ "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", ".", " ", "-" }) do DIGITS[c] = i - 1 end
DIGITS.z = 14 -- leading zero
local LETTERS = {}
do
	local i = 0
	for c in string.gmatch(" 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ%()-_+=|:<.>'/,", ".") do LETTERS[c] = i i = i + 1 end -- "," is the degree sign
end
local LETTER = 1100 / 53
local function key_frames(v, kf)
	if v <= kf[1][1] then return kf[1][2] end
	for i = 2, #kf do
		local a, b = kf[i - 1], kf[i]
		if v <= b[1] then return a[2] + (b[2] - a[2]) * (v - a[1]) / (b[1] - a[1]) end
	end
	return kf[#kf][2]
end

local shows = { [0] = function(a, b) return floor(a + 0.5) == b end, [1] = function(a, b) return a <= b end, [2] = function(a, b) return a >= b end }
local function add_digits(list, i, V)
	local _, sheet, key, cx, y, w, h, digits, decimals, dot, kf = unpack(i, 1, 11)
	local v = tonumber(V[key]) or 0
	if kf then v = key_frames(v, kf) end
	local s = string.format("%0" .. (digits + (decimals > 0 and 1 or 0)) .. "." .. decimals .. "f", abs(v))
	if v < 0 and tonumber(s) ~= 0 then s = "-" .. s end
	dot = dot > 0 and dot * w / 14 or w
	local total = 0
	for c in s:gmatch(".") do total = total + (c == "." and dot or c == "-" and 0 or w) end
	local x = cx - total / 2 - (v < 0 and s:sub(1, 1) == "-" and w or 0) -- the minus stands before the number, the digits do not move
	local whole = #(s:match("^[^.]*"))
	local started = false
	local dots = {}
	for n = 1, #s do
		local c = s:sub(n, n)
		if c ~= "-" and c ~= "0" then started = true end
		if c == "0" and not started and n < whole then c = "z" end
		if c == "." then -- only the point itself, over the next digit
			dots[#dots + 1] = { picture(sheet, 140, 122, 3, 4), x, y + h / 12, w * 3 / 14, h / 6 }
			x = x + dot
		else
			list[#list + 1] = { picture(sheet, DIGITS[c] * 14, 120, 14, 24), x, y, w, h }
			x = x + w
		end
	end
	for _, d in ipairs(dots) do list[#list + 1] = d end
end
local function add_text(list, i, V)
	local s = string.upper(tostring(V[i[3]] or ""))
	local x = i[4]
	for c in s:gmatch(".") do
		local n = LETTERS[c]
		if n and n > 0 then list[#list + 1] = { picture(i[2], floor(n * LETTER + 0.5), 0, 21, 30), x, i[5], i[6], i[7] } end
		x = x + i[6]
	end
end
-- ===== labels of the radar and of the page names, as on the real Kontur-10Ц (2027-01-02): plain letters, dark blue marks =====
-- They take the place of the old label pictures: { "text", x, y of the middle, size, text, colour, side } , { "box", x, y, width, height }
-- and { "rings", range, miles } go into the same list as the pictures.
local L_WHITE, L_YELLOW, L_BLUE = { 1, 1, 1 }, { 0.95, 0.88, 0.05 }, { 0, 0.19, 0.95 }
-- the range arcs (marks) and the control arcs have one centre, the plane, and one scale: marks are exactly on the edges of the colours
local ARC = 114                                                        -- pixels between two range arcs
local function arc_step(range) return range == 1 and ARC * 0.8 or ARC end -- the shortest range has its arcs closer
local L_MARK, MARK_EDGE = { 0.17, 0.77, 0.78 }, { 0, 0, 0, 1 } -- range marks: light teal with a black edge
local RING_NUMBERS = {
	[0] = { [0] = { "0.5", "1", "1.5" }, { "2", "4", "6" }, { "5", "10", "15" }, { "10", "20", "30" }, { "25", "50", "75" }, { "50", "100", "150" }, { "80", "160", "240" } },
	[1] = { [0] = { "0.5", "1", "1.5" }, { "1", "2", "3" }, { "2.5", "5", "7.5" }, { "5", "10", "15" }, { "12.5", "25", "37.5" }, { "25", "50", "75" }, { "40", "80", "120" } },
}
local function box_label(text, size, colour)
	return function(list, i)
		list[#list + 1] = { "box", i[3], i[4], i[5], i[6] }
		list[#list + 1] = { "text", i[3] + i[5] / 2, i[4] + i[6] / 2, size, text, colour or L_WHITE, 0 }
	end
end
local function radar_label(text) -- РЛС, mode, angle
	return function(list, i)
		local x, y = i[3], i[4]
		list[#list + 1] = { "box", x, y, 54, 24.3 }
		list[#list + 1] = { "text", x + 27, y + 12.2, 21, "РЛС", L_WHITE, 0 }
		list[#list + 1] = { "box", x + 56.5, y, 80, 24.3 }
		list[#list + 1] = { "text", x + 96.5, y + 12.2, 21, text, L_WHITE, 0 }
		list[#list + 1] = { "box", x + 54, y + 25.7, 82.5, 16.5 }
		list[#list + 1] = { "text", x + 57.5, y + 34, 14.5, "Накл.", L_WHITE, -1 }
	end
end
local function range_label(number, unit)
	return function(list, i)
		list[#list + 1] = { "box", i[3], i[4], i[5], i[6] }
		list[#list + 1] = { "text", i[3] + i[5] / 2, i[4] + i[6] * 0.67, 27, number, L_WHITE, 0 }
		list[#list + 1] = { "text", i[3] + i[5] / 2, i[4] + i[6] * 0.25, 20, unit, L_WHITE, 0, true }
	end
end
local function missing_label(names) -- "Нет ..."
	return function(list, i)
		local step = i[6] / (#names + 1)
		list[#list + 1] = { "box", i[3], i[4], i[5], i[6] }
		list[#list + 1] = { "text", i[3] + 3.5, i[4] + i[6] - step * 0.52, 14.5, "Нет", L_YELLOW, -1 }
		for n, name in ipairs(names) do
			list[#list + 1] = { "text", i[3] + 3.5, i[4] + i[6] - step * (n + 0.52), 14.5, name, name == "СВЧ" and L_WHITE or L_YELLOW, -1 }
		end
	end
end
local LABELS = {
	["KONTUR/mode_rls_1-1"] = radar_label("КОНТР"), ["KONTUR/mode_rls_2-1"] = radar_label("ГОТОВ"),
	["KONTUR/mode_rls_3-1"] = radar_label("МЕТЕО"), ["KONTUR/mode_rls_4-1"] = radar_label("ЗЕМЛЯ"),
	["KONTUR/mode_rls_avt-1"] = function(list, i)
		list[#list + 1] = { "box", i[3] + 20, i[4] + 25.7, 116.5, 16.5 }
		list[#list + 1] = { "text", i[3] + 23.5, i[4] + 34, 14.5, "Автонакл.", L_WHITE, -1 }
	end,
	["KONTUR/mode_rlsplus_2-1"] = function() end, ["KONTUR/hdg_deg-1"] = function() end, -- written together with the number
	["KONTUR/mode_tcas-1"] = box_label("TCAS", 21), ["KONTUR/mode_wx_aux-1"] = box_label("РЛС", 21), ["KONTUR/mode_taws-1"] = box_label("TAWS", 21),
	["KONTUR/mode_plan-1"] = box_label("ПЛАН", 21), ["KONTUR/mode_prof-1"] = box_label("ПРОФ", 21),
	["KONTUR/mode_tcas_5-1"] = box_label("BLW", 21), ["KONTUR/mode_tcas_6-1"] = box_label("NRM", 21), ["KONTUR/mode_tcas_7-1"] = box_label("ABV", 21),
	["KONTUR/MENU/mode_enter-1"] = box_label("ВВОД", 21),
	["KONTUR/no_stab-1"] = function(list, i)
		list[#list + 1] = { "box", i[3] - 7, i[4], i[5] + 7, i[6] }
		list[#list + 1] = { "text", i[3] - 3.5, i[4] + i[6] * 0.73, 14.5, "Отказ", L_YELLOW, -1 }
		list[#list + 1] = { "text", i[3] - 3.5, i[4] + i[6] * 0.28, 14.5, "Стаб", L_YELLOW, -1 }
	end,
	["KONTUR/tape_rru_text-1"] = function(list, i)
		list[#list + 1] = { "box", i[3], i[4], i[5], i[6], true }
		list[#list + 1] = { "text", i[3] + i[5] / 2, i[4] + i[6] / 2, 16, "РРУ", L_WHITE, 0 }
	end,
	-- digits that belong to these labels
	["TYPE/dig_type_2-4 EFIS_weather_tilt_antenna"] = function(list, i, V)
		local v = V.EFIS_weather_tilt_antenna or 0
		list[#list + 1] = { "text", 477, 42.9, 14.5, abs(v) < 0.005 and "0.00" or string.format("%+.2f", v), L_WHITE, 1 }
	end,
	["TYPE/info_type_6-4 course_gmk"] = function(list, i, V) list[#list + 1] = { "text", CX, 349.5, 22, string.format("%d°", floor((V.course_gmk or 0) + 0.5) % 360), L_BLUE, 0 } end,
}
for n, number in ipairs({ "ON", "STBY", "ALT", "TA", "TA/RA" }) do -- small boxes
	LABELS["KONTUR/mode_tcas_" .. (n - 1) .. "-1"] = function(list, i)
		list[#list + 1] = { "box", i[3] + 19, i[4] + 1, 51, 17 }
		list[#list + 1] = { "text", i[3] + 44.5, i[4] + 9.5, 14.5, number, L_WHITE, 0 }
	end
end
for name, v in pairs({ km4 = { "2", "2" }, km8_5 = { "8", "4" }, km20 = { "20", "10" }, km35 = { "40", "20" }, km100 = { "100", "50" }, km200 = { "200", "100" },
	km260 = { "320", "160" }, km640 = { "640", "320" } }) do
	LABELS["KONTUR/" .. name .. "-1"] = range_label(v[1], "КМ")
	LABELS["KONTUR/MILES/" .. name .. "-1"] = range_label(v[2], "nm")
end
for range = 0, 6 do
	LABELS["KONTUR/bg_dist_" .. (range + 1) .. "-1"] = function(list) list[#list + 1] = { "rings", range, 0 } end
	LABELS["KONTUR/MILES/bg_dist_" .. (range + 1) .. "-1"] = function(list) list[#list + 1] = { "rings", range, 1 } end
end
for code, number in pairs(NODATA) do
	local names = {}
	for n, name in ipairs({ "СВЧ", "РЛС", "TCAS", "TAWS", "НАВ" }) do
		if string.sub(code, n, n) == "1" then names[#names + 1] = name end
	end
	local key = "KONTUR/NOMODE/no_mode" .. number .. "-1"
	if string.sub(code, 6, 6) == "" and not (code == "11010" or code == "11011") then LABELS[key] = missing_label(names) end
end
local function colour_of(c, b) return { c[1] * b, c[2] * b, c[3] * b, 1 } end
local label_font = loadFont(moduleDirectory .. "/Custom Module/Verdana.ttf")
local function draw_label(u, i, b)
	local kind = i[1]
	if kind == "text" then
		drawText(label_font, u.x0 + i[2] * SX, u.y0 + i[3] * SY - i[4] * 0.3635, i[5], i[4], i[8] == true, false,
			i[7] == 0 and TEXT_ALIGN_CENTER or i[7] == 1 and TEXT_ALIGN_RIGHT or TEXT_ALIGN_LEFT, colour_of(i[6], b))
	elseif kind == "box" then
		local x, y, w, h = floor(u.x0 + i[2] * SX + 0.5), floor(u.y0 + i[3] * SY + 0.5), floor(i[4] * SX + 0.5), floor(i[5] * SY + 0.5)
		local white = colour_of(L_WHITE, b)
		if not i[6] then gl.drawRectangle(x, y, w, h, { 0, 0, 0, 1 }) end
		gl.drawRectangle(x, y, w, 2, white) gl.drawRectangle(x, y + h - 2, w, 2, white)
		gl.drawRectangle(x, y, 2, h, white) gl.drawRectangle(x + w - 2, y, 2, h, white)
	else -- marks every 10 degrees on the arcs, numbers at their left ends
		local blue, mark = colour_of(L_BLUE, b), colour_of(L_MARK, b)
		local ox, oy, step = CX * SX, CY * SY, arc_step(i[2])
		for n = 1, 4 do
			for a = -60, 60, 10 do
				local x, y = ox + n * step * sin(rad(a)), oy + n * step * cos(rad(a))
				if x > 4 and x < RW - 4 and y < RH - 4 then
					x, y = floor(u.x0 + x + 0.5), floor(u.y0 + y + 0.5)
					gl.drawRectangle(x - 6, y - 2, 14, 6, MARK_EDGE) -- black outline, as on the real one
					gl.drawRectangle(x - 2, y - 6, 6, 14, MARK_EDGE)
					gl.drawRectangle(x - 4, y, 10, 2, mark)
					gl.drawRectangle(x, y - 4, 2, 10, mark)
				end
			end
		end
		for n, text in ipairs((RING_NUMBERS[i[3]] or RING_NUMBERS[0])[i[2]] or {}) do
			local x = max(4, ox - n * step * 0.866 - 26)
			drawText(label_font, u.x0 + x, u.y0 + oy + n * step * 0.5 - 31, text, 23, false, false, TEXT_ALIGN_LEFT, blue)
		end
	end
end
local pages -- filled at the end of the file
local function make_list(u)
	local V, list = u.V, {}
	for _, group in ipairs(pages) do
		local show = true
		for _, c in ipairs(group[1]) do
			if not shows[c[2]](V[c[1]] or 0, c[3]) then show = false break end
		end
		if show then
			for _, i in ipairs(group[2]) do
				local label = LABELS[i[1] == 1 and i[2] or i[2] .. ' ' .. i[3]]
				if label then label(list, i, V)
				elseif i[1] == 1 then
					local p = i[7] and picture(i[2], i[7], i[8], i[9], i[10]) or picture(i[2])
					if p then list[#list + 1] = { p, i[3], i[4], i[5], i[6] } end
				elseif i[1] == 2 then add_digits(list, i, V)
				else add_text(list, i, V) end
			end
		end
	end
	u.list = list
end

-- ===== world heights beyond the loaded scenery: mfd640_terrain_4km.bin, the same file as the MFD-640 =====
-- One block of 30 x 30 points per degree, north to south, west to east; steps of 20 m (0 = sea). Each point is kept
-- as its difference from what its neighbours to the north and west suggest (Rice code, lowest bit first).
local far_elevation -- metres MSL, below 0 = sea; nil without the file
do
	local data, blocks, count
	local byte = string.byte
	local function block(k)
		local a, b, c, d, e, f = byte(data, 9 + k * 3, 14 + k * 3)
		local from, to = a + b * 256 + c * 65536, d + e * 256 + f * 65536
		if from == to then return false end -- sea only
		local pos = 194412 + from
		local acc, n = 0, 0
		local function bits(m)
			while n < m do acc = acc + (byte(data, pos) or 0) * 2 ^ n pos = pos + 1 n = n + 8 end
			local p = 2 ^ m
			local v = acc % p
			acc = (acc - v) / p n = n - m
			return v
		end
		local K = bits(3)
		local K2 = 2 ^ K
		local q = {}
		for i = 0, 899 do
			local h = 0
			while h < 20 do
				if n == 0 then acc = byte(data, pos) or 0 pos = pos + 1 n = 8 end
				local v = acc % 2
				acc = (acc - v) / 2 n = n - 1
				if v == 1 then break end
				h = h + 1
			end
			local u = h < 20 and h * K2 + bits(K) or bits(10)
			local p
			local north, west = i >= 30, i % 30 > 0
			if north and west then
				local w, t = q[i - 1], q[i - 30]
				p = clamp(w + t - q[i - 31], min(w, t), max(w, t))
			elseif west then p = q[i - 1] elseif north then p = q[i - 30] else p = 0 end
			q[i] = u % 2 == 0 and p + u / 2 or p - (u + 1) / 2
		end
		return q
	end
	local function at(r, c)
		r = clamp(r, 0, 5399)
		c = c % 10800
		local k = floor(r / 30) * 360 + floor(c / 30)
		local q = blocks[k]
		if q == nil then
			if count >= 400 then blocks, count = {}, 0 end
			q = block(k)
			blocks[k], count = q, count + 1
		end
		return q and (q[(r % 30) * 30 + c % 30] - 1) * 20 or -20
	end
	function far_elevation(lat, lon)
		if data == nil then
			data, blocks, count = false, {}, 0
			local f = io.open(moduleDirectory .. "/Custom Module/main_panel/mfd640_terrain_4km.bin", "rb")
			if f then
				data = f:read("*a") or false
				f:close()
				if data and (#data <= 194411 or string.sub(data, 1, 4) ~= "TG4K") then data = false end
			end
		end
		if not data then return nil end
		local y, x = (90 - lat) * 30 - 0.5, ((lon + 180) % 360) * 30 - 0.5
		local r, c = floor(y), floor(x)
		local ty, tx = y - r, x - c
		return (at(r, c) * (1 - tx) + at(r, c + 1) * tx) * (1 - ty) + (at(r + 1, c) * (1 - tx) + at(r + 1, c + 1) * tx) * ty
	end
end
local function terrain_at(east, north) -- height in metres, sea yes / no; east, north = metres from the plane
	local hit, x, y, z, _, _, _, _, _, _, wet = sasl.probeTerrain(ac.x + east, ac.y, ac.z - north)
	if x and y and (hit == 0 or hit == PROBE_HIT_TERRAIN) then
		local _, _, height = sasl.localToWorld(x, y, z)
		return height, wet == 1 or wet == true
	end
	local e = far_elevation(ac.lat + north / 111320, ac.lon + east / (111320 * max(0.05, cos(rad(ac.lat)))))
	if e then return max(e, 0), e < 0 end
end

-- ===== radar =====
-- One picture for each unit, painted by the moving antenna; the same picture is used twice when both units show the same.
-- 2027-01-02 (user): colours of the real Kontur-10Ц. Ground: four shades of green, strong echoes red, water and hidden ground
-- black. Weather: green, yellow, red, purple with clean edges, from the rain X-Plane gives for each place;
-- white: turbulence (100 km and less), where the rain changes sharply at the edge of the red and X-Plane has turbulence there. The picture of МЕТЕО
-- and ЗЕМЛЯ ends at the last range arc. Heights and rain are taken on a grid of GRID pixels, every pixel lies between them.
local HALF = 60                       -- half of the sector, degrees
local SWEEP = 40                      -- degrees per second
local antenna = { angle = 0, dir = 1, pass = 0 }

local function radar_shown(u)
	return u.on > 0 and u.info < 1 and (u.wx > 0 or (u.tcas > 0 and u.wx_aux > 0)) and common.weather_lit == 1
end
local function radar_sign(u) return u.range .. "/" .. (u.tcas > 0 and 1 or 0) .. "/" .. get(dist_mode) .. "/" .. radar.state end
local have_weather = sasl.weather ~= nil and sasl.weather.getWeatherAtLocation ~= nil

local radar_wedge, weather_ahead -- the part of the picture between two bearings; the weather asked before it is needed
do
	local GRID = 4                                -- pixels
	local WIDTH, HEIGHT = 670, 516
	local BLACK = { 0, 0, 0, 1 }
	local SHADES = { { 0, 0.12, 0, 1 }, { 0, 0.22, 0, 1 }, { 0, 0.33, 0, 1 }, { 0, 0.52, 0.01, 1 } }
	local RED = { 0.95, 0.02, 0.02, 1 }
	local GREEN, YELLOW, PURPLE, WHITE = { 0, 0.62, 0.05, 1 }, { 0.95, 0.88, 0, 1 }, { 0.85, 0, 0.80, 1 }, { 1, 1, 1, 1 } -- weather
	local ROUGH = 0.10                            -- X-Plane's turbulence (0 .. 1) from which white is shown
	local SHARP = 0.030                           -- change of the rain strength in one km
	local STRIP = 4                               -- pixels to each side of the edge of the red
	local NEAR = 23500                            -- metres: nearer ground is seen also below the beam, up to 1500 m above it
	local STEEP = 3.6                             -- slopes this many times steeper than usual hills give the red echoes
	local BEAM = 3.02                             -- degrees: ground this far below and above the antenna angle
	local random = math.random
	-- grain: 128 x 128 numbers around 0, neighbours a little alike
	local N = {}
	do
		local raw = {}
		for i = 0, 16383 do raw[i] = random() + random() + random() + random() - 2 end
		for i = 0, 16383 do
			local y, x = floor(i / 128) * 128, i % 128
			N[i] = (raw[i] + 0.25 * (raw[y + (x + 1) % 128] + raw[y + (x + 127) % 128] + raw[(i + 128) % 16384] + raw[(i + 16256) % 16384])) * 1.55
		end
	end
	local function noise(x, y) -- smooth, about -1 .. 1, one step per unit
		local i, j = floor(x), floor(y)
		local a, b = x - i, y - j
		a, b = a * a * (3 - 2 * a), b * b * (3 - 2 * b)
		local i1, j0, j1 = (i * 2 + 2) % 128, (j * 2 % 128) * 128, ((j * 2 + 2) % 128) * 128
		i = i * 2 % 128
		return ((N[j0 + i] * (1 - a) + N[j0 + i1] * a) * (1 - b) + (N[j1 + i] * (1 - a) + N[j1 + i1] * a) * b) * 0.6
	end

	-- the view: kept until the plane has moved or turned a little, with the grid values already taken
	local function view_of(r)
		local v = r.view
		if not v or (v.x - ac.x) ^ 2 + (v.z - ac.z) ^ 2 > 40000 or abs((v.hdg - ac.hdg + 180) % 360 - 180) > 0.5 or abs(get(run_time) - v.made) > 60 then
			local a = rad(ac.hdg)
			v = { made = get(run_time), x = ac.x, z = ac.z, hdg = ac.hdg, s = sin(a), c = cos(a), e = {}, sea = {}, slope = {}, rain = {}, sharp = {}, time = {} }
			r.view = v
		end
		return v
	end

	-- ground: height at a grid point
	local function height_at(r, v, i, j)
		local k = (j + 8) * 512 + i + 8
		local e = v.e[k]
		if e then return e end
		local right, ahead = (i * GRID - r.ox) * r.mx, (j * GRID - r.oy) * r.my
		local sea
		e, sea = terrain_at(ahead * v.s + right * v.c, ahead * v.c - right * v.s)
		e = max(e or 0, 0)
		if sea and e < 5 then e = 0 end
		v.e[k], v.sea[k] = e, (sea or e <= 0) and 1 or 0
		return e
	end
	-- return at a grid point: height, sea part, strength of the slope
	local function slope_at(r, v, i, j)
		local k = (j + 8) * 512 + i + 8
		local s = v.slope[k]
		if s then return s end
		local n = r.near
		local dx = (height_at(r, v, i + n, j) - height_at(r, v, i - n, j)) / (2 * n * GRID * r.mx)
		local dy = (height_at(r, v, i, j + n) - height_at(r, v, i, j - n)) / (2 * n * GRID * r.my)
		s = sqrt(dx * dx + dy * dy) / r.steep
		v.slope[k] = s
		return s
	end

	-- weather: asked at points fixed on the ground, range / 36 apart (0.5 NM or more), kept for 30 - 40 s
	local sets, clock, asked = {}, 0, 0
	local function weather_set(r)
		local g, la, tilt = r.step, floor(ac.lat + 0.5), get(radar_tilt)
		local W = sets[g]
		if not W or W.la ~= la or abs(W.tilt - tilt) > 0.5 then
			W = { p = {}, t = {}, q = {}, g = g, la = la, tilt = tilt, cl = max(0.05, cos(rad(la))) }
			sets[g] = W
		end
		return W
	end
	-- 2027-01-02 (user): distance (m) where the whole beam (upper edge 1.75 deg above its middle) is in the ground, over the round earth; no weather is seen beyond it
	local function ground_hit(tilt, high)
		local s = math.tan(math.rad(-(tilt + 1.75)))
		if s <= 0 then return 1e9 end
		local left = s * s - 4 * (math.max(0, high) + 5) / 17000000
		return left > 0 and (s - math.sqrt(left)) * 8500000 or 1e9
	end
	local function rain_point(W, i, j, limit)
		local k = j * 8388608 + i
		if clock < (W.t[k] or -1) then return W.p[k] end
		if asked >= limit then return W.p[k] or 0 end
		asked = asked + 1
		local lat, lon = j * W.g / 60, i * W.g / (60 * W.cl)
		local north, east = (lat - ac.lat) * 111320, ((lon - ac.lon + 180) % 360 - 180) * 111320 * W.cl
		local m = sqrt(north * north + east * east)
		local h = ac.elev + m * math.tan(rad(W.tilt)) + m * m / 17000000
		local value, rough = 0, 0
		local ok, w = m < ground_hit(W.tilt, get(above_ground))
		if ok then ok, w = pcall(sasl.weather.getWeatherAtLocation, clamp(lat, -89.9, 89.9), (lon + 180) % 360 - 180, max(0, min(300, h))) end -- 2027-01-02: the rain is asked low down, where it falls (300 m at most); the cloud top decides if the beam meets the storm
		if ok and type(w) == "table" then
			local rain, top = w.precipRate or 0, 0
			if type(w.cloudLayers) == "table" then
				for _, c in ipairs(w.cloudLayers) do
					if (c.coverage or 0) > 0.01 and (c.altTop or 0) > top then top = c.altTop end
				end
			end
			if top == 0 then top = 1e9 end
			if rain > 0.12 and h > 300 then -- the turbulence is the one at the height of the beam
				local good, high = pcall(sasl.weather.getWeatherAtLocation, clamp(lat, -89.9, 89.9), (lon + 180) % 360 - 180, h)
				if good and type(high) == "table" then w.turbulence, w.high = high.turbulence, high.precipRate end
			end
			if rain >= (W.most or 0) then W.most, W.text = rain, string.format("low=%.3f beam=%.3f top=%.0f h=%.0f km=%.0f", rain, w.high or -1, top, h, m / 1000) end
			if clock > (W.said or 0) then print("KONTUR rain: " .. W.text) W.said, W.most = clock + 10, 0 end
			if rain > 0.005 and h - m * math.tan(rad(1.75)) < top then value, rough = min(1, rain) ^ 0.7, tonumber(w.turbulence) or 0 end
		end
		W.p[k], W.q[k], W.t[k] = value, rough, clock + 30 + 10 * random()
		return value
	end
	local wa, wd, ga, gd = {}, {}, {}, {}
	local function rain_at(r, v, W, i, j)
		local k = (j + 8) * 512 + i + 8
		if clock < (v.time[k] or -1) then return v.rain[k] end
		local right, ahead = (i * GRID - r.ox) * r.mx / 1852, (j * GRID - r.oy) * r.my / 1852
		local x = ac.lon * 60 * W.cl / W.g + (ahead * v.s + right * v.c) / W.g
		local y = ac.lat * 60 / W.g + (ahead * v.c - right * v.s) / W.g
		x, y = x + 0.4 * noise(x * 1.1, y * 1.1), y + 0.4 * noise(x * 1.1 + 31.7, y * 1.1 + 17.3)
		local i0, j0 = floor(x), floor(y)
		local a, d = x - i0, y - j0
		local a1, d1 = 1 - a, 1 - d
		wa[1], wa[2], wa[3], wa[4] = a1 * a1 * a1 / 6, (3 * a * a * a - 6 * a * a + 4) / 6, (3 * a1 * a1 * a1 - 6 * a1 * a1 + 4) / 6, a * a * a / 6
		wd[1], wd[2], wd[3], wd[4] = d1 * d1 * d1 / 6, (3 * d * d * d - 6 * d * d + 4) / 6, (3 * d1 * d1 * d1 - 6 * d1 * d1 + 4) / 6, d * d * d / 6
		-- the same four points each way give the strength, its change over the ground and the turbulence
		ga[1], ga[2], ga[3], ga[4] = -a1 * a1 / 2, 1.5 * a * a - 2 * a, 0.5 + a - 1.5 * a * a, a * a / 2
		gd[1], gd[2], gd[3], gd[4] = -d1 * d1 / 2, 1.5 * d * d - 2 * d, 0.5 + d - 1.5 * d * d, d * d / 2
		local sum, across, along, rough = 0, 0, 0, 0
		for n = 1, 4 do
			for m = 1, 4 do
				local p = rain_point(W, i0 + m - 2, j0 + n - 2, 14)
				if p > 0 then
					sum = sum + p * wa[m] * wd[n]
					across, along = across + p * ga[m] * wd[n], along + p * wa[m] * gd[n]
					rough = rough + (W.q[(j0 + n - 2) * 8388608 + i0 + m - 2] or 0) * wa[m] * wd[n]
				end
			end
		end
		v.sharp[k] = rough >= ROUGH and sqrt(across * across + along * along) / (W.g * 1.852) or 0 -- in one km
		if sum > 0 then
			sum = sum * (1 + 0.16 * noise(x * 3, y * 3))
			local ni, nj = a < 0.5 and i0 or i0 + 1, d < 0.5 and j0 or j0 + 1 -- a small strong shower keeps its middle
			local dd = (x - ni) ^ 2 + (y - nj) ^ 2
			if dd < 0.25 then sum = max(sum, rain_point(W, ni, nj, 14) * (1 - 1.6 * dd)) end
		end
		v.rain[k], v.time[k] = sum, clock + 1
		return sum
	end
	function weather_ahead(r) -- every frame: the points up to 20 degrees before the antenna, 8 at most
		clock, asked = get(run_time), 0
		local W = weather_set(r)
		local far = 0.66 * r.nm
		local g = W.g
		local b0 = r.ask or antenna.angle
		if (b0 - antenna.angle) * antenna.dir < 0 or (b0 - antenna.angle) * antenna.dir > 20 then b0 = antenna.angle end
		while (b0 - antenna.angle) * antenna.dir <= 20 and abs(b0) <= HALF + 1 do
			local a = rad(ac.hdg + b0)
			for d = 0, far + g, g * 0.7 do
				rain_point(W, floor((ac.lon * 60 * W.cl + d * sin(a)) / g + 0.5), floor((ac.lat * 60 + d * cos(a)) / g + 0.5), 8)
				if asked >= 8 then r.ask = b0 return end
			end
			b0 = b0 + 1.2 * antenna.dir
		end
		r.ask = b0
	end

	local rect = gl.drawRectangle
	local rect = gl.drawRectangle
	function radar_wedge(r, b1, b2) -- bearings, b1 < b2
		local ground = radar.state == GROUND_MAP
		local W = not ground and weather_set(r)
		local v = view_of(r)
		local ox, oy, mx, my = r.ox, r.oy, r.mx, r.my
		local t1, t2 = math.tan(rad(b1)) * my / mx, math.tan(rad(b2)) * my / mx
		local gain = get(radar_gain) * 2
		local white = r.nm < 150 and STRIP * mx / 1000 * gain or false -- up to 100 km (r.nm is 110 there, 220 at 200 km)
		local tilt = clamp(get(radar_tilt), -15, 15)
		local whole = get(radar_auto) > 0 -- 2027-01-02 (user): ЗЕМЛЯ with auto tilt: the ground up to the last range arc at every range; tilt set by hand: only where the beam meets it
		local low, high = math.tan(rad(tilt - BEAM)), math.tan(rad(tilt + BEAM))
		local deep = math.tan(rad(tilt - 20))
		local eye = ac.elev + 5
		local edge = 330 * SY * my                       -- metres at the top of the screen
		local shift = antenna.pass * 37
		local top = HEIGHT + 4 - oy -- the old picture goes, only where the new one comes
		gl.drawConvexPolygon({ ox, oy, ox + top * t1, oy + top, ox + top * t2, oy + top }, true, 1, BLACK)
		for y = floor(oy) + 1, HEIGHT - 1 do
			local up = y + 0.5 - oy
			local half = r.last_arc * r.last_arc - up * up -- nothing beyond the last range arc
			half = half > 0 and sqrt(half) or -1e6
			local x1 = max(0, floor(ox + up * t1 + 0.5), floor(ox - half + 0.5))
			local x2 = min(WIDTH, floor(ox + up * t2 + 0.5), floor(ox + half + 0.5)) - 1
			if x2 >= x1 then
				local ahead = up * my
				local gy = (y + 0.5) / GRID
				local j = floor(gy)
				local fy = gy - j
				local row = ((y + shift) % 128) * 128
				local run, from = false, x1
				local old, a, b, sa, sb, wet_a, wet_b = -99
				for x = x1, x2 do
					local gx = (x + 0.5) / GRID
					local i = floor(gx)
					if i ~= old then
						old = i
						if ground then
							a = height_at(r, v, i, j) * (1 - fy) + height_at(r, v, i, j + 1) * fy
							b = height_at(r, v, i + 1, j) * (1 - fy) + height_at(r, v, i + 1, j + 1) * fy
							sa = slope_at(r, v, i, j) * (1 - fy) + slope_at(r, v, i, j + 1) * fy
							sb = slope_at(r, v, i + 1, j) * (1 - fy) + slope_at(r, v, i + 1, j + 1) * fy
							local k = (j + 8) * 512 + i + 8
							wet_a = v.sea[k] * (1 - fy) + v.sea[k + 512] * fy
							wet_b = v.sea[k + 1] * (1 - fy) + v.sea[k + 513] * fy
						else
							a = rain_at(r, v, W, i, j) * (1 - fy) + rain_at(r, v, W, i, j + 1) * fy
							b = rain_at(r, v, W, i + 1, j) * (1 - fy) + rain_at(r, v, W, i + 1, j + 1) * fy
							if white then
								local k = (j + 8) * 512 + i + 8
								local q = v.sharp
								sa = q[k] * (1 - fy) + q[k + 512] * fy
								sb = q[k + 1] * (1 - fy) + q[k + 513] * fy
							end
						end
					end
					local fx = gx - i
					local colour = false
					if ground then
						local right = (x + 0.5 - ox) * mx
						local m = sqrt(right * right + ahead * ahead)
						local over = a + (b - a) * fx - eye
						if (whole or m < NEAR and over > deep * m and over > -1500 or over > low * m and over < high * m) and wet_a + (wet_b - wet_a) * fx < 0.5 then
							local steep = sa + (sb - sa) * fx
							local inside = (whole or m < NEAR) and 1 or min(1, 0.3 + 6 * min(over / m - low, high - over / m) / (high - low)) -- weaker at the edges of the beam
							local streak = N[(floor(m / mx / 2.5) % 128) * 128 + floor(right / ahead * 34 + 64) % 128]
							local value = (0.66 + 0.20 * min(steep, 2)) * inside * (1 - 0.30 * m / edge) * (1 + 0.15 * streak + 0.05 * N[row + x % 128]) * gain
							colour = (steep > STEEP and value > 0.5) and RED or value > 0.80 and SHADES[4] or value > 0.53 and SHADES[3] or value > 0.40 and SHADES[2]
								or value > 0.25 and SHADES[1] or false
						end
					else
						local value = (a + (b - a) * fx) * gain
						colour = value > 0.80 and PURPLE or value > 0.42 and RED or value > 0.20 and YELLOW or value > 0.05 and GREEN or false
						if white then
							local change = sa + (sb - sa) * fx
							if change > SHARP and abs(value - 0.42) < white * change then colour = WHITE end
						end
					end
					if colour ~= run then
						if run then rect(from, y, x - from, 1, run) end
						run, from = colour, x
					end
				end
				if run then rect(from, y, x2 + 1 - from, 1, run) end
			end
		end
	end
end
-- control arcs: moving left the antenna leaves violet and yellow, moving right white and blue; the inner red arc is the result of КОНТРОЛЬ
local function radar_test_picture(u)
	-- always the same size, whatever the range (user, 2027-01-02): as the manual shows it at 40 km; smaller on the TCAS page
	local k = ARC / (u.tcas > 0 and 25 or 10)
	local angle = clamp(HALF - antenna.angle, 0, 120)
	local x, y = CX * SX, (CY + (u.tcas > 0 and TCAS_UP or 0)) * SY
	local function arc(from, to, sweep, colour) gl.drawArc(x, y, to * k, from * k, 30, sweep, colour) end
	arc(20, 25, 120, { 1, 1, 1, 1 })
	arc(20, 25, angle, { 0.90, 0, 0.38, 1 })
	arc(25, 30, 120, { 0.85, 0.02, 0.02, 1 })
	arc(30, 35, 120, { 0, 0.32, 0.85, 1 })
	arc(30, 35, angle, { 1, 0.95, 0, 1 })
	arc(35, 40, 120, { 0, 0.50, 0.09, 1 })
	if radar.state == TEST and radar.time > 5 then -- 6.25 - 11.8 km
		arc(6.25, 11.8, 120, { 0.85, 0.02, 0.02, 1 })
	end
end
local function radar_update(u)
	local r = u.radar
	if not radar_shown(u) then
		if r then r.sign = "" end
		return
	end
	if not r then
		r = { sign = "", ox = CX * SX }
		u.radar = r
	end
	local sign = radar_sign(u)
	if sign ~= r.sign then r.sign, r.clear, r.last, r.view, r.ask = sign, true, nil, nil, nil end
	r.nm = range_nm(u.range)
	r.oy = (CY + (u.tcas > 0 and TCAS_UP or 0)) * SY
	local metres = r.nm * 1852 / PX_RANGE                       -- per window pixel
	r.mx, r.my = metres / SX, metres / SY                       -- per pixel of the picture
	r.near = max(1, floor(450 / (4 * r.mx) + 0.5))              -- slopes over about 1 km of ground
	r.steep = 0.081 * (1400 / (8 * r.near * r.mx)) ^ 0.25       -- this slope gives the pale colour
	r.twin = u == units[2] and radar_shown(units[1]) and units[1].radar and units[1].radar.sign == sign
	r.last_arc = u.tcas > 0 and 1000 or 4 * arc_step(u.range)   -- pixels
	r.step = max(0.5, r.nm / 40)
	if r.twin then r.clear = true r.last = nil return end
	if have_weather and radar.state == WEATHER then weather_ahead(r) end
end
local function radar_paint(u) -- into the unit's own picture
	local r = u.radar
	if not r or r.sign == "" or r.twin then return end
	if not r.rt then r.rt = gl.createRenderTarget(670, 516) r.clear = true end
	gl.setRenderTarget(r.rt, r.clear or radar.state < WEATHER)
	r.clear = false
	if radar.state < WEATHER then
		radar_test_picture(u)
	elseif radar.state == GROUND_MAP or have_weather then
		local now, last = antenna.angle, r.last
		if not last or abs(now - last) > 8 then last = now end
		if now > last then radar_wedge(r, last, now) elseif now < last then radar_wedge(r, now, last) end
		r.last = now
	end
	gl.restoreRenderTarget()
end

-- ===== TAWS map (ПЛАН) =====
-- 2026-12-27 (user): looks as the B donor's map (fine woven dots, bright yellow and red as squares), heights converted by X-Plane.
-- The map is made line by line out of sight and shown when complete. Near: X-Plane's scenery; where none is loaded: the terrain table of the MFD-640.
local CELL, T_COLS, T_ROWS = 3, 224, 172
local LINES, LINES_FIRST = 1, 12                    -- lines per frame: refreshing / first map after opening
-- 2027-01-02 (user): X-Plane's own limits, in feet, as on the B donor: more than 2000 above the plane red, 1000 .. 2000 above
-- bright yellow, 500 below .. 1000 above yellow, 500 .. 1000 below bright green, 1000 .. 2000 below green, lower black
-- (high ground far below stays green); within 400 ft of the nearest airport's height black.
local T_RED, T_YELLOW, T_WATER = { 0.84, 0.16, 0.12, 1 }, { 0.90, 0.84, 0.36, 1 }, { 0.30, 0.62, 0.82, 1 }
local T_GREEN = { 0.27, 0.78, 0.24, 1 }
local T_BLACK = { 0, 0, 0, 1 }
local airport = { time = -1e9 } -- height of the nearest airport, ft, looked up every 5 s
local function airport_height()
	local now = get(run_time)
	if abs(now - airport.time) < 5 then return end
	airport.time, airport.feet = now, nil
	local ok, ref = pcall(sasl.findNavAid, nil, nil, ac.lat, ac.lon, nil, NAV_AIRPORT or 1)
	if ok and type(ref) == "number" and ref >= 0 then
		local ok2, _, lat, _, h = pcall(sasl.getNavAidInfo, ref)
		if ok2 and lat and type(h) == "number" then airport.feet = h * 3.28084 end
	end
	if not airport.feet then airport.feet = (ac.elev - get(above_ground)) * 3.28084 end
end
local function terrain_shown(u) return u.on > 0 and u.info < 1 and u.taws == 1 and get(taws_ready) == 1 and get(taws_mode) ~= 5 end
local function terrain_line(t, row) -- one line: water and low ground, then the squares of high ground
	local ahead = ((row + 0.5) * CELL / SY - CY) * t.metres
	local y = row * CELL
	local run, from = false, 0
	local n = 0
	local high, first, last = t.high, t.first, t.last
	for i = 0, T_COLS do
		local colour = false
		if i < T_COLS then
			local right = ((i + 0.5) * CELL / SX - CX) * t.metres
			local e, wet = terrain_at(ahead * t.s + right * t.c, ahead * t.c - right * t.s)
			if e then
				local feet = e * 3.28084
				local over = feet - t.elev * 3.28084
				if wet then colour = T_WATER
				elseif abs(feet - t.airport) < 400 then colour = false
				else
					if over >= 2000 then colour = T_RED
					elseif over >= 1000 then colour = 1
					elseif over >= -500 then colour = T_YELLOW
					elseif over >= -1000 then colour = 2
					elseif over >= -2000 or over <= -5000 and feet >= 1000 then colour = T_GREEN end
					if colour then -- highest and lowest of the hills drawn
						if e > t.hi then t.hi = e end
						if e < t.lo then t.lo = e end
					end
				end
			end
		end
		if colour ~= run then
			if run == T_RED or run == 1 or run == 2 then
				n = n + 1
				high[n], first[n], last[n] = run == 1 and T_YELLOW or run == 2 and T_GREEN or T_RED, from, i
			elseif run then
				gl.drawRectangle(from * CELL, y, (i - from) * CELL, CELL, run)
			end
			run, from = colour, i
		end
	end
	return n
end
local function terrain_paint(u)
	local t = u.terr
	if not terrain_shown(u) then t.sign, t.ready = "", false return end
	local sign = u.range .. "/" .. get(dist_mode)
	local other = units[1].terr
	t.twin = u == units[2] and terrain_shown(units[1]) and other.sign == sign
	if t.twin then t.max, t.min, t.sign, t.ready = other.max, other.min, "", false return end
	if not t.low1 then
		t.low1, t.high1 = gl.createRenderTarget(670, 516), gl.createRenderTarget(670, 516) -- shown
		t.low2, t.high2 = gl.createRenderTarget(670, 516), gl.createRenderTarget(670, 516) -- being made
		t.high, t.first, t.last = {}, {}, {}
	end
	if sign ~= t.sign then t.sign, t.row, t.ready = sign, 0, false end
	if t.row == 0 then -- a new map: everything as seen from here
		local a = rad(ac.hdg)
		t.s, t.c, t.metres = sin(a), cos(a), range_nm(u.range) / PX_RANGE * 1852
		airport_height()
		t.elev, t.airport = ac.elev, airport.feet
		t.hi, t.lo = -1e9, 1e9
	end
	for _ = 1, t.ready and LINES or LINES_FIRST do
		local row, y = t.row, t.row * CELL
		gl.setRenderTarget(t.low2, row == 0)
		local n = terrain_line(t, row)
		gl.restoreRenderTarget()
		if n > 0 or row == 0 then
			gl.setRenderTarget(t.high2, row == 0)
			local odd = floor(row / 2) % 2
			for k = 1, n do
				local a, b = t.first[k], t.last[k]
				gl.drawRectangle(a * CELL, y, (b - a) * CELL, CELL, T_BLACK)
				local q = floor(a / 2)
				if q % 2 ~= odd then q = q + 1 end
				while q * 2 < b do -- squares of 2 x 2 points, as on a chess board
					local x1, x2 = max(a, q * 2), min(b, q * 2 + 2)
					if x2 > x1 then gl.drawRectangle(x1 * CELL, y, (x2 - x1) * CELL, CELL, t.high[k]) end
					q = q + 2
				end
			end
			gl.restoreRenderTarget()
		end
		t.row = row + 1
		if t.row >= T_ROWS then
			t.row, t.ready = 0, true
			t.low1, t.low2, t.high1, t.high2 = t.low2, t.low1, t.high2, t.high1
			if t.hi > -1e8 then t.max, t.min = t.hi, t.lo else t.max, t.min = 0, 0 end
			break
		end
	end
end
local weave -- black net over water and low ground: the colours are seen as short slanted dots
local function weave_paint()
	local tile = gl.createRenderTarget(12, 12)
	gl.setRenderTarget(tile, true)
	for y = 0, 11 do
		for x = 0, 11 do
			local dot = false
			for k = -1, 2 do -- two slanted dots in the tile, "\\" and "/", and their neighbours
				for m = -1, 2 do
					if (k + m) % 2 == 0 then
						local dx, dy = x + 0.5 - (3 + 6 * k), y + 0.5 - (3 + 6 * m)
						if m % 2 == 0 then dy = -dy end
						if abs(dx - dy) <= 2.1 and abs(dx + dy) <= 6.1 then dot = true end
					end
				end
			end
			if not dot then gl.drawRectangle(x, y, 1, 1, T_BLACK) end
		end
	end
	gl.restoreRenderTarget()
	weave = gl.createRenderTarget(670, 516)
	gl.setRenderTarget(weave, true)
	for i = 0, 55 do
		for j = 0, 42 do drawTexture(tile, i * 12, j * 12, 12, 12, { 1, 1, 1, 1 }) end
	end
	gl.restoreRenderTarget()
end

-- ===== route and traffic drawing (window coordinates) =====
local font = loadFont(moduleDirectory .. "/Custom Module/Verdana.ttf")
local STAR, STAR_ACTIVE, MARKS
local MAGENTA, WHITE, HOLD, TOD = { 0.76, 0.21, 0.77 }, { 1, 1, 1 }, { 1, 0.95, 0.25 }, { 0.2, 1, 0.2 }
local function load_marks()
	local folder = moduleDirectory .. "/Custom Module/main_panel/"
	STAR = loadImage(folder .. "nd_marks.png", 36, 0, 36, 43)
	STAR_ACTIVE = loadImage(folder .. "nd_marks.png", 0, 0, 36, 43)
	local function mark(x, w) return loadImage(folder .. "tcas/tcas_marks.png", x, 493, w, 18) end
	MARKS = { [0] = mark(333, 18), mark(358, 18), mark(384, 18), mark(407, 18),
		up = { mark(470, 9), mark(482, 9), mark(494, 9) }, down = { mark(433, 9), mark(445, 9), mark(457, 9) } }
end
local function shade(c, b) return { c[1] * b, c[2] * b, c[3] * b, 1 } end

-- parts of the screen kept free for the boxes; r, l = extra room for names
local function covered(u, x, y, name)
	if x < 3 or x > VW - 3 or y < 1 or y > 345 then return true end
	if y > 273 and x > (name and 305 or 350) then return true end          -- waypoint box
	if y > 268 and x < 122 then return true end                             -- course box
	if x < 128 and y < 88 then return true end                              -- coordinates
	if name and x > 420 then return true end
	if x < 64 and y > 205 and y < 264 then return true end                  -- range
	if u.taws > 0 then
		if x < 92 and y > 260 and y < 312 then return true end              -- altitude
		if x > (name and 340 or 385) and y > 165 and y < 275 then return true end -- Max / Min
	elseif x < 54 and y > 150 and y < 206 and (u.V.nodata or 0) > 0 then return true end
	return u.menu > 0 and y > 150 and y < 272 and x > 60 and x < 412
end
local dash
local function piece(u, x1, y1, x2, y2, colour, dashed)
	-- only the part near the window, then in short pieces round the boxes
	local dx, dy = x2 - x1, y2 - y1
	local t0, t1 = 0, 1
	local function cut(p, q) -- p * t <= q
		if abs(p) < 1e-9 then return q >= 0 end
		local t = q / p
		if p > 0 then if t < t1 then t1 = t end elseif t > t0 then t0 = t end
		return t0 < t1
	end
	if not (cut(-dx, x1) and cut(dx, VW - x1) and cut(-dy, y1) and cut(dy, 346 - y1)) then return end
	x1, y1, dx, dy = x1 + dx * t0, y1 + dy * t0, dx * (t1 - t0), dy * (t1 - t0)
	local len = sqrt(dx * dx + dy * dy)
	local n = math.ceil(len / 4)
	if n < 1 then return end
	local start
	for i = 0, n do
		local t = i / n
		local free = not covered(u, x1 + dx * t, y1 + dy * t)
		if dashed then
			dash = dash + 4
			if floor(dash / 8) % 2 == 1 then free = false end
		end
		if free and not start then start = t end
		if start and (not free or i == n) then
			local e = free and t or (i - 1) / n
			if e > start then
				gl.drawWideLine(u.x0 + (x1 + dx * start) * SX, u.y0 + (y1 + dy * start) * SY, u.x0 + (x1 + dx * e) * SX, u.y0 + (y1 + dy * e) * SY, 3.4, colour)
			end
			start = nil
		end
	end
end
local function draw_route(u, b)
	local k = PX_RANGE / range_nm(u.range)
	local oy = CY + (u.tcas > 0 and TCAS_UP or 0)
	local r = route
	local line = shade(MAGENTA, b)
	for i = 2, r.n do
		if r.ok[i] and r.ok[i - 1] then piece(u, CX + r.x[i - 1] * k, oy + r.y[i - 1] * k, CX + r.x[i] * k, oy + r.y[i] * k, line) end
	end
	dash = 0
	local yellow = shade(HOLD, b)
	for i = 2, r.hold_n do piece(u, CX + r.hx[i - 1] * k, oy + r.hy[i - 1] * k, CX + r.hx[i] * k, oy + r.hy[i] * k, yellow, true) end
	if r.tod_lat then
		local x, y = CX + r.tx * k, oy + r.ty * k
		local green = shade(TOD, b)
		if not covered(u, x, y) then
			for q = 8, 11 do gl.drawCircle(u.x0 + x * SX, u.y0 + y * SY, q, false, green) end
			if not covered(u, x + 15, y, true) then drawText(font, u.x0 + (x + 15) * SX, u.y0 + (y - 5) * SY, "TOD", 24, false, false, TEXT_ALIGN_LEFT, green) end
		end
	end
	for i = 1, r.n do
		if r.ok[i] then
			local x, y = CX + r.x[i] * k, oy + r.y[i] * k
			if not covered(u, x, y) then
				local active = i == r.act
				drawTexture(active and STAR_ACTIVE or STAR, u.x0 + (x - 14.5) * SX, u.y0 + (y - 17) * SY, 29 * SX, 34 * SY, { b, b, b, 1 })
				if not covered(u, x + 15, y, true) and r.id[i] ~= r.id[i - 1] then
					drawText(font, u.x0 + (x + 15) * SX, u.y0 + (y - 5) * SY, r.id[i], 24, false, false, TEXT_ALIGN_LEFT, shade(active and MAGENTA or WHITE, b))
				end
			end
		end
	end
end
local TRAFFIC = { { 1, 1, 1 }, { 1, 1, 0 }, { 1, 0, 0 } }
local function draw_traffic(u, b)
	local mode = get(transponder)
	local targets = tcas_data_tbl and tcas_data_tbl.targets
	if not targets or not (mode > 5 or mode == 4) then return end
	local k = PX_RANGE / range_nm(u.range) / 1852
	local oy = CY + (u.tcas > 0 and TCAS_UP or 0)
	for i = 2, 20 do
		local t = targets[i]
		if t and t[4] and t[4] ~= -1 then
			local x, y = CX - 1 + t[1] * k, oy - 8 + t[2] * k
			if x > 10 and x < 455 and y > 8 and y < 325 and not (u.nav > 0 and covered(u, x, y)) and not (u.menu > 0 and y > 150 and y < 272 and x > 60 and x < 412) then
				local kind = min(3, max(0, t[4]))
				local c = kind < 2 and 1 or kind
				local white = { b, b, b, 1 }
				local X, Y = u.x0 + x * SX, u.y0 + y * SY
				drawTexture(MARKS[kind], X - 12, Y - 12, 24, 24, white)
				drawText(font, X - 26, Y + (t[3] < 0 and -36 or 17), tostring(t[6] or ""), 24, false, false, TEXT_ALIGN_LEFT, shade(TRAFFIC[c], b))
				if t[5] == 1 or t[5] == -1 then drawTexture((t[5] == 1 and MARKS.up or MARKS.down)[c], X + 21, Y - 12, 16, 24, white) end
			end
		end
	end
end

-- ===== every frame =====
local taws_before, taws_wait = 0, 0
local function taws_page_by_itself(passed) -- a TAWS warning opens the TAWS page
	local message = get(taws_message)
	if message > 0 and message ~= taws_before and message ~= 10 then taws_wait = 0.1
	elseif message == 0 then taws_wait = 0 end
	taws_before = message
	if taws_wait > 0 then
		taws_wait = taws_wait + passed
		if taws_wait > 0.5 then
			taws_wait = 0
			for _, u in ipairs(units) do
				if u.on > 0 and u.taws ~= 1 then
					open_page(u, "taws")
					u.info, u.rng_taws = 0, 2
				end
			end
		end
	end
end

local function unit_update(u, passed)
	u.powered = get(u.lamp) > 0
	if not u.powered then
		unit_off(u)
	elseif u.off then
		set(u.lamp, 0)
	elseif u.testing then
		u.test_time = u.test_time + passed
		local t = u.test_time
		u.test = t > 17 and 5 or t > 14 and 4 or t > 12 and 3 or t > 6 and 2 or t > 3 and 1 or 0
	end
	menu_knobs(u)
	local lit = u.powered and not u.off and (u.on > 0 or u.test > 0)
	set(u.key_lights, lit and u.lights or 0)
	set(u.glow, lit and max(get(u.bright), 0.01) or 0) -- 0 only when dark: tu154_cockpit.obj then hides the screen
	u.lit = lit
	if get(taws_ready) == 0 and u.taws > 1 then u.taws = 1 end
	u.range = u.wx > 0 and rng_wx or u.taws > 0 and u.rng_taws or u.tcas > 0 and u.rng_tcas or u.range
	set(u.range_out, u.range)
	set(u.taws_out, (u.on > 0 and u.info < 1) and u.taws or 0)
end

local function same_list(a, b)
	if #a ~= #b then return false end
	for n = 1, #a do
		local p, q = a[n], b[n]
		if p[1] ~= q[1] or p[2] ~= q[2] or p[3] ~= q[3] or p[4] ~= q[4] or p[5] ~= q[5] or p[6] ~= q[6] then return false end
	end
	return true
end

function update()
	local was = working
	working = get(chosen) > 0 and get(cockpit_v1) > 0
	if not working then
		if was then
			for _, u in ipairs(units) do set(u.taws_out, 0) end
			set(radar_out, 2)
		end
		return
	end
	local passed = get(frame_time)
	if not was then
		radar_set(READY)
		radar.knob = nil
		-- user (2026-12-27, 2027-01-02): always dark until ВКЛ is pressed, also in a plane loaded with the engines running
		for _, u in ipairs(units) do unit_off(u) end
		if not STAR then load_marks() end
	end
	ac.lat, ac.lon, ac.elev, ac.hdg = get(plane_lat), get(plane_lon), get(plane_elev), get(true_hdg)
	ac.x, ac.y, ac.z = get(local_x), get(local_y), get(local_z)
	antenna.angle = antenna.angle + SWEEP * passed * antenna.dir
	if antenna.angle >= HALF then antenna.angle, antenna.dir, antenna.pass = HALF, -1, antenna.pass + 1 elseif antenna.angle <= -HALF then antenna.angle, antenna.dir, antenna.pass = -HALF, 1, antenna.pass + 1 end
	taws_page_by_itself(passed)
	-- the radar: knob of the panel, time of the test
	local knob = floor(get(radar_mode) + 0.5)
	if get(radar_lit) < 1 then radar_set(READY)
	elseif radar.knob and knob ~= radar.knob then
		local state = knob <= 0 and TEST or knob == 3 and GROUND_MAP or WEATHER
		if state ~= radar.state then radar_set(state) end
	end
	radar.knob = knob
	radar.time = radar.time + passed
	set(radar_out, radar.state == TEST and 1 or radar.state == WEATHER and 3 or radar.state == GROUND_MAP and 4 or 2)
	for _, u in ipairs(units) do
		unit_update(u, passed)
	end
	if units[1].nav + units[2].nav > 0 then route_update(passed) end
	slow_time = slow_time - passed
	local slow = slow_time <= 0
	if slow then
		slow_time = 0.1
		common_values()
	end
	-- 2026-12-28 (user), for FPS: the two units are renewed in different frames
	if slow then units[1].due, units[2].due = true, true end
	local renewed = false
	for _, u in ipairs(units) do
		if u.lit then
			if u.eval_time <= 0 or (u.due and not renewed) then
				u.eval_time, u.due, renewed = 1, false, true
				unit_values(u)
				local before = u.list
				make_list(u)
				local moving = u.nav + u.tcas + u.tcas_aux > 0
				if moving or u.moving or not same_list(before, u.list) or get(u.bright) ~= u.page_bright then u.repaint = true end
				u.moving = moving
			end
			radar_update(u)
		else
			u.list, u.repaint = {}, true
			if u.radar then u.radar.sign = "" end
		end
	end
end

-- 2026-12-28 (user), for FPS: the page over the map (figures, texts, route, traffic) is put together 10 times a second and after
-- a key is pressed, into one see-through picture; the radar and the TAWS map below it move as before.
local PAGE_W, PAGE_H = 672, 518
local SCREEN_GREY = 0.125 -- grey of a dark screen (as the B donor), share of the picture: the brightness knob does not change the contrast
-- 2026-12-28 (user): brightness knob 0..1 -> picture: even steps, dim but alive at 0, a little brighter than the B donor at the usual 0.7
local function picture_light(knob) return 0.30 + 0.60 * clamp(knob, 0, 1) end
local function page_paint(u, b, tint)
	local plane_picture = loaded["KONTUR/plane-1,0,0,46,53"] -- light blue, on the radar and navigation pages
	if not u.page then u.page = gl.createRenderTarget(PAGE_W, PAGE_H) end
	u.repaint, u.page_bright = false, get(u.bright)
	gl.setRenderTarget(u.page, true)
	gl.setBlendFunctionSeparate(BLEND_SOURCE_ALPHA, BLEND_ONE_MINUS_SOURCE_ALPHA, BLEND_ONE, BLEND_ONE_MINUS_SOURCE_ALPHA)
	local x0, y0 = u.x0, u.y0
	u.x0, u.y0 = x0 - floor(x0), y0 - floor(y0) -- the same part of a pixel as on the panel: stays sharp
	for _, i in ipairs(u.list) do
		if type(i[1]) == "string" then draw_label(u, i, b)
		elseif i[1] then drawTexture(i[1], u.x0 + i[2] * SX, u.y0 + i[3] * SY, i[4] * SX, i[5] * SY, i[1] == plane_picture and { 0.15 * b, 0.85 * b, b, 1 } or tint) end
	end
	if u.on > 0 and u.info < 1 then
		if u.nav > 0 and u.taws ~= 2 then draw_route(u, b) end
		if u.tcas + u.tcas_aux > 0 then draw_traffic(u, b) end
	end
	u.x0, u.y0 = x0, y0
	gl.resetBlending()
	gl.restoreRenderTarget()
end

function draw()
	if not working then return end
	for _, u in ipairs(units) do
		if u.lit then
			local b = picture_light(get(u.bright))
			local tint = { b, b, b, 1 }
			radar_paint(u)
			terrain_paint(u)
			if (u.taws ~= 2 or u.info > 0) then gl.drawRectangle(u.x0, u.y0, RW, RH, { 0, 0, 0, 1 }) end -- the side view is drawn by taws/scr_map_side.lua
			if u.on > 0 and u.info < 1 then
				if radar_shown(u) and u.radar then
					local r = u.radar.twin and units[1].radar or u.radar
					if r.rt then drawTexture(r.rt, u.x0, u.y0, RW, RH, tint) end
				end
				if terrain_shown(u) then
					local t = u.terr.twin and units[1].terr or u.terr
					if t.ready then
						if not weave then weave_paint() end
						drawTexture(t.low1, u.x0, u.y0, RW, RH, tint)
						drawTexture(weave, u.x0, u.y0, RW, RH, { 1, 1, 1, 1 })
						drawTexture(t.high1, u.x0, u.y0, RW, RH, tint)
					end
				end
			end
			if u.repaint or not u.page then page_paint(u, b, tint) end
			gl.setBlendFunction(BLEND_ONE, BLEND_ONE_MINUS_SOURCE_ALPHA)
			drawTexture(u.page, floor(u.x0), floor(u.y0), PAGE_W, PAGE_H, { 1, 1, 1, 1 })
			-- 2026-12-28 (user): a screen that is on is dark grey, not black (as the B donor); added evenly over the page, follows the brightness knob
			gl.setBlendFunction(BLEND_ONE, BLEND_ONE)
			local grey = SCREEN_GREY * b
			gl.drawRectangle(u.x0, u.y0, RW, RH, { grey, grey, grey, 1 })
			gl.resetBlending()
		end
	end
end

-- ===== the pages =====
-- { { conditions: value, 0 "=" / 1 "at most" / 2 "at least", number }, { items } }
-- items: 1 = picture { 1, file, x, y, width, height, part of the file }, 2 = number { 2, digits, value, middle, y, digit width, height, digits, decimals, dot, scale },
-- 3 = text { 3, letters, value, x, y, letter width, height }
pages = {
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 0, 1 } }, { { 1, "KONTUR/bg_tcas-1", 0, 0, 486.5, 378.3, 1, 88, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 0, 1 }, { "range", 0, 2 } }, { { 1, "KONTUR/bg_tcas22-1", 0, 0, 486.5, 378.3, 1, 88, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 0, 1 }, { "range", 0, 3 } }, { { 1, "KONTUR/bg_tcas23-1", 0, 0, 486.5, 378.3, 1, 88, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 0, 1 }, { "range", 0, 4 } }, { { 1, "KONTUR/bg_tcas24-1", 0, 0, 486.5, 378.3, 1, 88, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 0, 1 } }, { { 1, "KONTUR/plane-1", 223, 129.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "wx_test_run", 0, 1 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_1-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "wx_test_run", 1, 0 }, { "EFIS_weather_mode", 0, 0 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_2-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "EFIS_weather_mode", 0, 2 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_3-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "EFIS_weather_mode", 0, 4 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_4-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "EFIS_weather_auto_tilt", 0, 1 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_avt-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, 0.01 } }, { { 1, "KONTUR/mode_rlsplus_2-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "EFIS_weather_tilt_antenna", 1, 9.99 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, -9.99 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 3, 2, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, 10 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 4, 2, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "weather_lit", 0, 1 }, { "wx_aux", 2, 1 }, { "EFIS_weather_tilt_antenna", 1, -10 }, { "weather_sys", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 4, 2, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "tcas_mode_set", 0, 3 } }, { { 1, "KONTUR/mode_tcas_3-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "tcas_mode_set", 0, 4 } }, { { 1, "KONTUR/mode_tcas_4-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "tcas_mode_set", 0, 0 } }, { { 1, "KONTUR/mode_tcas_1-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "tcas_mode_set", 0, 1 } }, { { 1, "KONTUR/mode_tcas_0-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "tcas_mode_set", 0, 2 } }, { { 1, "KONTUR/mode_tcas_2-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "level_mode", 0, -1 } }, { { 1, "KONTUR/mode_tcas_5-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "level_mode", 0, 0 } }, { { 1, "KONTUR/mode_tcas_6-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 0, 0 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 1 }, { "level_mode", 0, 1 } }, { { 1, "KONTUR/mode_tcas_7-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 } }, { { 1, "KONTUR/plane-1", 223, 0, 46, 53.3, 0, 0, 46, 53 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 0 } }, { { 1, "KONTUR/bg_dist_1-1", 0, 0, 486.5, 378.3, 1, 106, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 1 } }, { { 1, "KONTUR/bg_dist_2-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 2 } }, { { 1, "KONTUR/bg_dist_3-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 3 } }, { { 1, "KONTUR/bg_dist_4-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 4 } }, { { 1, "KONTUR/bg_dist_5-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 5 } }, { { 1, "KONTUR/bg_dist_6-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 0 }, { "range", 0, 6 } }, { { 1, "KONTUR/bg_dist_7-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 0 } }, { { 1, "KONTUR/MILES/bg_dist_1-1", 0, 0, 486.5, 378.3, 1, 106, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 1 } }, { { 1, "KONTUR/MILES/bg_dist_2-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 2 } }, { { 1, "KONTUR/MILES/bg_dist_3-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 3 } }, { { 1, "KONTUR/MILES/bg_dist_4-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 4 } }, { { 1, "KONTUR/MILES/bg_dist_5-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 5 } }, { { 1, "KONTUR/MILES/bg_dist_6-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 0 }, { "tcas", 0, 0 }, { "dist_mode", 0, 1 }, { "range", 0, 6 } }, { { 1, "KONTUR/MILES/bg_dist_7-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws", 0, 1 } }, { { 1, "KONTUR/bg_taws-1", 0, 0, 486.5, 378.3, 1, 105, 508, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 0, 5 } }, { { 1, "KONTUR/bg_taws_test-1", 0, 0, 486.5, 378.3, 1, 8, 509, 378 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "disp_rdy", 1, 0 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/taws_msl_fail_m-1", 6, 261.3, 88, 47 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "disp_rdy", 1, 0 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/taws_msl_fail_ft-1", 6, 261.3, 88, 47 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/taws_msl_m2-1", 392, 176.8, 88, 94 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/taws_msl_ft2-1", 392, 176.8, 88, 94 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "max_1000", 2, 10 } }, { { 2, "TYPE/dig_type_2-4", "max_1000", 409.93, 226.13, 17.42, 47.31, 2, 0, 0, { { 0, 0 }, { 999, 999 }, { 100000, 999 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "min_1000", 2, 10 } }, { { 2, "TYPE/dig_type_2-4", "min_1000", 409.93, 181.13, 17.42, 47.31, 2, 0, 0, { { 0, 0 }, { 999, 999 }, { 100000, 999 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "max_1000", 1, 9 } }, { { 2, "TYPE/dig_type_2-4", "max_1000", 413.02, 225.8, 22.7, 48.31, 1, 0, 0, { { 0, 0 }, { 9, 9 }, { 99, 9 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "min_1000", 1, 9 } }, { { 2, "TYPE/dig_type_2-4", "min_1000", 413.02, 179.8, 22.7, 48.31, 1, 0, 0, { { 0, 0 }, { 9, 9 }, { 99, 9 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "max", 442.85, 246.97, 11.45, 23.14, 3, 0, 0, { { 0, 0 }, { 999, 999 }, { 100000, 999 } } }, { 2, "TYPE/dig_type_2-4", "min", 442.85, 199.97, 11.45, 23.14, 3, 0, 0, { { 0, 0 }, { 999, 999 }, { 100000, 999 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/taws_msl_m-1", 6, 261.3, 88, 47 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/taws_msl_ft-1", 6, 261.3, 88, 47 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "elev_1000", 2, 10 } }, { { 2, "TYPE/dig_type_2-4", "elev_1000", 24.93, 264.67, 16.23, 48.31, 2, 0, 0, { { 0, 0 }, { 20, 20 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 }, { "elev_1000", 1, 9 } }, { { 2, "TYPE/dig_type_2-4", "elev_1000", 25.02, 264.8, 22.7, 48.31, 1, 0, 0, { { 0, 0 }, { 20, 20 } } } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 1, 4 }, { "disp_rdy", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "elev_100", 57.85, 282.97, 11.45, 23.14, 3, 0, 0, { { 0, 0 }, { 999, 999 } } } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "ahz_flag_L", 0, 1 } }, { { 1, "KONTUR/no_stab-1", 434, 222.8, 45, 31.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "ubs", 0, 0 } }, { { 1, "KONTUR/no_stab-1", 434, 222.8, 45, 31.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "tcas_mode_set", 0, 3 } }, { { 1, "KONTUR/mode_tcas_3-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "tcas_mode_set", 0, 4 } }, { { 1, "KONTUR/mode_tcas_4-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "tcas_mode_set", 0, 0 } }, { { 1, "KONTUR/mode_tcas_1-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "tcas_mode_set", 0, 1 } }, { { 1, "KONTUR/mode_tcas_0-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "tcas_mode_set", 0, 2 } }, { { 1, "KONTUR/mode_tcas_2-1", 409, 124.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "level_mode", 0, -1 } }, { { 1, "KONTUR/mode_tcas_5-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "level_mode", 0, 0 } }, { { 1, "KONTUR/mode_tcas_6-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 1 }, { "tcas_pwr", 2, 1 }, { "level_mode", 0, 1 } }, { { 1, "KONTUR/mode_tcas_7-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 } }, { { 1, "KONTUR/tape_rru_bg-1", 7, 10.3, 106, 23 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 0.2 } }, { { 1, "KONTUR/tape_rru_step-1", 8.67, 10.28, 22.1, 21.31 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 0.6 } }, { { 1, "KONTUR/tape_rru_step-1", 24.33, 10.3, 22.67, 21.25 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 1 } }, { { 1, "KONTUR/tape_rru_step-1", 42, 10.3, 21, 21.25 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 1.4 } }, { { 1, "KONTUR/tape_rru_step-1", 59, 10.3, 21, 21.25 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 1.6 } }, { { 1, "KONTUR/tape_rru_step-1", 76, 10.3, 21, 21.25 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 }, { "EFIS_weather_gain", 2, 2 } }, { { 1, "KONTUR/tape_rru_step-1", 90, 10.3, 21.25, 21.25 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 2, 2 } }, { { 1, "KONTUR/tape_rru_text-1", 7, 10.3, 106, 23 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "tcas_aux", 0, 0 }, { "tcas_pwr", 2, 1 } }, { { 1, "KONTUR/mode_tcas-1", 409, 98.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "wx_test_run", 0, 1 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_1-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "wx_test_run", 1, 0 }, { "EFIS_weather_mode", 0, 0 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_2-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 0, 2 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_3-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_mode", 0, 4 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_4-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_auto_tilt", 0, 1 }, { "weather_sys", 2, 1 } }, { { 1, "KONTUR/mode_rls_avt-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, 0.01 } }, { { 1, "KONTUR/mode_rlsplus_2-1", 343, 8.97, 137, 61.33 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_tilt_antenna", 1, 9.99 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, -9.99 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 3, 2, 0 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "weather_sys", 0, 1 }, { "EFIS_weather_tilt_antenna", 2, 10 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 4, 2, 0 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "EFIS_weather_tilt_antenna", 1, -10 }, { "weather_sys", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "EFIS_weather_tilt_antenna", 459.08, 36.3, 6.86, 17.48, 4, 2, 0 } } },
	{ { { "on", 0, 1 }, { "tcas", 0, 1 }, { "wx_aux", 0, 0 }, { "weather_lit", 2, 1 } }, { { 1, "KONTUR/mode_wx_aux-1", 401, 8.8, 55, 25.5 } } },
	{ { { "on", 0, 1 }, { "tcas", 0, 1 }, { "wx_aux", 2, 0 } }, { { 1, "KONTUR/mode_tcas-1", 328, 8.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 0 } }, { { 1, "KONTUR/km4-1", 6, 206.3, 33, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 1 } }, { { 1, "KONTUR/km8_5-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 2 } }, { { 1, "KONTUR/km20-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 3 } }, { { 1, "KONTUR/km35-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 4 } }, { { 1, "KONTUR/km100-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 5 } }, { { 1, "KONTUR/km200-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 6 } }, { { 1, "KONTUR/km260-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 0 }, { "range", 0, 7 } }, { { 1, "KONTUR/km640-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 0 } }, { { 1, "KONTUR/MILES/km4-1", 6, 206.3, 33, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 1 } }, { { 1, "KONTUR/MILES/km8_5-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 2 } }, { { 1, "KONTUR/MILES/km20-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 3 } }, { { 1, "KONTUR/MILES/km35-1", 6, 206.3, 46, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 4 } }, { { 1, "KONTUR/MILES/km100-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 5 } }, { { 1, "KONTUR/MILES/km200-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 6 } }, { { 1, "KONTUR/MILES/km260-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "dist_mode", 0, 1 }, { "range", 0, 7 } }, { { 1, "KONTUR/MILES/km640-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "taws_mode_set", 2, 1 }, { "taws", 0, 1 }, { "disp_rdy", 2, 1 } }, { { 1, "KONTUR/mode_plan-1", 410, 9.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "taws_mode_set", 2, 1 }, { "taws", 0, 2 }, { "disp_rdy", 2, 1 } }, { { 1, "KONTUR/mode_prof-1", 410, 9.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "taws_mode_set", 2, 1 }, { "disp_rdy", 0, 1 }, { "taws", 2, 1 } }, { { 1, "KONTUR/mode_taws-1", 338, 9.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "EFIS_map_submode", 1, 4 } }, { { 1, "KONTUR/bg_hdg-1", 210, 348.3, 80, 30, 0, 0, 80, 30 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "EFIS_map_submode", 1, 4 }, { "ubs", 0, 0 } }, { { 1, "KONTUR/no_wp_1-1", 217.5, 355.3, 39.5, 11 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "EFIS_map_submode", 1, 4 }, { "ubs", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "course_gmk", 238, 349.3, 14, 25.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 } }, { { 1, "KONTUR/bg_coords-1", 7, 34.3, 133, 51 }, { 3, "TYPE/text-4", "latitude", 13.25, 60.3, 11.08, 19.8 }, { 3, "TYPE/text-4", "longitude", 12.75, 39.3, 10.97, 19.8 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/bg_dtk-1", 6, 309.3, 165, 69, 0, 0, 165, 69 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/MILES/bg_dtk-1", 6, 309.3, 165, 69, 0, 0, 165, 69 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "ubs", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "course_fpu", 73, 333.3, 14, 25.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "ubs", 0, 0 } }, { { 1, "KONTUR/no_wp_1-1", 52.5, 338.3, 39.5, 11 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 0 } }, { { 1, "KONTUR/no_wp_1-1", 52.5, 360.3, 39.5, 11 }, { 1, "KONTUR/no_wp_3-1", 37.5, 317.8, 52.5, 10.5 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "gps_course_degtm", 73, 355.3, 14, 25.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 0 }, { "zbok", 2, 0 } }, { { 1, "KONTUR/INFO/plus_nobg-1", 19.9, 314.2, 16.2, 16.2 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 0 } }, { { 2, "TYPE/dig_type_2-4", "zbok", 63, 311.3, 14, 25.33, 4, 1, 3, { { -1, -1 }, { 1, 1 } } } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 1 }, { "zbok_nm", 2, 0 } }, { { 1, "KONTUR/INFO/plus_nobg-1", 19.9, 314.2, 16.2, 16.2 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "zbok_nm", 63, 311.3, 14, 25.33, 4, 1, 3 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "EFIS_map_submode", 0, 5 } }, { { 1, "KONTUR/bg_dtk_pu-1", 126, 348.3, 43, 30, 0, 0, 43, 30 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/bg_wpt-1", 387, 275.3, 94, 103, 0, 0, 94, 103 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/MILES/bg_wpt-1", 387, 275.3, 94, 103, 0, 0, 94, 103 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 0 } }, { { 1, "KONTUR/no_wp_2-1", 415.67, 335.3, 22.17, 11 }, { 1, "KONTUR/no_wp_2-1", 442.67, 335.3, 22.17, 11 }, { 1, "KONTUR/no_wp_1-1", 395.5, 358.3, 39.5, 11 }, { 1, "KONTUR/no_wp_1-1", 425.5, 358.3, 39.5, 11 }, { 1, "KONTUR/no_wp_2-1", 395.5, 281.3, 20.5, 11 }, { 1, "KONTUR/no_wp_2-1", 439.5, 281.3, 20.5, 11 }, { 1, "KONTUR/no_wp_3-1", 394.5, 305.8, 52.5, 10.5 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 } }, { { 3, "TYPE/text-4", "gps_nav_id", 392.5, 356.3, 13.7, 19.8 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 0 } }, { { 2, "TYPE/dig_type_2-4", "gs_kmh", 441, 329.3, 14, 25.33, 4, 0, 0 }, { 2, "TYPE/dig_type_2-4", "gps_dme_km", 422, 303.3, 14, 25.33, 4, 1, 2 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "dist_mode", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "gs_kts", 441, 329.3, 14, 25.33, 4, 0, 0 }, { 2, "TYPE/dig_type_2-4", "gps_dme_distance_nm", 422, 303.3, 14, 25.33, 4, 1, 2 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "gps_time_mod", 0, 0 } }, { { 2, "TYPE/dig_type_2-4", "gps_dme_hours", 407, 277.3, 14, 25.33, 2, 0, 0 }, { 2, "TYPE/dig_type_2-4", "gps_dme_min", 450, 277.3, 14, 25.33, 2, 0, 0 } } },
	{ { { "on", 0, 1 }, { "taws", 1, 1 }, { "nav", 0, 1 }, { "uns_on", 0, 1 }, { "gps_time_mod", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "gps_dme_hours_eta", 407, 277.3, 14, 25.33, 2, 0, 0 }, { 2, "TYPE/dig_type_2-4", "gps_dme_min_eta", 450, 277.3, 14, 25.33, 2, 0, 0 } } },
	{ { { "on", 0, 1 }, { "EFIS_map_submode", 1, 4 }, { "nav", 0, 0 }, { "fail_left", 1, 0 }, { "ubs", 0, 1 }, { "taws", 0, 0 } }, { { 1, "KONTUR/hdg_deg-1", 267, 364.3, 9, 9 }, { 2, "TYPE/info_type_6-4", "course_gmk", 248, 349.86, 14, 24.22, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 1 } }, { { 1, "KONTUR/NOMODE/no_mode1-1", 6, 123.3, 45, 71 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 2 } }, { { 1, "KONTUR/NOMODE/no_mode2-1", 6, 136.3, 45, 58 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 3 } }, { { 1, "KONTUR/NOMODE/no_mode3-1", 6, 136.3, 45, 58 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 4 } }, { { 1, "KONTUR/NOMODE/no_mode4-1", 6, 136.3, 45, 58 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 5 } }, { { 1, "KONTUR/NOMODE/no_mode5-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 6 } }, { { 1, "KONTUR/NOMODE/no_mode6-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 7 } }, { { 1, "KONTUR/NOMODE/no_mode7-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 8 } }, { { 1, "KONTUR/NOMODE/no_mode8-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 9 } }, { { 1, "KONTUR/NOMODE/no_mode9-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 10 } }, { { 1, "KONTUR/NOMODE/no_mode10-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 11 } }, { { 1, "KONTUR/NOMODE/no_mode11-1", 6, 161.3, 45, 33 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 12 } }, { { 1, "KONTUR/NOMODE/no_mode12-1", 6, 161.3, 45, 33 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 13 } }, { { 1, "KONTUR/NOMODE/no_mode13-1", 6, 161.3, 45, 33 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 15 } }, { { 1, "KONTUR/NOMODE/no_mode15-1", 6, 109.3, 45, 85 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 16 } }, { { 1, "KONTUR/NOMODE/no_mode16-1", 6, 122.3, 45, 72 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 17 } }, { { 1, "KONTUR/NOMODE/no_mode17-1", 6, 122.3, 45, 72 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 18 } }, { { 1, "KONTUR/NOMODE/no_mode18-1", 6, 122.3, 45, 72 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 19 } }, { { 1, "KONTUR/NOMODE/no_mode19-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 20 } }, { { 1, "KONTUR/NOMODE/no_mode20-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 21 } }, { { 1, "KONTUR/NOMODE/no_mode21-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 22 } }, { { 1, "KONTUR/NOMODE/no_mode22-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 23 } }, { { 1, "KONTUR/NOMODE/no_mode23-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 24 } }, { { 1, "KONTUR/NOMODE/no_mode24-1", 6, 134.3, 45, 60 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 25 } }, { { 1, "KONTUR/NOMODE/no_mode25-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 26 } }, { { 1, "KONTUR/NOMODE/no_mode26-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 27 } }, { { 1, "KONTUR/NOMODE/no_mode27-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 28 } }, { { 1, "KONTUR/NOMODE/no_mode28-1", 6, 148.3, 45, 46 } } },
	{ { { "on", 0, 1 }, { "nodata", 0, 14 } }, { { 1, "KONTUR/NOMODE/no_mode14-1", 6, 161.3, 45, 33 } } },
	{ { { "on", 0, 1 }, { "disp_rdy", 0, 0 }, { "taws", 2, 1 } }, { { 1, "KONTUR/km_notaws-1", 6, 206.3, 58, 54 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 2, 2 } }, { { 1, "KONTUR/MENU/mode_enter-1", 409, 182.8, 70, 25.5 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 } }, { { 1, "KONTUR/MENU/bg1-1", 78, 183.3, 322.86, 86 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav", 0, 1 } }, { { 1, "KONTUR/MENU/bg2-1", 78, 155.44, 322.86, 35.86 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/MENU/dist1-1", 89, 188.28, 307.86, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/MENU/dist2-1", 89, 188.28, 307.86, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 } }, { { 2, "TYPE/dig_type_bl-4", "button_lights", 361, 216.3, 13, 21.33, 2, 0, 0, { { 0, 0 }, { 0.9, 9 }, { 1, 9 } } } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav", 0, 1 }, { "gps_time_mod", 0, 0 } }, { { 1, "KONTUR/MENU/time2-1", 346, 164.28, 39.36, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav", 0, 1 }, { "gps_time_mod", 0, 1 } }, { { 1, "KONTUR/MENU/time1-1", 346, 164.28, 39.36, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 1 } }, { { 1, "KONTUR/MENU/h_light1-1", 89, 213.28, 307.86, 24.02 }, { 2, "TYPE/dig_type-4", "button_lights", 361, 216.3, 13, 21.33, 2, 0, 0, { { 0, 0 }, { 0.9, 9 }, { 1, 9 } } } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 2 }, { "dist_mode", 0, 1 } }, { { 1, "KONTUR/MENU/h_light2-1", 89, 188.28, 307.86, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 2 }, { "dist_mode", 0, 0 } }, { { 1, "KONTUR/MENU/h_light3-1", 89, 188.28, 307.86, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 3 } }, { { 1, "KONTUR/MENU/h_light4-1", 89, 164.28, 307.86, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 3 }, { "gps_time_mod", 0, 0 } }, { { 1, "KONTUR/MENU/time_hl2-1", 346, 164.28, 39.36, 24.02 } } },
	{ { { "on", 0, 1 }, { "nav_menu", 2, 1 }, { "nav_menu", 0, 3 }, { "gps_time_mod", 0, 1 } }, { { 1, "KONTUR/MENU/time_hl1-1", 346, 164.28, 39.36, 24.02 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 10 } }, { { 1, "KONTUR/TAWS/check-alt-1", 63, 35.95, 364, 35.7 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 12 } }, { { 1, "KONTUR/TAWS/dontsink-1", 98, 337.35, 294, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 13 } }, { { 1, "KONTUR/TAWS/gs-1", 142.25, 337.35, 206.5, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 9 } }, { { 1, "KONTUR/TAWS/lowflaps-1", 66.5, 337.35, 357, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 8 } }, { { 1, "KONTUR/TAWS/lowgear-1", 101.5, 337.35, 287, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 6 } }, { { 1, "KONTUR/TAWS/lowterr-1", 103.75, 338.05, 283.5, 31.5 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 1 } }, { { 1, "KONTUR/TAWS/pull_up-1", 122.5, 337.35, 245, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 3 } }, { { 1, "KONTUR/TAWS/pull_up-1", 122.5, 337.35, 245, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 11 } }, { { 1, "KONTUR/TAWS/sinkrate-1", 77, 337.35, 336, 32.9 } } },
	{ { { "on", 0, 1 }, { "traffic_det", 2, 1 } }, { { 1, "KONTUR/trafficallert-1", 73.5, 337.35, 343, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 4 } }, { { 1, "KONTUR/TAWS/terrain-1", 105, 337.35, 280, 32.9 } } },
	{ { { "on", 0, 1 }, { "tcas", 2, 1 }, { "tcas_screen_mode", 0, 100 } }, { { 1, "KONTUR/no_tcas-1", 16.1, 334.4, 457.8, 37.8 } } },
	{ { { "on", 0, 1 }, { "tcas", 2, 1 }, { "tcas_pwr", 0, 0 } }, { { 1, "KONTUR/no_tcas-1", 16.1, 334.4, 457.8, 37.8 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 0, 0 } }, { { 1, "KONTUR/no_taws-1", 16.1, 334.4, 457.8, 37.8 } } },
	{ { { "on", 0, 1 }, { "taws", 2, 1 }, { "taws_mode_set", 0, 4 } }, { { 1, "KONTUR/no_taws-1", 16.1, 334.4, 457.8, 37.8 } } },
	{ { { "on", 0, 1 }, { "wx", 2, 1 }, { "weather_lit", 0, 0 } }, { { 1, "KONTUR/no_rls-1", 138.75, 337.35, 213.5, 32.9 } } },
	{ { { "on", 0, 1 }, { "taws_message", 0, 5 } }, { { 1, "KONTUR/TAWS/terrainahead-1", 73.5, 337.35, 343, 32.9 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 1 } }, { { 1, "KONTUR/INFO/bg_info_1-1", 2.5, 0, 484, 378.3, 0, 1, 506, 392 }, { 2, "TYPE/dig_type-4", "altitude", 163.25, 165.3, 11.75, 23.33, 5, 0, 0 }, { 2, "TYPE/dig_type-4", "gs_kmh", 168.08, 143.3, 12.36, 23.33, 4, 0, 0 }, { 2, "TYPE/dig_type_2-4", "ground_track_mag_pilot", 173.75, 120.3, 12.92, 23.33, 3, 0, 0 }, { 2, "TYPE/dig_type_2-4", "zulu_time_hours", 128.75, 259.3, 12.58, 26.33, 2, 0, 0 }, { 2, "TYPE/dig_type_2-4", "zulu_time_minutes", 167.75, 259.3, 12.58, 26.33, 2, 0, 0 }, { 2, "TYPE/dig_type_2-4", "zulu_time_seconds", 202.75, 259.3, 12.58, 26.33, 2, 0, 0 }, { 3, "TYPE/text-4", "latitude", 116.25, 236.3, 12.53, 19.8 }, { 3, "TYPE/text-4", "longitude", 116.11, 215.3, 12.44, 19.8 }, { 2, "TYPE/dig_type_2-4", "fms_distance_to_tod_pilot", 358.75, 162.3, 11.58, 23.33, 4, 1, 4 }, { 2, "TYPE/dig_type_2-4", "fms_distance_to_tod_pilot", 358.75, 138.3, 11.58, 23.33, 4, 1, 4 }, { 1, "KONTUR/INFO/mode_gr-1", 331, 206.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 1 }, { "onground_any", 0, 0 }, { "flap_handle_deploy_ratio", 1, 0.74 } }, { { 1, "KONTUR/INFO/mode_fl-1", 331, 206.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 1 }, { "onground_any", 0, 0 }, { "flap_handle_deploy_ratio", 2, 0.75 } }, { { 1, "KONTUR/INFO/mode_ld-1", 329, 206.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 2 } }, { { 1, "KONTUR/INFO/bg_info_2-1", 2.5, 0, 484, 378.3, 0, 1, 506, 392 }, { 3, "TYPE/textgr-4", "acf_ICAO", 159, 239.3, 13.7, 19.8 }, { 2, "TYPE/info_type_4-4", "hobbs_time_hours", 415.75, 348.3, 11.58, 23.33, 5, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 } }, { { 1, "KONTUR/INFO/bg_info-1", 2.5, 0, 484, 378.3, 0, 1, 506, 392 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "rv_on", 0, 0 } }, { { 1, "KONTUR/INFO/mtr_blue-1", 209.5, 327.3, 17.5, 18 }, { 2, "TYPE/blue_type-4", "radioalt", 188.75, 326.3, 11.58, 23.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "rv_on", 0, 1 }, { "radioalt", 1, 779.98999 } }, { { 1, "KONTUR/INFO/mtr_white-1", 209.5, 327.3, 17.5, 18 }, { 2, "TYPE/dig_type-4", "radioalt", 188.75, 326.3, 11.58, 23.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "rv_on", 0, 1 }, { "radioalt", 2, 780 } }, { { 1, "KONTUR/INFO/mtr_purp-1", 209.5, 327.3, 17.5, 18 }, { 2, "TYPE/info_type_2-4", "radioalt", 188.75, 326.3, 11.58, 23.33, 3, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "vbe_on", 0, 0 } }, { { 1, "KONTUR/INFO/mtr_blue-1", 209.5, 305.3, 17.5, 18 }, { 2, "TYPE/blue_type-4", "vbe_on", 176.75, 304.3, 11.58, 23.33, 5, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "vbe_on", 0, 1 } }, { { 1, "KONTUR/INFO/mtr_white-1", 209.5, 305.3, 17.5, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "vbe_on", 0, 1 }, { "vbe_alt", 1, -0.01 } }, { { 2, "TYPE/dig_type-4", "vbe_alt", 176.75, 304.3, 11.58, 23.33, 5, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "vbe_on", 0, 1 }, { "vbe_alt", 2, 0 } }, { { 2, "TYPE/dig_type_5-4", "vbe_alt", 176.75, 304.3, 11.58, 23.33, 5, 0, 0, { { 0, 0 }, { 20000, -20000 } } } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "var_on", 0, 1 } }, { { 1, "KONTUR/INFO/mps_white-1", 211.5, 283.3, 39.5, 18 }, { 2, "TYPE/info_type_1-4", "vvi_left", 179.75, 281.3, 11.58, 23.33, 4, 2, 4, { { 0, 0 }, { 100, 100 } } } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "var_on", 0, 0 } }, { { 1, "KONTUR/INFO/mps_blue-1", 211.5, 283.3, 39.5, 18 }, { 2, "TYPE/info_type_3-4", "var_on", 179.75, 281.3, 11.58, 23.33, 4, 2, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "svs_on", 0, 1 } }, { { 1, "KONTUR/INFO/c_white-1", 213.5, 238.3, 17.5, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "svs_on", 0, 1 }, { "outside_air_temp_deg", 2, 1 } }, { { 1, "KONTUR/INFO/plus-1", 164.5, 238.3, 17.5, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "svs_on", 0, 1 } }, { { 2, "TYPE/info_type_1-4", "machno", 185.75, 259.3, 11.58, 23.33, 3, 2, 4 }, { 2, "TYPE/dig_type-4", "outside_air_temp_deg", 194.75, 237.3, 11.58, 23.33, 2, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "svs_on", 0, 0 } }, { { 1, "KONTUR/INFO/c_blue-1", 213.5, 238.3, 17.5, 18 }, { 2, "TYPE/info_type_3-4", "svs_on", 185.75, 259.3, 11.58, 23.33, 3, 2, 4 }, { 2, "TYPE/blue_type-4", "svs_on", 194.75, 237.3, 11.58, 23.33, 2, 0, 0 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "var_on", 0, 1 }, { "radioalt", 1, 779.98999 } }, { { 1, "KONTUR/INFO/mps_white-1", 211.5, 217.3, 39.5, 18 }, { 2, "TYPE/info_type_1-4", "vvi_rv", 179.75, 215.3, 11.58, 23.33, 4, 2, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "var_on", 0, 1 }, { "radioalt", 2, 780 } }, { { 1, "KONTUR/INFO/mps_blue-1", 211.5, 217.3, 39.5, 18 }, { 2, "TYPE/info_type_3-4", "vvi_rv", 179.75, 215.3, 11.58, 23.33, 4, 2, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "var_on", 0, 0 } }, { { 1, "KONTUR/INFO/mps_blue-1", 211.5, 217.3, 39.5, 18 }, { 2, "TYPE/info_type_3-4", "vvi_rv", 179.75, 215.3, 11.58, 23.33, 4, 2, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "onground_any", 0, 1 } }, { { 1, "KONTUR/INFO/green-1", 272, 328.3, 18, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 1, 3 }, { "taws_mode_set", 2, 1 }, { "phase", 0, 1 } }, { { 1, "KONTUR/INFO/mode_gr-1", 164, 191.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 1, 3 }, { "taws_mode_set", 2, 1 }, { "phase", 1, 4 }, { "phase", 2, 3 } }, { { 1, "KONTUR/INFO/mode_ld-1", 166, 191.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 1, 3 }, { "taws_mode_set", 2, 1 }, { "phase", 0, 5 } }, { { 1, "KONTUR/INFO/mode_ga-1", 165, 191.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 1, 3 }, { "taws_mode_set", 2, 1 }, { "phase", 0, 0 } }, { { 1, "KONTUR/INFO/mode_gnd-1", 165, 191.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 1, 3 }, { "taws_mode_set", 2, 1 }, { "phase", 0, 2 } }, { { 1, "KONTUR/INFO/mode_fl-1", 165, 191.3, 70, 25 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 0, 0 } }, { { 1, "KONTUR/INFO/no_taws-1", 167.5, 193.3, 69.5, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "taws_mode_set", 0, 4 } }, { { 1, "KONTUR/INFO/no_taws-1", 167.5, 193.3, 69.5, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "crs_fl", 0, 0 } }, { { 2, "TYPE/info_type_5-4", "crs_fl", 190.75, 171.3, 11.58, 23.33, 4, 3, 4 }, { 2, "TYPE/info_type_5-4", "RXP", 222.75, 171.3, 11.58, 23.33, 1, 0, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "crs_fl", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "RXP", 222.75, 171.3, 11.58, 23.33, 1, 0, 4 }, { 2, "TYPE/dig_type_2-4", "crs_diff", 190.75, 171.3, 11.58, 23.33, 4, 3, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "gs_fl", 0, 0 } }, { { 2, "TYPE/info_type_5-4", "gs_fl", 190.75, 145.3, 11.58, 23.33, 4, 3, 4 }, { 2, "TYPE/info_type_5-4", "RXP", 222.75, 145.3, 11.58, 23.33, 1, 0, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "gs_fl", 0, 1 } }, { { 2, "TYPE/dig_type_2-4", "RXP", 222.75, 145.3, 11.58, 23.33, 1, 0, 5 }, { 2, "TYPE/dig_type_2-4", "gs_diff", 190.75, 145.3, 11.58, 23.33, 4, 3, 4 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "gears_green_front", 2, 0.7 } }, { { 1, "KONTUR/INFO/green-1", 272, 306.3, 18, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "flap_handle_deploy_ratio", 2, 0.75 } }, { { 1, "KONTUR/INFO/green-1", 272, 284.3, 18, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "vbe_press_left", 0, 1013 } }, { { 1, "KONTUR/INFO/green-1", 272, 262.3, 18, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "crs_fl", 0, 1 } }, { { 1, "KONTUR/INFO/green-1", 272, 240.3, 18, 18 } } },
	{ { { "on", 0, 1 }, { "info_page", 2, 1 }, { "info_page", 0, 3 }, { "gs_fl", 0, 1 } }, { { 1, "KONTUR/INFO/green-1", 272, 218.3, 18, 18 } } },
	{ { { "test", 2, 1 } }, { { 1, "KONTUR/bg_test-1", 0, 0.3, 486.5, 378, 7, 0, 497, 394 } } },
	{ { { "test", 2, 1 }, { "test", 2, 2 } }, { { 1, "KONTUR/test_ok-1", 434, 147.3, 46, 54 } } },
	{ { { "test", 2, 1 }, { "test", 2, 3 } }, { { 1, "KONTUR/test_ok-1", 434, 119.3, 46, 54 } } },
	{ { { "test", 2, 1 }, { "sin_wave_2", 2, 0 } }, { { 1, "KONTUR/test_rad1-1", 2, 51.3, 220, 213.86 } } },
	{ { { "test", 2, 1 }, { "sin_wave_2", 1, 0 } }, { { 1, "KONTUR/test_rad2-1", 1.89, 51.3, 220, 213.82 } } },
	{ { { "test", 2, 1 }, { "test", 2, 5 } }, { { 1, "KONTUR/test_gl-1", 0, 19.3, 486.5, 60, 1, 0, 506, 66 } } },
	{ { { "test", 2, 1 }, { "test", 2, 4 } }, { { 1, "KONTUR/test_ok-1", 434, 91.3, 46, 54 } } },
}
