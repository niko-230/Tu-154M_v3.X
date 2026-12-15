-- T154.kontur.lua
-- 2026-12-08: the old Kontur screen logic (pages, buttons, start-up test, map / TCAS / TAWS / radar page
-- handling, navigation figures) is removed: the Kontur screens no longer exist, cockpit v1 has the MFD-640
-- (sasl main_panel/mfd640.lua). What stays here is only what the cockpit still uses:
--   * the datarefs and commands other files refer to (same names)
--   * overhead power switches and their lamps, MFD key lighting and screen glow
--   * WX panel lighting, MFD key / TILT / DIM commands, UNS power

function tu154_kontur_weather_mode_DRhandler() end
function tu154_kontur_weather_sys_DRhandler() end

function deferred_dataref(name,type,notifier)
	print("Deffered dataref: "..name)
	dref=XLuaCreateDataRef(name, type,"yes",notifier)
	return wrap_dref_any(dref,type) 
end

-- ===== datarefs read / written here =====
simDR_gns = find_dataref("tu154b2/custom/anim/show_gns")
simDR_passed = find_dataref("sim/operation/misc/frame_rate_period")
simDR_bus27left = find_dataref("tu154b2/custom/elec/bus27_volt_left")
simDR_bus27right = find_dataref("tu154b2/custom/elec/bus27_volt_right")
simDR_tcas_on = find_dataref("sim/cockpit2/EFIS/EFIS_tcas_on")
simDR_tcas_on_fo = find_dataref("sim/cockpit2/EFIS/EFIS_tcas_on_copilot")
simDR_vbe1 = find_dataref("tu154b2/custom/switchers/ovhd/vbe_1_on")
simDR_vbe2 = find_dataref("tu154b2/custom/switchers/ovhd/vbe_2_on")
simDR_kontur_1_brt = find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[14]")
simDR_kontur_2_brt = find_dataref("sim/cockpit2/switches/instrument_brightness_ratio[15]")
simDR_kln = find_dataref("tu154b2/custom/switchers/ovhd/kln_on")
simDR_rls = find_dataref("tu154b2/custom/switchers/console/rls_mode")
simDR_efis_1_mode = find_dataref("sim/cockpit/switches/EFIS_map_submode")
simDR_efis_1_fix = find_dataref("sim/cockpit2/EFIS/EFIS_fix_on")
simDR_efis_1_wxr = find_dataref("sim/cockpit2/EFIS/EFIS_weather_on")
simDR_efis_1_ndb = find_dataref("sim/cockpit2/EFIS/EFIS_ndb_on")
simDR_efis_2_mode = find_dataref("sim/cockpit2/EFIS/map_mode_copilot")
simDR_efis_2_wxr = find_dataref("sim/cockpit2/EFIS/EFIS_weather_on_copilot")
simDR_36v = find_dataref("tu154b2/custom/elec/bus36_volt_left")
simDR_rdr_fail = find_dataref("tu154b2/custom/failures/radar_fail")
T154_kontur_on = find_dataref("tu154b2/custom/b2/kontur_on")

-- ===== datarefs created here =====
-- Many are no longer driven, but SASL modules, objects or smartcopilot.cfg refer to them by name.
kntr_1_brt_sw = deferred_dataref("sim/custom/kontur/kntr_1_brt_sw", "number")
kntr_2_brt_sw = deferred_dataref("sim/custom/kontur/kntr_2_brt_sw", "number")
map_center_capt = deferred_dataref("sim/custom/kontur/map_center/capt", "number")
radioalt = deferred_dataref("sim/custom/kontur/radioalt", "number")
vvi = deferred_dataref("sim/custom/kontur/vvi", "number")
vvi_rv = deferred_dataref("sim/custom/kontur/vvi_rv", "number")
gs_kmh = deferred_dataref("sim/custom/kontur/gs_kmh", "number")
gs_kts = deferred_dataref("sim/custom/kontur/gs_kts", "number")
gps_time_mode_l = deferred_dataref("sim/custom/kontur/left_gps_time_mod", "number")
gps_time_mode_r = deferred_dataref("sim/custom/kontur/right_gps_time_mod", "number")
kontur_on_l = deferred_dataref("sim/custom/kontur/left_on", "number")
kontur_nav_menu_l = deferred_dataref("sim/custom/kontur/left_nav_menu", "number")
info_page_l = deferred_dataref("sim/custom/kontur/left_info_page", "number")
info_page_r = deferred_dataref("sim/custom/kontur/right_info_page", "number")
kontur_pow_l_lit = deferred_dataref("sim/custom/kontur/light/left_power", "number")
kontur_pow_r_lit = deferred_dataref("sim/custom/kontur/light/right_power", "number")
kontur_on_r = deferred_dataref("sim/custom/kontur/right_on", "number")
weather_lit = deferred_dataref("sim/custom/kontur/weather_lit", "number")
weather_sys = deferred_dataref("sim/custom/kontur/weather_sys", "number",tu154_kontur_weather_sys_DRhandler)
weather_mode = deferred_dataref("sim/custom/kontur/weather_mode", "number",tu154_kontur_weather_mode_DRhandler)
kontur_nav_l = deferred_dataref("sim/custom/kontur/left_nav", "number")
kontur_wx_l = deferred_dataref("sim/custom/kontur/left_wx", "number")
kontur_wx_l_aux = deferred_dataref("sim/custom/kontur/left_wx_aux", "number")
kontur_tcas_l = deferred_dataref("sim/custom/kontur/left_tcas", "number")
kontur_tcas_l_aux = deferred_dataref("sim/custom/kontur/left_tcas_aux", "number")
kontur_tcas_r = deferred_dataref("sim/custom/kontur/right_tcas", "number")
kontur_tcas_r_aux = deferred_dataref("sim/custom/kontur/right_tcas_aux", "number")
kontur_wx_test_l = deferred_dataref("sim/custom/kontur/left_wx_test", "number")
kontur_taws_l = deferred_dataref("sim/custom/kontur/left_taws", "number")
kontur_pow_l = deferred_dataref("sim/custom/kontur/left_power", "number")
kontur_pow_r = deferred_dataref("sim/custom/kontur/right_power", "number")
ubs_pow_l = deferred_dataref("sim/custom/ubs/left_power", "number")
ubs_pow_r = deferred_dataref("sim/custom/ubs/right_power", "number")
kontur_onoff_l = deferred_dataref("sim/custom/kontur/left_onoff", "number")
kontur_test_l = deferred_dataref("sim/custom/kontur/left_test", "number")
kontur_nav_menu_r = deferred_dataref("sim/custom/kontur/right_nav_menu", "number")
kontur_nav_r = deferred_dataref("sim/custom/kontur/right_nav", "number")
kontur_taws_r = deferred_dataref("sim/custom/kontur/right_taws", "number")
kontur_wx_r = deferred_dataref("sim/custom/kontur/right_wx", "number")
kontur_wx_r_aux = deferred_dataref("sim/custom/kontur/right_wx_aux", "number")
kontur_onoff_r = deferred_dataref("sim/custom/kontur/right_onoff", "number")
kontur_test_r = deferred_dataref("sim/custom/kontur/right_test", "number")
diff_gs = deferred_dataref("sim/custom/kontur/gs_diff", "number")
diff_crs = deferred_dataref("sim/custom/kontur/crs_diff", "number")
gs_fl = deferred_dataref("sim/custom/kontur/gs_fl", "number")
crs_fl = deferred_dataref("sim/custom/kontur/crs_fl", "number")
wx2000_gain = deferred_dataref("sim/custom/wx2000_gain", "number")
kontur_rru_l = deferred_dataref("sim/custom/kontur/rru_l", "number")
kontur_rru_r = deferred_dataref("sim/custom/kontur/rru_r", "number")
uns1_on = deferred_dataref("sim/custom/uns1_on", "number")
uns2_on = deferred_dataref("sim/custom/uns2_on", "number")
kontur_button_lit_l = deferred_dataref("sim/custom/kontur/button_lights_l", "number")
kontur_dist_mode_l = deferred_dataref("sim/custom/kontur/dist_mode_l", "number")
kontur_info_knob1_l = deferred_dataref("sim/custom/kontur/info_knob1_l", "number")
kontur_info_knob2_l = deferred_dataref("sim/custom/kontur/info_knob2_l", "number")
kontur_button_lit_r = deferred_dataref("sim/custom/kontur/button_lights_r", "number")
kontur_dist_mode_r = deferred_dataref("sim/custom/kontur/dist_mode_r", "number")
kontur_info_knob1_r = deferred_dataref("sim/custom/kontur/info_knob1_r", "number")
kontur_info_knob2_r = deferred_dataref("sim/custom/kontur/info_knob2_r", "number")
kontur_wx_side = deferred_dataref("sim/custom/kontur/wx_side", "number")

wx2000_gain = 0
kontur_rru_l = 0.5
kontur_rru_r = 0.5
weather_mode = 1
kntr_1_brt_sw = 0.7
kntr_2_brt_sw = 0.7
simDR_kontur_1_brt = 0.6
simDR_kontur_2_brt = 0.6

-- ===== overhead power switches =====
function kontur_ovhd_onoff_l_CMDhandler(phase, duration)
	if phase == 0 then
		if kontur_pow_l > 0 then kontur_pow_l = 0 else kontur_pow_l = 1 end
	end
end

function kontur_ovhd_onoff_r_CMDhandler(phase, duration)
	if phase == 0 then
		if kontur_pow_r > 0 then kontur_pow_r = 0 else kontur_pow_r = 1 end
	end
end

KONTUR_L_ON_func	= create_command("kontur/ovhd_onoff_l", "Kontur L OVHD ONOFF", kontur_ovhd_onoff_l_CMDhandler)
KONTUR_R_ON_func	= create_command("kontur/ovhd_onoff_r", "Kontur R OVHD ONOFF", kontur_ovhd_onoff_r_CMDhandler)

-- old Kontur button commands: kept by name only (tu154_cockpit.obj, smartcopilot.cfg, radar_kontur.lua), they do nothing
local function kontur_none(phase, duration) end
KONTUR_CMDS = {}
KONTUR_CMDS["onoff_btn_l"] = create_command("kontur/onoff_btn_l", "Kontur L ONOFF Button", kontur_none)
KONTUR_CMDS["rls_btn_l"] = create_command("kontur/rls_btn_l", "Kontur L RLS Button", kontur_none)
KONTUR_CMDS["nav_btn_l"] = create_command("kontur/nav_btn_l", "Kontur L NAV Button", kontur_none)
KONTUR_CMDS["tcas_btn_l"] = create_command("kontur/tcas_btn_l", "Kontur L TCAS Button", kontur_none)
KONTUR_CMDS["taws_btn_l"] = create_command("kontur/taws_btn_l", "Kontur L TAWS Button", kontur_none)
KONTUR_CMDS["zoomin_btn_l"] = create_command("kontur/zoomin_btn_l", "Kontur L Zoom In Button", kontur_none)
KONTUR_CMDS["zoomout_btn_l"] = create_command("kontur/zoomout_btn_l", "Kontur L Zoom Out Button", kontur_none)
KONTUR_CMDS["btn1_btn_l"] = create_command("kontur/btn1_btn_l", "Kontur L BTN1 Button", kontur_none)
KONTUR_CMDS["btn2_btn_l"] = create_command("kontur/btn2_btn_l", "Kontur L BTN2 Button", kontur_none)
KONTUR_CMDS["btn3_btn_l"] = create_command("kontur/btn3_btn_l", "Kontur L BTN3 Button", kontur_none)
KONTUR_CMDS["info_btn_l"] = create_command("kontur/info_btn_l", "Kontur L INFO Button", kontur_none)
KONTUR_CMDS["onoff_btn_r"] = create_command("kontur/onoff_btn_r", "Kontur R ONOFF Button", kontur_none)
KONTUR_CMDS["rls_btn_r"] = create_command("kontur/rls_btn_r", "Kontur R RLS Button", kontur_none)
KONTUR_CMDS["nav_btn_r"] = create_command("kontur/nav_btn_r", "Kontur R NAV Button", kontur_none)
KONTUR_CMDS["tcas_btn_r"] = create_command("kontur/tcas_btn_r", "Kontur R TCAS Button", kontur_none)
KONTUR_CMDS["taws_btn_r"] = create_command("kontur/taws_btn_r", "Kontur R TAWS Button", kontur_none)
KONTUR_CMDS["zoomin_btn_r"] = create_command("kontur/zoomin_btn_r", "Kontur R Zoom In Button", kontur_none)
KONTUR_CMDS["zoomout_btn_r"] = create_command("kontur/zoomout_btn_r", "Kontur R Zoom Out Button", kontur_none)
KONTUR_CMDS["btn1_btn_r"] = create_command("kontur/btn1_btn_r", "Kontur R BTN1 Button", kontur_none)
KONTUR_CMDS["btn2_btn_r"] = create_command("kontur/btn2_btn_r", "Kontur R BTN2 Button", kontur_none)
KONTUR_CMDS["btn3_btn_r"] = create_command("kontur/btn3_btn_r", "Kontur R BTN3 Button", kontur_none)
KONTUR_CMDS["info_btn_r"] = create_command("kontur/info_btn_r", "Kontur R INFO Button", kontur_none)

-- ===== 2026-11-29: MFD-640 keys (cockpit v1) =====
-- One command per MFD key and side: tu154/mfd/l/<key>, tu154/mfd/r/<key>.
-- The keys work in the MFD screen module (sasl main_panel/mfd640.lua), which registers its
-- handlers on these commands; they no longer drive the old Kontur screen logic.
-- DIM - / + : commands tu154/mfd/l|r/dim_dn and dim_up (below).
local function mfd_none(phase, duration) end
local mfd_keys = {"test","l1","l2","l3","l4","menu","sel","up","down","wx","terr","traf","nav","arc360","ext"}
MFD_CMDS = {}
for _, k in ipairs(mfd_keys) do
	MFD_CMDS["l_"..k] = create_command("tu154/mfd/l/"..k, "MFD L "..string.upper(k), mfd_none)
	MFD_CMDS["r_"..k] = create_command("tu154/mfd/r/"..k, "MFD R "..string.upper(k), mfd_none)
end

-- WX radar panel TILT knob: sets tu154/mfd/tilt_set (-15..+15 deg, 0.25 deg per click, + = UP).
-- radar_kontur.lua drives the radar tilt from it; the knob is animated by it.
-- Push = auto-tilt: command tu154/mfd/tilt_push is created in radar_kontur.lua.
mfd_tilt_set = deferred_dataref("tu154/mfd/tilt_set", "number")
function mfd_tilt_up_CMDhandler(phase, duration)
	if phase == 0 then mfd_tilt_set = math.min(15, mfd_tilt_set + 0.25) end
end
function mfd_tilt_dn_CMDhandler(phase, duration)
	if phase == 0 then mfd_tilt_set = math.max(-15, mfd_tilt_set - 0.25) end
end
MFD_TILT_UP   = create_command("tu154/mfd/tilt_up", "WX radar tilt up", mfd_tilt_up_CMDhandler)
MFD_TILT_DN   = create_command("tu154/mfd/tilt_dn", "WX radar tilt down", mfd_tilt_dn_CMDhandler)

-- DIM - / + : MFD screen brightness (kntr_1/2_brt_sw drive the screen brightness, as the old ЯРК knob)
function mfd_dim_up_l(phase, duration) if phase == 0 then kntr_1_brt_sw = math.min(1, kntr_1_brt_sw + 0.05) end end
function mfd_dim_dn_l(phase, duration) if phase == 0 then kntr_1_brt_sw = math.max(0, kntr_1_brt_sw - 0.05) end end
function mfd_dim_up_r(phase, duration) if phase == 0 then kntr_2_brt_sw = math.min(1, kntr_2_brt_sw + 0.05) end end
function mfd_dim_dn_r(phase, duration) if phase == 0 then kntr_2_brt_sw = math.max(0, kntr_2_brt_sw - 0.05) end end
MFD_DIM_UP_L = create_command("tu154/mfd/l/dim_up", "MFD L DIM +", mfd_dim_up_l)
MFD_DIM_DN_L = create_command("tu154/mfd/l/dim_dn", "MFD L DIM -", mfd_dim_dn_l)
MFD_DIM_UP_R = create_command("tu154/mfd/r/dim_up", "MFD R DIM +", mfd_dim_up_r)
MFD_DIM_DN_R = create_command("tu154/mfd/r/dim_dn", "MFD R DIM -", mfd_dim_dn_r)
-- ===== end MFD-640 keys =====

function aircraft_load()
	simDR_efis_1_fix = 0
	simDR_efis_1_wxr = 0
	simDR_efis_1_ndb = 0
	simDR_tcas_on = 0
	kontur_onoff_l = 0
	kontur_onoff_r = 0
	simDR_vbe1 = 0
	simDR_vbe2 = 0
	aircraft_loaded = 1
end
aircraft_loaded = 0

local LIGHT_DELAY = 3      -- s from power to key lights and screen glow
local on_time_l = 0
local on_time_r = 0

-- one side: lamp, key lights and screen glow follow the MFD's own power (same test as mfd640.lua),
-- not the radar SYS switch (2026-12-08)
local function side_left(passed)
	if kontur_pow_l > 0 and simDR_bus27left > 18 then
		on_time_l = on_time_l + passed
		if kontur_onoff_l ~= 0 then kontur_onoff_l = 0 end
		if kontur_pow_l_lit ~= 1 then kontur_pow_l_lit = 1 end
	else
		on_time_l = 0
		if kontur_onoff_l ~= 1 then kontur_onoff_l = 1 end
		if kontur_pow_l_lit ~= 0 then kontur_pow_l_lit = 0 end
	end
	if on_time_l > LIGHT_DELAY then
		kontur_button_lit_l = 0.6
		simDR_kontur_1_brt = kntr_1_brt_sw
	else
		kontur_button_lit_l = 0
		simDR_kontur_1_brt = 0
	end
end

local function side_right(passed)
	if kontur_pow_r > 0 and simDR_bus27right > 18 then
		on_time_r = on_time_r + passed
		if kontur_onoff_r ~= 0 then kontur_onoff_r = 0 end
		if kontur_pow_r_lit ~= 1 then kontur_pow_r_lit = 1 end
	else
		on_time_r = 0
		if kontur_onoff_r ~= 1 then kontur_onoff_r = 1 end
		if kontur_pow_r_lit ~= 0 then kontur_pow_r_lit = 0 end
	end
	if on_time_r > LIGHT_DELAY then
		kontur_button_lit_r = 0.6
		simDR_kontur_2_brt = kntr_2_brt_sw
	else
		kontur_button_lit_r = 0
		simDR_kontur_2_brt = 0
	end
end

-- X-Plane's own map pictures stay off in v1 (nothing shows them); the Groza cockpit switches some on
local function xp_map_off()
	simDR_tcas_on = 0
	simDR_tcas_on_fo = 0
	simDR_efis_1_wxr = 0
	simDR_efis_2_wxr = 0
	simDR_efis_1_mode = 1
	simDR_efis_2_mode = 1
end

-- 2026-11-10: when the cockpit is switched from v2 to v1, cycle the radar power off for a moment and
-- back on - the same as switching it off and on by hand. Loading directly into v1 is not affected.
local kontur_on_prev = -1
local rls_cycle_timer = 0
local map_timer = 0

function after_physics()
	local v1 = T154_kontur_on
	if v1 > 0 then
		local passed = simDR_passed
		if kontur_on_prev == 0 and weather_sys > 0 then
			weather_sys = 0
			rls_cycle_timer = 0.5
		end
		if rls_cycle_timer > 0 then
			rls_cycle_timer = rls_cycle_timer - passed
			if rls_cycle_timer <= 0 then
				weather_sys = 1
			end
		end
		simDR_gns = 1
		local sys_on = weather_sys > 0
		side_left(passed)
		side_right(passed)
		kontur_rru_r = kontur_rru_l          -- one GAIN knob for both sides
		if sys_on and simDR_36v > 0 and simDR_rdr_fail == 0 then
			weather_lit = 1
		else
			weather_lit = 0
		end
		if aircraft_loaded > 0 then simDR_rls = 1 end
		uns1_on = simDR_kln
		uns2_on = simDR_kln
		map_timer = map_timer - passed
		if map_timer <= 0 or kontur_on_prev ~= v1 then
			map_timer = 0.5
			xp_map_off()
		end
	else
		kontur_pow_l = 0
		kontur_pow_r = 0
		ubs_pow_l = 0
		ubs_pow_r = 0
		rls_cycle_timer = 0
		if kontur_on_prev ~= 0 then          -- once on entering v2
			on_time_l = 0
			on_time_r = 0
			kontur_onoff_l = 1
			kontur_onoff_r = 1
			kontur_pow_l_lit = 0
			kontur_pow_r_lit = 0
		end
	end
	kontur_on_prev = v1
end
