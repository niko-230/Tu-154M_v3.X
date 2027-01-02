-- The tablet (EFB): power, battery, pages, load and fuel, calculations, keyboard, AviTab.
-- 2026-12-24: moved here from xtlua (T154.ipad, T154.ipad_s), same values, commands and formulas.
-- What the screen shows is drawn by X-Plane from tu154.acf; this file makes the values behind it.

defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- 0 in pause

local EFB = "tu154m/custom/t154_efb/"
local values = {}

-- values of the tablet itself: name in this file = name after EFB
for _, name in ipairs({ "page", "power", "power_lit", "timer_start", "power_btn", "enabled", "battery_q", "cable_connect", "charging", "efb_power_mode",
	"popup_1", "popup_2", "popup_3", "popup_4", "popup_5", "popup_6", "popup_7", "popup_8", "popup_9", "popup_folder", "popup_browser",
	"kbp_popup", "kbp_select", "year", "ground_veh_type",
	"pass_count", "pass_weight", "cargo_weight", "commerc_weight", "empty_weight", "nofuel_weight", "fuel_weight", "takeoff_weight", "landing_weight",
	"cax_to", "cax_nf", "fc_wind_corr", "fc_wind_corr_kts", "fc_wind_corr_alt", "fc_wind_corr_alt_kts", "fc_full", "fc_main", "fc_alt", "fc_ete_h", "fc_ete_m",
	"length_razb_15", "length_razb_28", "clean_speed", "des_distance_md", "des_distance_mkr", "show_des_calc_notify",
	"qfe_elev", "qfe_elev_m", "qfe_qnh", "qfe_mmhg", "qfe_hpa", "qfe_inhg", "fork_result" }) do
	values[name] = globalPropertyf(EFB .. name)
end
for name, source in pairs({
	-- load and fuel of the plane
	cargo_1 = "cargo_1", cargo_2 = "cargo_2", kitchens = "kitchens", various = "various",
	pax_1 = "zone_1", pax_2 = "zone_2", pax_3 = "zone_4", pax_4 = "zone_5", pax_5 = "zone_6",
	tank_1 = "tank_1", tank_2L = "tank_2L", tank_2R = "tank_2R", tank_3L = "tank_3L", tank_3R = "tank_3R", tank_4 = "tank_4",
	-- fuel page: distance km, level FL, reserves kg
	nav_fuel = "nav_fuel", taxi_fuel = "taxi_fuel", main_dist = "main_dist", main_fl = "main_fl", alt_dist = "alt_dist", alt_fl = "alt_fl",
}) do
	values[name] = globalPropertyi("tu154b2/custom/payload/" .. source)
end
for _, name in ipairs({ "main_dist_nm", "main_fl_meters", "alt_dist_nm", "alt_fl_meters", "remove_all_gnd" }) do
	values[name] = globalPropertyf("tu154m/custom/payload/" .. name)
end
-- doors and ground equipment, all of them are cleared by "remove all"
local ground_items = {
	globalProperty("sim/cockpit2/switches/custom_slider_on[0]"), globalProperty("sim/cockpit2/switches/custom_slider_on[1]"), -- cockpit windows
	globalProperty("sim/cockpit2/switches/custom_slider_on[2]"), globalProperty("sim/cockpit2/switches/custom_slider_on[3]"), -- cargo doors
	globalProperty("sim/cockpit2/switches/custom_slider_on[4]"), globalProperty("sim/cockpit2/switches/custom_slider_on[5]"), -- passenger doors
	globalProperty("sim/cockpit2/switches/custom_slider_on[6]"), -- galley door
}
for _, name in ipairs({ "ladder_1_call", "ladder_2_call", "sensors_caps", "gear_blocks", "engine_caps", "gpu_present", "fuel_tanker_call", "catering_call" }) do
	ground_items[#ground_items + 1] = globalPropertyi("tu154b2/custom/anim/" .. name)
end
for name, property in pairs({
	bus36_l = globalPropertyf("tu154b2/custom/elec/bus36_volt_left"), bus36_r = globalPropertyf("tu154b2/custom/elec/bus36_volt_right"),
	volume = globalPropertyi("tu154b2/custom/sounds_voulme"), failures = globalPropertyi("tu154b2/custom/failures/failures_enabled"),
	hide_mil = globalPropertyf("tu154m/custom/t154cfg/hide_mil"), hide_civ = globalPropertyf("tu154m/custom/t154cfg/hide_civ"), hide_def = globalPropertyf("tu154m/custom/t154cfg/hide_def"),
	vr_15 = globalPropertyf("tu154b2/custom/speeds/vr_15"), vr_28 = globalPropertyf("tu154b2/custom/speeds/vr_28"), v2_15 = globalPropertyf("tu154b2/custom/speeds/v2_15"),
	weight = globalPropertyf("tu154b2/custom/misc/weight_actual"),
	acf_empty = globalPropertyf("sim/aircraft/weight/acf_m_empty"), cg = globalPropertyf("sim/cockpit2/gauges/indicators/CG_indicator"),
	height = globalPropertyf("sim/flightmodel/position/y_agl"), gs = globalPropertyf("sim/flightmodel/position/groundspeed"),
	tas = globalPropertyf("sim/flightmodel2/position/true_airspeed"),
	brightness = globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[19]"),
}) do
	values[name] = property
end
local stations, tanks = {}, {}
for i = 0, 8 do stations[i] = globalProperty("sim/flightmodel/weight/m_stations[" .. i .. "]") end
for i = 0, 5 do tanks[i] = globalProperty("sim/flightmodel/weight/m_fuel[" .. i .. "]") end

-- d.name reads the value, d.name = x writes it
local d = setmetatable({}, {
	__index = function(_, name) return get(values[name]) end,
	__newindex = function(_, name, value) set(values[name], value) end,
})

d.taxi_fuel = 500
d.nav_fuel = 2000
d.battery_q = math.random(30, 100)
d.year = os.date("*t").year

---------------------------------------------------------------------------------------------------
-- load and fuel
---------------------------------------------------------------------------------------------------
local function round_down(x) return math.floor(x * 0.1) * 10 end

-- spread the fuel over the tanks: 1, then 3, then 2 and 3 together, then 2, the rest in 4
local function fill_tanks(fuel)
	if fuel <= 0 then return end
	local t1, t2, t3, t4 = 0, 0, 0, 0
	if fuel <= 3300 then
		t1 = fuel
	else
		t1, fuel = 3300, fuel - 3300
		if fuel <= 3450 then
			t3 = round_down(fuel / 2)
		else
			fuel = fuel - 3450
			if fuel <= 14800 then
				t2 = round_down(fuel / 4)
				t3 = 1725 + t2
			else
				t3, fuel = 5405, fuel - 14800
				if fuel <= 11600 then
					t2 = 3700 + round_down(fuel / 2)
				else
					t2, t4 = 9500, fuel - 11600
				end
			end
		end
	end
	d.tank_1, d.tank_4 = t1, t4
	d.tank_2L, d.tank_2R, d.tank_3L, d.tank_3R = t2, t2, t3, t3
end

local function units()
	d.main_dist_nm = round_down(d.main_dist * 0.539957)
	d.alt_dist_nm = round_down(d.alt_dist * 0.539957)
	d.main_fl_meters = round_down(d.main_fl * 100 * 0.3048)
	d.alt_fl_meters = round_down(d.alt_fl * 100 * 0.3048)
	d.fc_wind_corr_kts = round_down(d.fc_wind_corr * 0.539957)
	d.fc_wind_corr_alt_kts = round_down(d.fc_wind_corr_alt * 0.539957)
end

-- ============================================================================================
-- 2026-10-08: FUEL PLANNING BY THE Tu-154M BOOK (РЛЭ Ту-154М, кн.1, разд. 3.1.4 и 7.5)
--  * Trip fuel / time / wind correction / compensation fuel: tables 3.1.4.1, regime МД,
--    FL 9600-12100 m, 500-5000 km (include 600 kg take-off + 600 kg approach & landing).
--  * Below 9600 m (no book tables): average M burn 5250 kg/h + 1200 kg take-off/landing.
--  * Alternate reserve РЗТ: table 3.1.4.2 (incl. go-around, transit, 30 min holding),
--    by distance to alternate and landing mass 70/75/80 t.
--  * Compensation reserve КЗТ: book column, >= 3% of trip fuel; the EFB "nav fuel" field is
--    used if larger. РЗТ + КЗТ >= 5000 kg (7.5.3 note 2). Taxi = EFB taxi field (book: 500 kg).
-- ============================================================================================
local FLS  = {9600, 10100, 10600, 11100, 11600, 12100}
local BOOK = { -- per FL: fuel kg, wind corr kg per 30 km/h, КЗТ kg, time h at 500..5000 km
  [9600]  = {f={4600,7400,10300,13250,16200,19250,22050,24700,27300,29900}, w={50,150,250,400,500,600,600,700,750,850}, k={150,200,300,400,500,600,650,750,800,900}, t={0.89,1.46,2.03,2.60,3.17,3.74,4.31,4.88,5.46,6.04}},
  [10100] = {f={4600,7300,10100,12900,15800,18750,21550,24150,26650,29150}, w={50,150,250,350,450,600,600,700,750,850}, k={150,200,300,400,450,550,650,750,800,900}, t={0.89,1.47,2.04,2.61,3.18,3.75,4.32,4.89,5.46,6.03}},
  [10600] = {f={4600,7200,9900,12650,15500,18350,21050,23600,26050,28450}, w={50,150,250,350,450,550,600,650,750,800}, k={150,200,300,400,450,550,650,700,800,850}, t={0.89,1.47,2.04,2.62,3.19,3.76,4.33,4.91,5.48,6.06}},
  [11100] = {f={4600,7150,9750,12450,15200,18000,20700,23150,25550,27900}, w={50,150,250,350,450,550,550,650,700,750}, k={150,200,300,350,450,550,600,700,750,850}, t={0.89,1.47,2.04,2.61,3.19,3.76,4.33,4.90,5.48,6.06}},
  [11600] = {f={4550,7050,9650,12250,14950,17700,20450,22800,25150,27500}, w={50,150,250,350,450,550,600,600,700,750}, k={150,200,300,350,450,550,600,700,750,800}, t={0.90,1.47,2.04,2.61,3.18,3.75,4.32,4.89,5.46,6.04}},
  [12100] = {f={4550,7000,9550,12100,14750,17500,20200,22550,24850,27050}, w={50,150,250,300,400,550,550,600,650,700}, k={150,200,300,350,450,500,600,700,750,800}, t={0.90,1.47,2.04,2.61,3.18,3.75,4.32,4.89,5.46,6.03}},
}
-- РЗТ (3.1.4.2): distance to alternate km -> reserve kg at landing mass 70 / 75 / 80 t
local RZT_D = {100,150,200,300,400,500,600,700,800,900,1000,1100,1200,1300,1400,1500}
local RZT = {
  {3850,4050,4300,4700,5150,5550,5950,6400,6800,7250,7650,8050,8450,8850,9300,9700},
  {4000,4250,4450,4900,5350,5800,6250,6650,7100,7550,7950,8400,8800,9250,9700,10100},
  {4200,4450,4650,5100,5500,6000,6500,6950,7400,7850,8350,8750,9200,9700,10100,10550},
}
local function by_dist(tbl, d, zero) -- tables are at 500,1000..5000 km
    if d <= 500 then return zero + (tbl[1] - zero) * math.max(d, 0) / 500 end
    local i = math.min(math.floor(d / 500), 9)
    local x = (d - i * 500) / 500
    return tbl[i] + (tbl[i+1] - tbl[i]) * x            -- also extrapolates past 5000 km
end
local function book_at(fl_m, key, d, zero)
    if fl_m <= FLS[1] then return by_dist(BOOK[FLS[1]][key], d, zero) end
    if fl_m >= FLS[6] then return by_dist(BOOK[FLS[6]][key], d, zero) end
    for i = 1, 5 do
        if fl_m <= FLS[i+1] then
            local a = by_dist(BOOK[FLS[i]][key], d, zero)
            local b = by_dist(BOOK[FLS[i+1]][key], d, zero)
            return a + (b - a) * (fl_m - FLS[i]) / (FLS[i+1] - FLS[i])
        end
    end
end
local function interp(xs, ys, x)
    if x <= xs[1] then return ys[1] end                  -- book: 100 km and less
    for i = 1, #xs - 1 do
        if x <= xs[i+1] then return ys[i] + (ys[i+1] - ys[i]) * (x - xs[i]) / (xs[i+1] - xs[i]) end
    end
    local n = #xs
    return ys[n] + (ys[n] - ys[n-1]) * (x - xs[n]) / (xs[n] - xs[n-1])
end

local function fuel_plan()
	local dist = math.max(d.main_dist, 0)         -- km
	local fl_m = d.main_fl * 100 * 0.3048         -- FL -> metres
	local wind = d.fc_wind_corr                   -- km/h, + = tailwind
	local trip, kzt, hours
	if fl_m >= 9600 - 1 then
		trip  = book_at(fl_m, "f", dist, 1200) - (wind / 30) * book_at(fl_m, "w", dist, 0)
		kzt   = book_at(fl_m, "k", dist, 0)
		hours = book_at(fl_m, "t", dist, 0)
		local tas = (hours > 0.2) and (dist / hours) or 800
		hours = hours * tas / math.max(tas + wind, 200)
	else
		local gs = math.max(math.min(d.main_fl * 3, 900) + wind, 200)
		hours = dist / gs + 0.2                   -- + take-off and approach time
		trip  = 1200 + 5250 * dist / gs
		kzt   = 0
	end
	kzt = math.max(kzt, trip * 0.03, d.nav_fuel)

	-- landing mass at destination for the РЗТ table (zero-fuel + reserves), t
	local nofuel = d.nofuel_weight
	local lm = (nofuel + 6000) / 1000
	local w = math.max(0, math.min(2, (lm - 70) / 5))
	local i0 = math.min(math.floor(w), 1)
	local alt_dist = d.alt_dist
	local rzt_a = interp(RZT_D, RZT[i0+1], alt_dist)
	local rzt_b = interp(RZT_D, RZT[i0+2], alt_dist)
	local rzt = rzt_a + (rzt_b - rzt_a) * (w - i0)
	rzt = rzt - (d.fc_wind_corr_alt / 30) * 0.17 * alt_dist   -- book-style wind effect
	if rzt + kzt < 5000 then kzt = 5000 - rzt end

	local fuel_main, fuel_alt, taxi = math.ceil(trip * 0.01) * 100, math.ceil(rzt * 0.01) * 100, d.taxi_fuel
	local full = math.max(12750, math.min(39750, fuel_main + fuel_alt + math.ceil(kzt * 0.01) * 100 + taxi))
	d.fc_main, d.fc_alt, d.fc_full = fuel_main, fuel_alt, full
	d.fc_ete_h = math.floor(hours)
	d.fc_ete_m = math.floor((hours - math.floor(hours)) * 60)
	d.landing_weight = nofuel + full - fuel_main - taxi
end

-- 2026-10-07: loading-page CG calculated from THIS aircraft's tu154.acf (M masses/positions). Same physics X-Plane uses:
-- empty mass at acf/_cgZ, payload stations at acf/_fixed_ref, fuel at acf/_tank_xyz (all in ft).
-- The result is anchored to X-Plane's live CG (CG_indicator) and converted with the SAME formula as the
-- Расчеты page (palette_2d.lua: CG_indicator*100/5.28+47.5), so after loading, cax_to == Расчеты CG.
local FT = 0.3048
local EMPTY_Z = 73.70 * FT                                   -- acf/_cgZ (2026-10-27: B value 47.5% MAC, was 71.11)
local ST_Z = { 39.52, 82.40, 33.65, 34.08, 16.00, 29.25, 57.88, 76.34, 88.87 } -- acf/_fixed_ref 0..8 (z)
local TK_Z = { 67.22, 60.99, 66.73, 66.73, 80.84, 80.84 }    -- acf/_tank_xyz 0..5 (z): tank1, tank4, 2R, 2L, 3R, 3L
local PAX, EQUIPMENT = 75, 1090 -- kg

local function payload()
	local pax = { d.pax_1, d.pax_2, d.pax_3, d.pax_4, d.pax_5 }
	local cargo_1, cargo_2, kitchens = d.cargo_1, d.cargo_2, d.kitchens
	local fuel = { d.tank_1, d.tank_4, d.tank_2R, d.tank_2L, d.tank_3R, d.tank_3L }

	-- centre of gravity: what the flight model has now ...
	local empty = d.acf_empty
	local m_now, mom_now = empty, empty * EMPTY_Z
	for i = 0, 8 do
		local m = get(stations[i])
		m_now = m_now + m
		mom_now = mom_now + m * ST_Z[i + 1] * FT
	end
	for i = 0, 5 do
		local m = get(tanks[i])
		m_now = m_now + m
		mom_now = mom_now + m * TK_Z[i + 1] * FT
	end
	if m_now > 1000 then
		local offset = d.cg - mom_now / m_now               -- ties our model to X-Plane's own CG
		-- ... and with the load planned on the tablet
		local st = { cargo_1, cargo_2, kitchens, get(stations[3]), pax[1] * PAX, pax[2] * PAX, pax[3] * PAX, pax[4] * PAX, pax[5] * PAX }
		local m, mom = empty, empty * EMPTY_Z
		for i = 1, 9 do
			m = m + st[i]
			mom = mom + st[i] * ST_Z[i] * FT
		end
		d.cax_nf = (mom / m + offset) * 100 / 5.28 + 47.5   -- 2026-10-27: acf/_cgZ at 47.5% MAC (B)
		for i = 1, 6 do
			m = m + fuel[i]
			mom = mom + fuel[i] * TK_Z[i] * FT
		end
		d.cax_to = (mom / m + offset) * 100 / 5.28 + 47.5
	end

	local count = pax[1] + pax[2] + pax[3] + pax[4] + pax[5]
	local commercial = count * PAX + cargo_1 + cargo_2
	local empty_weight = 55000 + kitchens + EQUIPMENT        -- 2026-10-08: Tu-154M empty weight 55 t (was acf_m_empty)
	local fuel_weight = fuel[1] + fuel[2] + fuel[3] + fuel[4] + fuel[5] + fuel[6]
	d.pass_count, d.pass_weight, d.cargo_weight = count, count * PAX, cargo_1 + cargo_2
	d.commerc_weight, d.empty_weight, d.nofuel_weight = commercial, empty_weight, empty_weight + commercial
	d.fuel_weight, d.takeoff_weight = fuel_weight, empty_weight + commercial + fuel_weight
end

---------------------------------------------------------------------------------------------------
-- take-off, landing, descent, QFE
---------------------------------------------------------------------------------------------------
-- 2026-10-08: approach speeds from Tu-154M РЛЭ Fig. 7.7.1 (linear in landing mass, km/h IAS), rounded to the nearest 5 km/h:
-- flaps, speed at 60 t, + for each t
local APPROACH = { { 0, 318.0, 2.410 }, { 15, 250.3, 1.854 }, { 28, 236.2, 1.777 }, { 36, 232.1, 1.715 }, { 45, 229.6, 1.681 } }
for _, a in ipairs(APPROACH) do
	a.speed, a.run = globalPropertyf(EFB .. "vapp_" .. a[1]), globalPropertyf(EFB .. "probeg_" .. a[1])
end
local function run_length(speed, deceleration) -- km/h -> m
	return math.ceil((speed * 0.277778) * (speed * 0.277778) / (2 * deceleration * 0.02) * 0.01) * 10
end
local function takeoff_and_landing()
	local mass = d.weight / 1000 - 60
	for _, a in ipairs(APPROACH) do
		local speed = math.floor((a[2] + a[3] * mass) / 5 + 0.5) * 5
		set(a.speed, speed)
		set(a.run, run_length(speed, 11.8))
	end
	d.clean_speed = d.v2_15 * 1.32
	d.length_razb_15 = run_length(d.vr_15, 9.8)
	d.length_razb_28 = run_length(d.vr_28, 9.8)
end

local function qfe()
	local hpa = d.qfe_qnh - d.qfe_elev / 27
	d.qfe_elev_m = d.qfe_elev * 0.3048
	d.qfe_hpa, d.qfe_inhg, d.qfe_mmhg = hpa, hpa * 0.02953, hpa * 0.75006
end

local function descent()
	if d.height <= 3000 then
		d.show_des_calc_notify = 1 -- too low
		return
	end
	local feet, gs = d.height * 3.28084, d.gs
	local mach = math.max(feet - 31700, 0)  -- part of the descent at constant Mach, normal, and slow below 10000 ft
	local slow = math.min(feet, 10000)
	local norm = feet - mach - slow
	mach, norm, slow = mach / feet, norm / feet, slow / feet
	local wind = (d.tas - gs) * 15.5844
	-- vertical speeds for the three parts, speed below and above 10000 ft, km added
	local function distance(v_mach, v_norm, v_slow, speed_slow, speed_fast, extra)
		local vertical = v_mach * mach + v_norm * norm + v_slow * slow + wind
		local speed = speed_slow * slow + speed_fast * (norm + mach)
		speed = speed + (gs * 3.6 - speed) / 2
		return speed * (feet / vertical / 60) + extra
	end
	d.des_distance_md = distance(3000, 2200, 1600, 445, 495, 10)
	d.des_distance_mkr = distance(4800, 3000, 1600, 445, 570, 18)
end

---------------------------------------------------------------------------------------------------
-- power, battery, pages
---------------------------------------------------------------------------------------------------
local switched_on, button_held = false, false
local folder_open, browser_open = false, false     -- the folder (page 100) or the browser (page 60) was opened from a popup
local folder_from, browser_from = 0, 0             -- page to go back to
local page_was, page_was_hidden = 0, false         -- page before the tablet was taken away

local function switch_off()
	switched_on, folder_open, browser_open = false, false, false
	folder_from, browser_from = 0, 0
	d.power = 0
	for _, i in ipairs({ 1, 2, 3, 4, 8, 9 }) do d["popup_" .. i] = 0 end
	d.efb_power_mode = 2
end

local function power_button()
	if d.power_btn > 0 then
		if not button_held then
			button_held = true
			if switched_on then switch_off() else switched_on = true end
		end
	else
		button_held = false
	end
	if not switched_on then
		d.page = 0
		d.timer_start = 0
	end
end

-- AviTab makes its values itself, maybe later than this file is loaded, or it is not installed at all
local avitab, avitab_wait = {}, 0
local function find_avitab(passed)
	avitab_wait = avitab_wait - passed
	if avitab_wait > 0 then return end
	avitab_wait = 1 -- look again after a second
	for _, name in ipairs({ "panel_powered", "panel_enabled", "panel_left", "brightness" }) do
		if not avitab[name] and sasl.findDataRef("avitab/" .. name, TYPE_UNKNOWN, true) then
			avitab[name] = globalProperty("avitab/" .. name)
		end
	end
end
local function to_avitab(name, value)
	if avitab[name] then set(avitab[name], value) end
end

local function battery(passed)
	local brightness = d.efb_power_mode == 2 and 1 or 0.6
	d.brightness = brightness
	to_avitab("brightness", brightness)

	if d.enabled < 1 then d.cable_connect = 0 end
	local charging = d.cable_connect > 0 and (d.bus36_l > 5 or d.bus36_r > 5)
	d.charging = charging and 1 or 0
	local charge = d.battery_q
	if charging then
		if charge < 100 then d.battery_q = charge + 0.006944444444 * passed end
	elseif charge > 0 then
		local use = d.power < 1 and 0.00011574074 or 0.006944444444 -- % in a second
		d.battery_q = charge - use * d.efb_power_mode * passed
	end
end

local function pages()
	if d.page ~= 60 and d.page ~= 23 then
		d.kbp_popup = 0
		d.kbp_select = 0
	end
	-- 2026-12-24: the condition was never true, so the notice also stayed after leaving the page
	if d.show_des_calc_notify > 0 and d.page ~= 21 then d.show_des_calc_notify = 0 end

	if d.popup_folder > 0 and d.page < 100 then d.page = 100 end
	if d.popup_8 > 0 then
		d.popup_folder = 0
		d.popup_browser = 0
	end
	if d.popup_browser > 0 and d.page < 60 then d.page = 60 end

	if d.popup_folder > 0 then
		if not folder_open then
			folder_open = true
			d.popup_browser = 0
			d.page = 100
		end
	elseif folder_open then
		folder_open = false
		d.page = folder_from
	elseif d.page < 60 then
		folder_from = d.page
	end

	if d.popup_browser > 0 then
		if not browser_open then
			browser_open = true
			d.popup_folder = 0
			d.page = 60
		end
	elseif browser_open then
		browser_open = false
		d.page = browser_from
	elseif d.page < 60 then
		browser_from = d.page
	end

	if d.enabled == 0 then -- the tablet is not in the cockpit
		d.page = -1
		page_was_hidden = true
	else
		if page_was_hidden then
			d.page = math.max(page_was, 0)
			page_was_hidden = false
		end
		page_was = d.page
	end
end

-- start screens: timer_start counts from 21.5 down to 2, or from 30 to 25 (battery empty)
-- 2027-01-02 (user): counted in real time, the same at any FPS: 0.9 in a second = as it was at 60 FPS; the last picture (10 to 3) stays 3 seconds
local function starting(passed)
	d.power_lit = d.timer_start > 0 and 1 or 0
	if switched_on and d.timer_start == 0 then d.timer_start = d.battery_q > 1 and 21.5 or 30 end
	local speed = d.timer_start > 3 and d.timer_start <= 10 and 7 / 3 or 0.9
	if d.timer_start > 2 then d.timer_start = d.timer_start - speed * math.min(passed, 0.4) end
	if d.timer_start > 22 and d.timer_start < 25 then
		switch_off()
		d.popup_5 = 0
	end
	if d.battery_q < 1 and d.power > 0 then
		d.power = 0
		switched_on = false
		d.timer_start = 0
	end
	if d.timer_start > 2 and d.timer_start < 3 and d.power < 1 then d.power = 1 end
end

local function avitab_window()
	local free = d.page == 0 and d.power > 0
	for _, i in ipairs({ 1, 2, 3, 4, 5, 8, 9 }) do
		if d["popup_" .. i] >= 1 then free = false end
	end
	if free then to_avitab("panel_left", 2057) end
	to_avitab("panel_enabled", free and 1 or 0)
end

local function ground()
	if d.hide_mil == 1 and d.hide_civ == 1 and d.hide_def == 0 then d.ground_veh_type = 0
	elseif d.hide_mil == 1 and d.hide_civ == 0 and d.hide_def == 1 then d.ground_veh_type = 1
	elseif d.hide_mil == 0 and d.hide_civ == 1 and d.hide_def == 1 then d.ground_veh_type = 2 end
	local sum = 0
	for _, item in ipairs(ground_items) do sum = sum + get(item) end
	d.remove_all_gnd = sum > 0 and 1 or 0
end

---------------------------------------------------------------------------------------------------
-- keyboard: airport codes, and the fork (вилка) between two airports
---------------------------------------------------------------------------------------------------
local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local function code(name, text)
	local c = { text = globalPropertys(EFB .. text) }
	for i = 1, 4 do c[i] = globalPropertyf(EFB .. name .. i) end
	return c
end
local departure, arrival, weather = code("fork_dep", "fork_dep"), code("fork_arr", "fork_arr"), code("wx_icao", "wx_icao")
local fields = {} -- kbp_select 1..12
for _, c in ipairs({ departure, arrival, weather }) do
	for i = 1, 4 do fields[#fields + 1] = c[i] end
end

local function codes()
	for _, c in ipairs({ departure, arrival, weather }) do
		local text = ""
		for i = 1, 4 do
			local n = math.floor(get(c[i]))
			if n >= 1 and n <= 26 then text = text .. LETTERS:sub(n, n) end
		end
		if #text == 4 and text ~= c.was then
			set(c.text, text)
			c.was = text
		end
	end
end

local function key(number)
	return function(phase)
		if phase == SASL_COMMAND_BEGIN then
			local field = fields[d.kbp_select]
			if d.kbp_popup > 0 and field then set(field, number) end
		elseif phase == SASL_COMMAND_END then
			local select = d.kbp_select -- next letter, or done after the 4th
			d.kbp_select = select > 0 and select < 12 and select % 4 ~= 0 and select + 1 or 0
		end
	end
end

-- magnetic variation: grid of 5 degrees, from the south pole and 180 W
local variation = {}
for i = 1, 37 do
	variation[i] = {}
	for j = 1, 73 do variation[i][j] = 0 end
end
local function read_variation()
	local file = io.open(sasl.getAircraftPath() .. "/mag_dec.dat", "r")
	if not file then
		logWarning("tablet: mag_dec.dat not found")
		return
	end
	local n = 0
	for line in file:lines() do
		local words = {}
		for word in line:gmatch("[^,]+") do words[#words + 1] = word end
		if #words > 4 and n < 37 * 73 then
			variation[math.floor(n / 73) + 1][n % 73 + 1] = tonumber(words[5]) or 0
			n = n + 1
		end
	end
	file:close()
end
read_variation()

local function limit(x, low, high) return math.max(low, math.min(high, x)) end
local function variation_at(lat, lon)
	local lat1 = limit(math.floor((lat + 90.5) / 5) + 1, 1, 37)
	local lon1 = limit(math.floor((lon + 180.5) / 5) + 1, 1, 73)
	local lat2, lon2 = lat1 < 37 and lat1 + 1 or 1, lon1 < 73 and lon1 + 1 or 1
	-- between the two meridians, then between the two parallels; counted from the side of the equator / Greenwich
	local function between(from, to, part) return from + (to - from) * limit(math.abs(part), 0, 1) end
	local function on(parallel)
		local row = variation[parallel]
		if lon < 0 then return between(row[lon2], row[lon1], (lon - (lon2 * 5 - 185)) / 5) end
		return between(row[lon1], row[lon2], (lon - (lon1 * 5 - 185)) / 5)
	end
	if lat < 0 then return between(on(lat2), on(lat1), (lat - (lat2 * 5 - 95)) / 5) end
	return between(on(lat1), on(lat2), (lat - (lat1 * 5 - 95)) / 5)
end

-- position and elevation of the first runway in X-Plane's navigation data
local place = { [departure] = { lat = 0, lon = 0 }, [arrival] = { lat = 0, lon = 0 } }
local function find_airport(icao)
	local file = io.open("Custom Data/CIFP/" .. icao .. ".dat", "r") or io.open("Resources/default data/CIFP/" .. icao .. ".dat", "r")
	if not file then return false end
	for line in file:lines() do
		if line:find("^RWY+%g") then
			local position = line:match("%a+%d+%p+%a+%d+")
			if position then
				if icao == get(arrival.text) then d.qfe_elev = math.floor(tonumber(line:match("%d%d%d%d%d")) * 0.2) * 5 end
				local p = place[icao == get(departure.text) and departure or arrival]
				local lat, lon = position:sub(1, 9), position:sub(11, 20)
				p.lat = tonumber((lat:gsub("%a", ""))) * (lat:find("N") and 0.000001 or -0.000001)
				p.lon = tonumber((lon:gsub("%a", ""))) * (lon:find("E") and 0.000001 or -0.000001)
			end
			break
		end
	end
	file:close()
	return true
end
local function fork(phase)
	if phase ~= SASL_COMMAND_BEGIN then return end
	if not find_airport(get(departure.text)) then return end
	local dep, arr = place[departure], place[arrival]
	local variation_dep = variation_at(dep.lat, dep.lon)
	if not find_airport(get(arrival.text)) then return end
	d.fork_result = variation_dep - variation_at(arr.lat, arr.lon) - (dep.lon - arr.lon) * math.sin(math.rad((dep.lat + arr.lat) * 0.5))
end

---------------------------------------------------------------------------------------------------
-- buttons
---------------------------------------------------------------------------------------------------
local sim_time = globalPropertyf("sim/time/total_running_time_sec")
local function button(command, description, action)
	local pressed_at = 0
	sasl.registerCommandHandler(sasl.createCommand("t154_efb/" .. command, description), 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then pressed_at = get(sim_time) end
		action(phase, get(sim_time) - pressed_at)
		return 1 -- palette_2d.lua and start_logic.lua listen to these buttons too
	end)
end

-- a value that changes with one press, and runs while the button is held
local function adjust(name, phase, held, step, fast_step, last)
	local up = step > 0
	local free = up and d[name] < last or not up and d[name] > last
	if phase == SASL_COMMAND_BEGIN then
		if free then d[name] = d[name] + step end
	elseif phase == SASL_COMMAND_CONTINUE then
		if held > 0.3 and free then d[name] = d[name] + fast_step end
	elseif up and d[name] > last or not up and d[name] < last then
		d[name] = last
	end
end

local function set_load(p1, p2, p3, p4, p5, cargo_1, cargo_2, kitchens, various)
	d.pax_1, d.pax_2, d.pax_3, d.pax_4, d.pax_5 = p1, p2, p3, p4, p5
	d.cargo_1, d.cargo_2, d.kitchens, d.various = cargo_1, cargo_2, kitchens, various
end
local random = math.random
local function hundreds(from, to) return math.ceil(random(from, to) * 0.01) * 100 end

button("btn1", "EFB BTN1", function(phase, held)
	local page = d.page
	if page == 22 then adjust("qfe_elev", phase, held, -5, -15, -1000) end
	if phase ~= SASL_COMMAND_BEGIN then return end
	if page == 1 then
		set_load(0, 0, 0, 0, 0, 0, 0, 0, 0)
	elseif page == 11 then
		fill_tanks(15000)
	elseif page == 2 then
		fill_tanks(d.fc_full)
		d.page = 11
	elseif page == 4 then
		for _, item in ipairs(ground_items) do set(item, 0) end
		d.remove_all_gnd, d.popup_6, d.popup_7 = 0, 0, 0
	elseif page == 21 then
		descent()
	end
end)
button("btn2", "EFB BTN2", function(phase, held)
	local page = d.page
	if page == 22 then adjust("qfe_elev", phase, held, 5, 15, 3000) end
	if phase ~= SASL_COMMAND_BEGIN then return end
	if page == 1 then
		set_load(random(3, 6), random(9, 14), random(9, 15), random(7, 13), random(2, 6), hundreds(1000, 3000), hundreds(0, 600), hundreds(0, 200), 370)
	elseif page == 11 then
		fill_tanks(20000)
	elseif page == 5 then
		d.failures = d.failures < 3 and d.failures + 1 or 0
	end
end)
button("btn3", "EFB BTN3", function(phase, held)
	local page = d.page
	if page == 22 then adjust("qfe_qnh", phase, held, -1, -1, 900) end
	if phase ~= SASL_COMMAND_BEGIN then return end
	if page == 1 then
		set_load(random(6, 12), random(18, 28), random(18, 30), random(14, 26), random(4, 12), hundreds(2500, 4000), hundreds(0, 900), hundreds(0, 200), 370)
	elseif page == 11 then
		fill_tanks(25000)
	end
end)
button("btn4", "EFB BTN4", function(phase, held)
	local page = d.page
	if page == 22 then adjust("qfe_qnh", phase, held, 1, 1, 1100) end
	if phase ~= SASL_COMMAND_BEGIN then return end
	if page == 1 then
		set_load(random(9, 15), random(27, 36), random(27, 45), random(21, 39), random(6, 12), hundreds(3500, 4500), hundreds(0, 900), hundreds(0, 200), 370)
	elseif page == 11 then
		fill_tanks(39705)
	end
end)
button("btn5", "EFB BTN5", function(phase)
	if phase ~= SASL_COMMAND_BEGIN then return end
	if d.page == 1 then
		set_load(18, 44, 48, 42, 12, 500, 5000, 200, 370)
	elseif d.page == 11 then -- the fuel that is in the tanks now
		d.tank_1, d.tank_4 = get(tanks[0]), get(tanks[1])
		d.tank_2R, d.tank_2L = get(tanks[2]), get(tanks[3])
		d.tank_3R, d.tank_3L = get(tanks[4]), get(tanks[5])
	end
end)
button("vol_up", "EFB volume up", function(phase, held) adjust("volume", phase, held, 50, 50, 1000) end)
button("vol_dn", "EFB volume dn", function(phase, held) adjust("volume", phase, held, -50, -50, 0) end)
for i = 1, 26 do
	local letter = LETTERS:sub(i, i)
	button("efb_key_" .. letter:lower(), "EFB KEY " .. letter, key(i))
end
button("calc_fork", "EFB CALC FORK", fork)
button("wxr_req", "EFB WXR req", function(phase) -- the weather itself is read in palette_2d.lua
	if phase == SASL_COMMAND_END then
		d.kbp_popup = 0
		d.kbp_select = 0
	end
end)

-- runs after the flight model, when every other file has already set its values for this frame
if sasl.registerFlightLoop and sasl.scheduleFlightLoop then
	local AFTER_FLIGHT_MODEL = 1
	sasl.scheduleFlightLoop(sasl.registerFlightLoop(AFTER_FLIGHT_MODEL, function()
		local passed = get(frame_time)
		if passed > 0 then -- not in pause
			find_avitab(passed)
			codes()
			ground()
			takeoff_and_landing()
			qfe()
			units()
			fuel_plan()
			payload()
			power_button()
			to_avitab("panel_powered", d.power)
			battery(passed)
			pages()
			starting(passed)
			avitab_window()
		end
		return -1 -- every frame
	end), -1)
end
