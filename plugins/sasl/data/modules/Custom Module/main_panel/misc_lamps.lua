-- this is various lamps, that connects different gauges and systems

-- power and test buttons

defineProperty("lamp_test", globalPropertyi("tu154b2/custom/buttons/lamp_test_front")) -- кнопка проверки ламп на передней панели	0
defineProperty("day_night_set", globalPropertyf("tu154b2/custom/lights/day_night_set")) -- переключатель день - ночь. 0 - день, 1 - ночь. приглушает яркость сигнальных ламп.

defineProperty("bus27_volt_left", globalPropertyf("tu154b2/custom/elec/bus27_volt_left"))
defineProperty("bus27_volt_right", globalPropertyf("tu154b2/custom/elec/bus27_volt_right"))





-- lamps
defineProperty("dh_lamp", globalPropertyf("tu154b2/custom/lights/decision_height")) -- высота принятия решения Н
defineProperty("to_not_ready", globalPropertyf("tu154b2/custom/lights/to_not_ready")) -- к взлету не готов
defineProperty("fuel_less_2500", globalPropertyf("tu154b2/custom/lights/fuel_less_2500")) -- остаток топлива 2500
defineProperty("sso_danger", globalPropertyf("tu154b2/custom/lights/sso_danger")) -- ССО опасно
defineProperty("sso_connect", globalPropertyf("tu154b2/custom/lights/sso_connect")) -- ССО связь
defineProperty("speed_high", globalPropertyf("tu154b2/custom/lights/speed_high")) -- предел скорости
--
defineProperty("damper_course", globalPropertyf("tu154b2/custom/lights/damper_course")) -- демпер курс
defineProperty("damper_roll", globalPropertyf("tu154b2/custom/lights/damper_roll")) -- демпер крен
defineProperty("damper_pitch", globalPropertyf("tu154b2/custom/lights/damper_pitch")) -- демпер тангаж

defineProperty("no_reserve_c", globalPropertyf("tu154b2/custom/lights/no_reserve_c")) -- нет резерва К
defineProperty("no_reserve_g", globalPropertyf("tu154b2/custom/lights/no_reserve_g")) -- нет резерва Г

defineProperty("msg_lamp", globalPropertyf("tu154b2/custom/lights/msg_lamp")) -- MSG
defineProperty("wpt_lamp", globalPropertyf("tu154b2/custom/lights/wpt_lamp")) -- WPT
defineProperty("stuard_call", globalPropertyf("tu154b2/custom/lights/stuard_call")) -- вызов БП

defineProperty("sns_lamp", globalPropertyf("tu154b2/custom/lights/sns_lamp")) -- СНС


-- sources
defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- time of frame

-- DH
defineProperty("dh_set_L", globalPropertyf("tu154b2/custom/gauges/alt/radioalt_dh_left"))  -- DH angle
defineProperty("rv_angle_L", globalPropertyf("tu154b2/custom/gauges/alt/radioalt_needle_left"))  -- RV needle
defineProperty("dh_set_R", globalPropertyf("tu154b2/custom/gauges/alt/radioalt_dh_right"))  -- DH angle
defineProperty("rv_angle_R", globalPropertyf("tu154b2/custom/gauges/alt/radioalt_needle_right"))  -- RV needle

defineProperty("rv5_dh_signal_left", globalPropertyi("tu154b2/custom/misc/rv5_dh_signal_left"))
defineProperty("rv5_dh_signal_right", globalPropertyi("tu154b2/custom/misc/rv5_dh_signal_right"))



-- TakeOff ready
defineProperty("nosewheel_steer_on", globalPropertyi("tu154b2/custom/hydro/nosewheel_turn_power"))
defineProperty("nosewheel_turn_sel", globalPropertyi("tu154b2/custom/switchers/nosewheel_turn_sel")) -- переключатель угла поворота передней стойки. 0 - 10, 1 - 63

defineProperty("cargo_1", globalPropertyf("tu154b2/custom/anim/cargo_1")) -- положение багажной двери 1. 0 - закрыта, 1 - открыта
defineProperty("cargo_2", globalPropertyf("tu154b2/custom/anim/cargo_2")) -- положение багажной двери 1. 0 - закрыта, 1 - открыта
defineProperty("pax_door_1", globalPropertyf("tu154b2/custom/anim/pax_door_1")) -- положение передних пасс дверей
defineProperty("pax_door_2", globalPropertyf("tu154b2/custom/anim/pax_door_2")) -- положение средних пасс дверей
defineProperty("pax_door_3", globalPropertyf("tu154b2/custom/anim/pax_door_3")) -- положение правых аварийных дверей

defineProperty("busters_cap", globalPropertyi("tu154b2/custom/switchers/console/busters_cap")) -- крышка выключателей бустеров

defineProperty("spd_brk_inn_L", globalProperty("sim/flightmodel2/wing/speedbrake1_deg[0]")) -- inner speedbrake left Degrees
defineProperty("spd_brk_inn_R", globalProperty("sim/flightmodel2/wing/speedbrake1_deg[1]")) -- inner speedbrake right Degrees
defineProperty("slats", globalPropertyf("sim/flightmodel2/controls/slat1_deploy_ratio")) -- slats position. this one works too

defineProperty("gear1_deflect", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[0]"))
defineProperty("gear2_deflect", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[1]"))  -- vertical deflection of left gear
defineProperty("gear3_deflect", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[2]"))  -- vertical deflection of right gear

-- fuel 2500
defineProperty("tank1_w", globalProperty("sim/flightmodel/weight/m_fuel[0]")) -- fuel weight

-- speed
defineProperty("ias_L", globalPropertyf("tu154b2/custom/gauges/speed/ias_left")) -- indicated airspeed in KTS
--defineProperty("ias_R", globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_copilot"))

defineProperty("msl_alt", globalPropertyf("sim/flightmodel2/position/pressure_altitude"))  -- pressure altitude in feet
--defineProperty("msl_press", globalPropertyf("sim/weather/barometer_sealevel_inhg"))  -- pressire at sea level in.Hg
defineProperty("mach_sim", globalPropertyf("tu154b2/custom/gauges/speed/mach_right")) -- Mach number
defineProperty("rel_pitot", globalPropertyi("sim/operation/failures/rel_pitot")) -- Pitot 1 - Blockage
defineProperty("rel_pitot2", globalPropertyi("sim/operation/failures/rel_pitot2")) -- Pitot 2 - Blockage

-- KLN
defineProperty("WPTalert", globalPropertyi("custom/KLN90/WPT"))
defineProperty("MSGalert", globalProperty("custom/KLN90/MSG"))
-- 2026-11-29: WPT lamp for the UNS too. НВУ/СНС switch: 0 = НВУ (UNS = X-Plane FMS), 1 = СНС (KLN)
defineProperty("nav_select", globalPropertyi("tu154b2/custom/switchers/nav_select"))
local wpt_alert_out = createGlobalPropertyi("tu154b2/custom/nav/wpt_alert", 0) -- 1 = approaching the active waypoint (MFD-640 route blink)
local uns_gs = globalPropertyf("sim/flightmodel/position/groundspeed")
local uns_lat = globalPropertyd("sim/flightmodel/position/latitude")
local uns_lon = globalPropertyd("sim/flightmodel/position/longitude")
-- GNS
defineProperty("has_gns", globalPropertyi("tu154b2/custom/anim/show_gns"))
defineProperty("gns_ind", globalPropertyf("sim/cockpit/gps/destination_index"))
defineProperty("gns_wp_time", globalPropertyf("sim/cockpit/radios/gps_dme_time_secs"))

defineProperty("speaker_speed", globalPropertyi("tu154b2/custom/alarm/speaker_speed")) -- предельная скорость

-- ABSU
defineProperty("damp_roll_lamp", globalPropertyi("tu154b2/custom/absu/damp_roll_lamp")) -- 
defineProperty("damp_pitch_lamp", globalPropertyi("tu154b2/custom/absu/damp_pitch_lamp")) -- 
defineProperty("damp_yaw_lamp", globalPropertyi("tu154b2/custom/absu/damp_yaw_lamp")) -- 
defineProperty("roll_contr_lamp", globalPropertyi("tu154b2/custom/absu/roll_contr_lamp")) -- 
defineProperty("pitch_contr_lamp", globalPropertyi("tu154b2/custom/absu/pitch_contr_lamp")) -- 
defineProperty("man_roll_lamp", globalPropertyi("tu154b2/custom/absu/man_roll_lamp")) -- 
defineProperty("man_pitch_lamp", globalPropertyi("tu154b2/custom/absu/man_pitch_lamp")) -- 
defineProperty("man_toga_lamp", globalPropertyi("tu154b2/custom/absu/man_toga_lamp")) -- 

defineProperty("absu_landing_on", globalPropertyi("tu154b2/custom/switchers/console/absu_landing_on")) -- стрелки посадка
defineProperty("roll_main_mode", globalPropertyi("tu154b2/custom/absu/roll_main_mode")) -- основной режим АБСУ по крену. 0 - выкл, 1 - штурвальный - 2 - стаб
defineProperty("pitch_main_mode", globalPropertyi("tu154b2/custom/absu/pitch_main_mode")) -- основной режим АБСУ по тангажу. 0 - выкл, 1 - штурвальный - 2 - стаб


-- CourseMP
nav_cs_flag = globalPropertyi("tu154b2/custom/radio/nav1_cs_flag")
nav_gs_flag = globalPropertyi("tu154b2/custom/radio/nav1_gs_flag")

nav2_cs_flag = globalPropertyi("tu154b2/custom/radio/nav2_cs_flag")
nav2_gs_flag = globalPropertyi("tu154b2/custom/radio/nav2_gs_flag")

defineProperty("nav1_pow_cc", globalPropertyf("tu154b2/custom/radio/nav1_pow_cc")) -- потребление тока от КурсМП
defineProperty("nav2_pow_cc", globalPropertyf("tu154b2/custom/radio/nav2_pow_cc")) -- потребление тока от КурсМП
defineProperty("nav1_fail", globalPropertyi("tu154b2/custom/failures/nav1_fail")) -- fail
defineProperty("nav2_fail", globalPropertyi("tu154b2/custom/failures/nav2_fail")) -- fail

-- ready
defineProperty("to_ready", globalPropertyi("tu154b2/custom/checklist/to_ready")) -- лампа горит
defineProperty("absu_bns_pitch_fail", globalPropertyi("tu154b2/custom/failures/bns_tet_fail"))
defineProperty("absu_power_27", globalPropertyf("tu154b2/custom/absu_power_27"))

defineProperty("anim_rud1", globalPropertyf("tu154b2/custom/controlls/throttle_1")) -- РУД 1
defineProperty("anim_rud2", globalPropertyf("tu154b2/custom/controlls/throttle_2")) -- РУД 2
defineProperty("anim_rud3", globalPropertyf("tu154b2/custom/controlls/throttle_3")) -- РУД 3





local button_sound = loadSample(moduleDirectory .. '/Custom Sounds/plastic_btn.wav')

--local button_last = 0

local DH = 0

local to_not_ready_counter = 0
local to_not_ready_lit = 0

local fuel2500_counter = 0
local fuel2500_lit = 0

local WPT_counter = 0
local WPT_lit = 0

local MSG_counter = 0
local MSG_lit = 0

local TO_notReadyAct = 0

-- 2026-11-29: UNS waypoint alert, as the KLN does it: on from 36 s before the active waypoint
-- until X-Plane switches to the next one (or the aircraft moves away from it again)
local uns_dest, uns_alert, uns_done, uns_min, uns_timer = -1, 0, false, 1e9, 0
local uns_on = nil
local uns_on_tries = 0
local function unsPowered()
	if not uns_on and uns_on_tries < 30 then
		uns_on_tries = uns_on_tries + 1
		local ok1, p1 = pcall(globalPropertyf, "sim/custom/uns1_on")
		local ok2, p2 = pcall(globalPropertyf, "sim/custom/uns2_on")
		if ok1 and p1 and ok2 and p2 and pcall(get, p1) then uns_on = { p1, p2 } end
	end
	if not uns_on then return true end
	return get(uns_on[1]) > 0 or get(uns_on[2]) > 0
end
local function unsWptAlert(passed)
	uns_timer = uns_timer + passed
	if uns_timer < 0.25 then return uns_alert end
	uns_timer = 0
	local ok, dest = pcall(sasl.getDestinationFMSEntry)
	local n = sasl.countFMSEntries() or 0
	if not ok or type(dest) ~= "number" or dest < 0 or n < 2 or not unsPowered() then
		uns_alert, uns_dest = 0, -1
		return 0
	end
	if dest ~= uns_dest then uns_dest, uns_alert, uns_done, uns_min = dest, 0, false, 1e9 end
	local _, _, _, _, la, lo = sasl.getFMSEntryInfo(dest)
	if not la or not lo or (la == 0 and lo == 0) then uns_alert = 0 return 0 end
	local p1, p2 = math.rad(get(uns_lat)), math.rad(la)
	local dl = math.rad(lo - get(uns_lon))
	local a = math.sin((p2 - p1) / 2) ^ 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ^ 2
	local d = 2 * math.asin(math.min(1, math.sqrt(a))) * 3440.065 -- NM
	local gs = get(uns_gs) * 1.943844                              -- kt
	if uns_alert == 0 then
		if not uns_done and gs > 30 and d / gs * 3600 <= 36 then uns_alert, uns_min = 1, d end
	else
		if d < uns_min then uns_min = d
		elseif d > uns_min + 0.3 then uns_alert, uns_done = 0, true end
	end
	return uns_alert
end


-- СП-50 lamps (moved from xtlua T154.systems, 2026-12-23)
defineProperty("bus36_volt_left", globalPropertyf("tu154b2/custom/elec/bus36_volt_left"))
defineProperty("bus36_volt_right", globalPropertyf("tu154b2/custom/elec/bus36_volt_right"))
local sp50_sets = {
	{ on = globalPropertyi("tu154b2/custom/switchers/ovhd/curs_np_on_1"), mhz = globalPropertyi("sim/cockpit2/radios/actuators/nav1_frequency_Mhz"),
		cs_flag = nav_cs_flag, gs_flag = nav_gs_flag,
		cs_lamp = globalPropertyf("tu154b2/custom/lights/small/sp50_c1"), gs_lamp = globalPropertyf("tu154b2/custom/lights/small/sp50_g1") },
	{ on = globalPropertyi("tu154b2/custom/switchers/ovhd/curs_np_on_2"), mhz = globalPropertyi("sim/cockpit2/radios/actuators/nav2_frequency_Mhz"),
		cs_flag = nav2_cs_flag, gs_flag = nav2_gs_flag,
		cs_lamp = globalPropertyf("tu154b2/custom/lights/small/sp50_c2"), gs_lamp = globalPropertyf("tu154b2/custom/lights/small/sp50_g2") },
}

local function sp50_lamps()
	local power = get(bus36_volt_left) > 5 or get(bus36_volt_right) > 5
	for _, nav in ipairs(sp50_sets) do
		local ils = power and get(nav.on) > 0 and get(nav.mhz) < 112
		set(nav.cs_lamp, (ils and get(nav.cs_flag) < 1) and 1 or 0)
		set(nav.gs_lamp, (ils and get(nav.gs_flag) < 1) and 1 or 0)
	end
end

-- 2026-12-23: flight attendant call (ВЫЗОВ БП), moved here from xtlua (T154.zmisc2): the lamp stays on for a minute, near the end the cockpit door opens
local call_button_1 = globalPropertyf("tu154m/custom/vyzov_bp_button1")
local call_button_2 = globalPropertyf("tu154m/custom/vyzov_bp_button2")
local call_ready = globalPropertyf("tu154b2/custom/vyzov_bp_ready")
local cockpit_door_slider = globalProperty("sim/cockpit2/switches/custom_slider_on[7]")
local call_timer = 0

local function flight_attendant_call(passed)
	local power = get(bus27_volt_left) > 5 or get(bus27_volt_right) > 5
	if power and get(call_button_1) + get(call_button_2) > 0 then call_timer = 60 end
	local ready = 0
	if call_timer > 0 then
		call_timer = call_timer - passed
		if call_timer < 5 and call_timer > 3 then
			ready = 1
			set(cockpit_door_slider, 1)
		end
	end
	set(call_ready, ready)
	if call_timer > 0 and power then set(stuard_call, 1) end
end

function update()
	
	
	local passed = get(frame_time)
	sp50_lamps()
	
	-- power and controlls
	local test_btn = get(lamp_test)-- 
	--if button_last ~= test_btn then playSample(button_sound, false) end
	--button_last = test_btn
	test_btn = test_btn * math.max((get(bus27_volt_right) - 10) / 18.5, 0)
	
	
	
	local day_night = 1 - get(day_night_set) * 0.25
	local lamps_brt = math.max((math.max(get(bus27_volt_left), get(bus27_volt_right)) - 10) / 18.5, 0) * day_night
	
	
	-- DH lamp
	DH = math.max(get(rv5_dh_signal_left), get(rv5_dh_signal_right))
	
	
	--if dh_L < 1 and dh_R < 1 then DH = 0 end
	
	local dh_lamp_brt = math.max(DH * lamps_brt, test_btn)
	set(dh_lamp, dh_lamp_brt)
	
	
	-- TO not ready
	local TO_ready = (get(nosewheel_steer_on) == 1 or get(gear1_deflect) < 0.05) and get(nosewheel_turn_sel) == 0 and get(busters_cap) == 0
	TO_ready = TO_ready and get(cargo_1) + get(cargo_2) + get(pax_door_1) + get(pax_door_2) + get(pax_door_2) + get(pax_door_3) == 0
	TO_ready = TO_ready and get(spd_brk_inn_L) + get(spd_brk_inn_R) < 1 and (get(slats) > 0.9 or (get(anim_rud1)<0.7 or get(anim_rud2)<0.7 or get(anim_rud3)<0.7) )
	TO_ready = TO_ready or (get(gear2_deflect) < 0.05 or get(gear3_deflect) < 0.05)
	
	
	if not TO_ready then
		to_not_ready_counter = to_not_ready_counter + passed
		if to_not_ready_counter > 0.3 then 
			to_not_ready_lit = 1 - to_not_ready_lit
			to_not_ready_counter = 0
		end
		set(to_ready, 1)
	else
		to_not_ready_counter = 0
		to_not_ready_lit = 0
		set(to_ready, 0)
	end
	
	TO_notReadyAct = TO_notReadyAct + (to_not_ready_lit - TO_notReadyAct) * passed * 10
	
	
	local to_not_ready_brt = math.max(TO_notReadyAct * lamps_brt, test_btn)
	set(to_not_ready, to_not_ready_brt)
	
	-- fuel 2500
	if get(tank1_w) < 2500 then 
		fuel2500_counter = fuel2500_counter + passed
		if fuel2500_counter > 0.3 then 
			fuel2500_lit = 1 - fuel2500_lit
			fuel2500_counter = 0
		end
		
	else
		fuel2500_counter = 0
		fuel2500_lit = 0
	end
	
	local fuel_less_2500_brt = math.max(fuel2500_lit * lamps_brt, test_btn)
	set(fuel_less_2500, fuel_less_2500_brt)
	
	-- overspeed
	local alt_std_mtr = get(msl_alt) / 3.28083  -- calculate pressure altitude in meters
	
	local ias = get(ias_L) * 2.5 + 125 -- km/h
	--if get(rel_pitot) == 6 then ias = get(ias_R) * 1.852 end -- temp automatic switch
	
	local mach = get(mach_sim)
	
	local over_spd = (alt_std_mtr < 7000 and ias > 600) or (alt_std_mtr >= 7000 and alt_std_mtr < 10300 and ias > 575) or (alt_std_mtr >= 10300 and mach > 0.88)
	
	set(speaker_speed, bool2int(over_spd))
	
	local speed_high_brt = math.max(bool2int(over_spd) * lamps_brt, test_btn)
	set(speed_high, speed_high_brt)
	
	
	-- KLN	
	if get(MSGalert) >0 and get(has_gns)==0 then
		MSG_counter = MSG_counter + passed
		if MSG_counter > 0.3 then 
			MSG_lit = 1 - MSG_lit
			MSG_counter = 0
		end
	else
		MSG_counter = 0
		MSG_lit = 0
	end
	
	
	local msg_lamp_brt = math.max(MSG_lit * lamps_brt, test_btn)
	set(msg_lamp, msg_lamp_brt)
	
	local WP_alert=0
	if get(has_gns)==1 then
		WP_alert=bool2int(get(gns_ind)~=-1 and get(gns_wp_time)<0.3 and get(gns_wp_time)~=0)
	else
		-- 2026-11-29: the lamp follows the НВУ/СНС switch: СНС = KLN alert, НВУ = UNS alert
		if get(nav_select) == 1 then WP_alert = get(WPTalert) else WP_alert = unsWptAlert(passed) end
	end
	set(wpt_alert_out, WP_alert)
	if WP_alert == 1 then
		WPT_counter = WPT_counter + passed
		if WPT_counter > 0.3 then 
			WPT_lit = 1 - WPT_lit
			WPT_counter = 0
		end
	else
		WPT_counter = 0
		WPT_lit = 0
	end	
	
	
	
	local wpt_lamp_brt = math.max(WPT_lit * lamps_brt, test_btn)
	set(wpt_lamp, wpt_lamp_brt)
	
	-- dampers
	local damper_course_brt = math.max(get(damp_yaw_lamp) * lamps_brt, test_btn)
	set(damper_course, damper_course_brt)
	
	local damper_roll_brt = math.max(get(damp_roll_lamp) * lamps_brt, test_btn)
	set(damper_roll, damper_roll_brt)
	
	local damper_pitch_brt = math.max(get(damp_pitch_lamp) * lamps_brt, test_btn)
	set(damper_pitch, damper_pitch_brt)
	local absu_power=get(absu_power_27)>0
	-- CourseMP
	local no_reserve_c_brt = math.max(bool2int(get(absu_landing_on) == 1 and absu_power and get(nav_cs_flag) == 0 and get(nav2_cs_flag)==1) * lamps_brt, test_btn)
	set(no_reserve_c, no_reserve_c_brt)
	
	local no_reserve_g_brt = math.max(bool2int(get(absu_landing_on) == 1 and absu_power and get(nav_gs_flag) == 0 and get(nav2_gs_flag)==1) * lamps_brt, test_btn)
	--math.max(bool2int(get(absu_landing_on) == 1 and absu_power and (get(nav1_fail) == 1 or get(nav2_fail) == 1 or get(nav1_pow_cc) == 0 or get(nav2_pow_cc) == 0)) * lamps_brt, test_btn)
	set(no_reserve_g, no_reserve_g_brt)
	
	
	
	--[[
	local no_reserve_c_brt = math.max(get(nav_cs_flag) * bool2int(get(roll_main_mode) > 0 and get(pitch_main_mode) > 0 and get(absu_landing_on) == 1) * lamps_brt, test_btn)
	set(no_reserve_c, no_reserve_c_brt)
	
	local no_reserve_g_brt = math.max(get(nav_gs_flag) * bool2int(get(roll_main_mode) > 0 and get(pitch_main_mode) > 0 and get(absu_landing_on) == 1) * lamps_brt, test_btn)
	set(no_reserve_g, no_reserve_g_brt)
	--]]
	
	
	
	--------------------------
	-- fake lamps --
	--------------------------
	
	local sso_danger_brt = math.max(0 * lamps_brt, test_btn)
	set(sso_danger, sso_danger_brt)
	
	local sso_connect_brt = math.max(0 * lamps_brt, test_btn)
	set(sso_connect, sso_connect_brt)
	
	local stuard_call_brt = math.max(0 * lamps_brt, test_btn)
	set(stuard_call, stuard_call_brt)
	
	--local sns_lamp_brt = math.max(0 * lamps_brt, test_btn)
	--set(sns_lamp, sns_lamp_brt)
	
	
	

	flight_attendant_call(passed)
end