-- this TAWS panel logic

-- panel controls
defineProperty("but_view", globalPropertyi("tu154b2/custom/buttons/srpbz/but_view")) -- кнопка ВИД
defineProperty("but_empty", globalPropertyi("tu154b2/custom/buttons/srpbz/but_empty")) -- кнопка -
defineProperty("but_down", globalPropertyi("tu154b2/custom/buttons/srpbz/but_down")) -- кнопка масштаб вниз
defineProperty("but_up", globalPropertyi("tu154b2/custom/taws/taws_button")) -- масштаб вверх
defineProperty("brightness", globalPropertyf("tu154b2/custom/rotary/srpbz/brightness")) -- ручка яркости

-- overhead controls
defineProperty("egpws_alarm_1", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_alarm_1")) -- сигнализация СРПБЗ общ
defineProperty("egpws_alarm_2", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_alarm_2")) -- сигнализация СРПБЗ
defineProperty("egpws_alarm_1_cap", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_alarm_1_cap")) -- сигнализация СРПБЗ общ
defineProperty("egpws_alarm_2_cap", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_alarm_2_cap")) -- сигнализация СРПБЗ 
defineProperty("egpws_relief", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_relief")) -- рельеф
defineProperty("egpws_mode", globalPropertyi("tu154b2/custom/switchers/ovhd/egpws_mode")) -- QNH - QFE

defineProperty("egpws_control", globalPropertyi("tu154b2/custom/buttons/ovhd/egpws_control")) -- кнопка контроля СРПБЗ
defineProperty("egpws_contr_gs", globalPropertyi("tu154b2/custom/buttons/ovhd/egpws_contr_gs")) -- контроль СРПБЗ глиссада


-- lamps
defineProperty("pull_up_lamp", globalPropertyf("tu154b2/custom/lights/pull_up")) -- тяни вверх
defineProperty("check_alt_left_lamp", globalPropertyf("tu154b2/custom/lights/check_alt_left")) -- тяни вверх
defineProperty("check_alt_right_lamp", globalPropertyf("tu154b2/custom/lights/check_alt_right")) -- тяни вверх
defineProperty("warning_terrain_lamp", globalPropertyf("tu154b2/custom/lights/warning_terrain")) -- тяни вверх
defineProperty("gs_low_lamp", globalPropertyf("tu154b2/custom/lights/gs_low")) -- тяни вверх
defineProperty("srpbz_fail_lamp", globalPropertyf("tu154b2/custom/lights/srpbz_fail")) -- тяни вверх

-- other sources
defineProperty("bus27_volt_left", globalPropertyf("tu154b2/custom/elec/bus27_volt_left")) -- напряжение сети 27
defineProperty("bus27_volt_right", globalPropertyf("tu154b2/custom/elec/bus27_volt_right")) -- напряжение сети 27

defineProperty("test_lamps", globalPropertyi("tu154b2/custom/buttons/lamp_test_front")) -- кнопка проверки ламп панели ВСУ
defineProperty("day_night_set", globalPropertyf("tu154b2/custom/lights/day_night_set")) -- переключатель день - ночь. 0 - день, 1 - ночь. приглушает яркость сигнальных ламп.

defineProperty("taws_message", globalPropertyi("tu154b2/custom/taws/taws_message")) -- 
-- 0 - none, 1 - Pull UP, 2 - alt callout, 3 - Pull Up, 4 - Terrain, 5 - Terrain Ahead, 6 - Too low, Terrain, 
-- 7 - Alt collout, 8 - Too low, Gear, 9 - Too low, Flaps, 10 - Check altitude, 11 - Sink Rate, 12 - Don't sink, 13 - Glideslope

defineProperty("taws_alt_left", globalPropertyi("tu154b2/custom/taws/taws_alt_left")) -- сравни высоту на левом высотомере
defineProperty("taws_alt_right", globalPropertyi("tu154b2/custom/taws/taws_alt_right")) -- сравни высоту на правом высотомере

-- time
frame_time = globalPropertyf("tu154b2/custom/time/frame_time") -- flight time
ssos_alarmmsg = globalPropertyi("sim/custom/ssos_alarm") --
pilot_Z = globalPropertyf("sim/aircraft/view/acf_peZ")
pilot_X = globalPropertyf("sim/aircraft/view/acf_peX")
pilot_head = globalPropertyi("sim/graphics/view/pilots_head_psi")
mode_set = globalPropertyi("tu154b2/custom/taws/mode_set")


local button_sound_L = loadSample(moduleDirectory .. '/Custom Sounds/TCAS_click_L.wav')
local button_sound_R = loadSample(moduleDirectory .. '/Custom Sounds/TCAS_click_R.wav')

local panel_x=0.2526137
local panel_z=-23.014328
local dist_gain=5


local function inn_balance (src_x, src_z, x, z , cam_hdg)

	local hdg_rad = math.rad(cam_hdg)
	-- local x_s = acf_x + src_x * math.cos(hdg_rad) - src_z * math.sin(hdg_rad)
	-- local z_s = acf_z + src_x * math.sin(hdg_rad) + src_z * math.cos(hdg_rad)
	local dist = math.sqrt(math.pow(src_x - x, 2) + math.pow(src_z - z, 2))
	
	if dist < 1 then dist = 1 end
	
	local angle2source = cam_hdg + math.deg(math.atan2(x - src_x, z - src_z)) -- angle from camera to the source
	while angle2source > 180 do angle2source = angle2source - 360 end
	while angle2source < -180 do angle2source = angle2source + 360 end
	local ch_L = (0.2/math.pow(dist,2) + (1 + math.sin(math.rad(angle2source))) ) 
	local ch_R = (0.2/math.pow(dist,2) + (1 + math.sin(math.rad(-angle2source))) )
	if ch_L > 1 then ch_L = 1 end
	if ch_R > 1 then ch_R = 1 end

	
	-- local ch_L = 0.4 + (1 + math.sin(math.rad(cam_hdg))) * 0.7 * 0.6 + (1 - dist / 20)	
	
	-- local ch_R = 0.4 + (1 + math.sin(math.rad(-cam_hdg))) * 0.7 * 0.6 + (1 - dist / 20)
	
	return ch_L, ch_R
end

local passed = get(frame_time)


-- sound the buttons
-- local but_view_last = get(but_view)
-- local but_empty_last = get(but_empty)
-- local but_down_last = get(but_down)
local but_up_last = get(but_up)
--local egpws_control_last = get(egpws_control)
--local egpws_contr_gs_last = get(egpws_contr_gs)



local function buttons_check()

	-- local but_view_sw = get(but_view)
	-- local but_empty_sw = get(but_empty)
	-- local but_down_sw = get(but_down)
	local but_up_sw = get(but_up) + get(egpws_control)
	--local egpws_control_sw = get(egpws_control)
	--local egpws_contr_gs_sw = get(egpws_contr_gs)	

	
	if but_up_last ~= but_up_sw then
		local z_pos=get(pilot_Z)
		local z_pos=get(pilot_Z)
		local x_pos=get(pilot_X)
		local plt_hdg=get(pilot_head)
		local gain_L, gain_R = inn_balance (panel_x, panel_z, x_pos, z_pos , plt_hdg)
		gain_L=gain_L*1000
		gain_R=gain_R*1000
		local dist=1
		if z_pos-panel_z~=0 then
			dist=math.min(1,1/math.sqrt(math.pow(z_pos-panel_z,2)+math.pow(x_pos-panel_x,2))/dist_gain)
		end
		setSampleGain(button_sound_L,gain_L*dist)
		setSampleGain(button_sound_R,gain_R*dist)
		playSample(button_sound_L, false)
		playSample(button_sound_R, false)
	end
	

	-- but_view_last = but_view_sw
	-- but_empty_last = but_empty_sw
	-- but_down_last = but_down_sw
	but_up_last = but_up_sw
	-- egpws_control_last = egpws_control_sw
	-- egpws_contr_gs_last = egpws_contr_gs_sw
	

end


local egpws_alarm_1_last = get(egpws_alarm_1)
local egpws_alarm_2_last = get(egpws_alarm_2)
local egpws_relief_last = get(egpws_relief)
local egpws_mode_last = get(egpws_mode)

local egpws_alarm_1_cap_last = get(egpws_alarm_1_cap)
local egpws_alarm_2_cap_last = get(egpws_alarm_2_cap)



local function switchers_check()

	local egpws_alarm_1_sw = get(egpws_alarm_1)
	local egpws_alarm_2_sw = get(egpws_alarm_2)
	local egpws_relief_sw = get(egpws_relief)
	local egpws_mode_sw = get(egpws_mode)
	
	local changes = egpws_alarm_1_sw + egpws_alarm_2_sw + egpws_relief_sw
	changes = changes - egpws_alarm_1_last - egpws_alarm_2_last - egpws_relief_last
	
	if changes ~= 0 then
		playSample (switcher_sound, false)
	end
	
	-- caps
	local egpws_alarm_1_cap_sw = get(egpws_alarm_1_cap)
	local egpws_alarm_2_cap_sw = get(egpws_alarm_2_cap)
	
	if egpws_alarm_1_cap_sw + egpws_alarm_2_cap_sw - egpws_alarm_1_cap_last - egpws_alarm_2_cap_last ~= 0 then
		playSample(cap_sound, false)
	end
	
	
	egpws_alarm_1_last = egpws_alarm_1_sw
	egpws_alarm_2_last = egpws_alarm_2_sw
	egpws_relief_last = egpws_relief_sw
	egpws_mode_last = egpws_mode_sw
	
	egpws_alarm_1_cap_last = egpws_alarm_1_cap_sw
	egpws_alarm_2_cap_last = egpws_alarm_2_cap_sw

end




local pull_up_lit = 0
local pull_up_counter = 0

local check_alt_left_lit = 0
local check_alt_left_counter = 0

local check_alt_right_lit = 0
local check_alt_right_counter = 0

local terrain_lit = 0
local terrain_counter = 0

local gs_lit = 0
local gs_counter = 0

local fail_lit = 0
local fail_counter = 0

local function lamps()

	local test_btn = get(test_lamps) * math.max((get(bus27_volt_right) - 10) / 18.5, 0)
	local day_night = 1 - get(day_night_set) * 0.25
	local lamps_brt = math.max((math.max(get(bus27_volt_left), get(bus27_volt_right)) - 10) / 18.5, 0) * day_night
	
	local taws_msg = get(taws_message)
    local ssos_alarm = get(ssos_alarmmsg)
	local alarm = get(egpws_alarm_1)
	
	
	-- pull up
	local pull_up = taws_msg == 1
	
	pull_up_counter = pull_up_counter + passed
	
	if pull_up and pull_up_counter > 0.5 then 
		pull_up_lit = 1 - pull_up_lit
		pull_up_counter = 0
	elseif not pull_up then pull_up_lit = 0 end
	
	local pull_up_lamp_brt = math.max(pull_up_lit * lamps_brt * alarm, test_btn)
	set(pull_up_lamp, pull_up_lamp_brt)
	
	
	-- check alt left
	local check_alt_left = get(taws_alt_left) == 1 or ssos_alarm == 1
	
	check_alt_left_counter = check_alt_left_counter + passed
	
	if check_alt_left and check_alt_left_counter > 0.5 then 
		check_alt_left_lit = 1 - check_alt_left_lit
		check_alt_left_counter = 0
	elseif not check_alt_left then check_alt_left_lit = 0 end
	
	local check_alt_left_lamp_brt = math.max(check_alt_left_lit * lamps_brt * alarm, test_btn)
	set(check_alt_left_lamp, check_alt_left_lamp_brt)
	
	
	
	
	-- check alt right
	local check_alt_right = get(taws_alt_right) == 1 or ssos_alarm == 1
	
	check_alt_right_counter = check_alt_right_counter + passed
	
	if check_alt_right and check_alt_right_counter > 0.5 then 
		check_alt_right_lit = 1 - check_alt_right_lit
		check_alt_right_counter = 0
	elseif not check_alt_right then check_alt_right_lit = 0 end
	
	local check_alt_right_lamp_brt = math.max(check_alt_right_lit * lamps_brt * alarm, test_btn)
	set(check_alt_right_lamp, check_alt_right_lamp_brt)
	
	
	-- terrain
	local terrain = taws_msg == 4 or taws_msg == 5 or taws_msg == 6 or get(mode_set) == 5
	
	terrain_counter = terrain_counter + passed
	
	if terrain and terrain_counter > 0.5 then 
		terrain_lit = 1 - terrain_lit
		terrain_counter = 0
	elseif not terrain then terrain_lit = 0 end
	
	local warning_terrain_lamp_brt = math.max(terrain_lit * lamps_brt * alarm, test_btn)
	set(warning_terrain_lamp, warning_terrain_lamp_brt)
	
	
	-- glideslope
	local gs = taws_msg == 13
	
	gs_counter = gs_counter + passed
	
	if gs and gs_counter > 0.5 then 
		gs_lit = 1 - gs_lit
		gs_counter = 0
	elseif not gs then gs_lit = 0 end
	
	local gs_low_lamp_brt = math.max(gs_lit * lamps_brt * alarm, test_btn)
	set(gs_low_lamp, gs_low_lamp_brt)
	
	
	
	-- failure
	local fail = get(mode_set) == 5 or get(mode_set) == 10 -- test or fail
	
	fail_counter = fail_counter + passed
	
	if fail and fail_counter > 0.5 then 
		fail_lit = 1 - fail_lit
		fail_counter = 0
	elseif not fail then 
		fail_lit = 0 
	end
	
	local srpbz_fail_lamp_brt = math.max(fail_lit * lamps_brt, test_btn) -- fake
	set(srpbz_fail_lamp, srpbz_fail_lamp_brt)
	
	

end






-- СРПБЗ panel buttons, lighting and overhead switch (moved from xtlua T154.egpws, 2026-12-23)
defineProperty("srpbz", globalPropertyf("tu154b2/custom/kontur/srpbz")) -- overhead switch СРПБЗ
defineProperty("dis_sound", globalPropertyf("tu154b2/custom/egpws/dis_sound")) -- ЗВУК ЗАПР
defineProperty("dis_gear", globalPropertyf("tu154b2/custom/egpws/dis_gear")) -- ШАС ЗАПР
defineProperty("dis_flaps", globalPropertyf("tu154b2/custom/egpws/dis_flaps")) -- ЗАКР ЗАПР
defineProperty("dis_rppz", globalPropertyf("tu154b2/custom/egpws/dis_rppz")) -- РППЗ ЗАПР
defineProperty("dis_gs", globalPropertyf("tu154b2/custom/egpws/dis_gs")) -- ГЛСД ЗАПР
defineProperty("srpbz_lit", globalPropertyf("tu154m/custom/kontur/srpbz_lit"))
defineProperty("srpbz_lit_set", globalPropertyf("tu154m/custom/kontur/srpbz_lit_set"))
defineProperty("srpbz_rppz_lit", globalPropertyf("tu154m/custom/kontur/srpbz_rppz_lit"))
defineProperty("srpbz_sppz_lit", globalPropertyf("tu154m/custom/kontur/srpbz_sppz_lit"))
defineProperty("srpbz_test_lit", globalPropertyf("tu154m/custom/kontur/srpbz_test_lit"))
defineProperty("sppz_fail", globalPropertyi("tu154b2/custom/taws/sppz_fail"))
defineProperty("rppz_fail", globalPropertyi("tu154b2/custom/taws/rppz_fail"))
defineProperty("on_ground", globalPropertyi("sim/flightmodel/failures/onground_all"))
defineProperty("bus36_volt_left", globalPropertyf("tu154b2/custom/elec/bus36_volt_left"))
defineProperty("bus36_volt_right", globalPropertyf("tu154b2/custom/elec/bus36_volt_right"))
defineProperty("startup_running", globalPropertyi("sim/operation/prefs/startup_running"))

local dis_buttons = { dis_sound, dis_gear, dis_flaps, dis_rppz, dis_gs }

local function set_dis_buttons(value)
	for _, button in ipairs(dis_buttons) do set(button, value) end
end

local function srpbz_command(name, description, action)
	sasl.registerCommandHandler(sasl.createCommand(name, description), 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then
			action()
			set(but_up, 1) -- click sound
		elseif phase == SASL_COMMAND_END then
			set(but_up, 0)
		end
		return 0
	end)
end

local function dis_toggle(button)
	return function()
		if get(button) == 0 and get(srpbz) > 0 then set(button, 1) else set(button, 0) end
	end
end

srpbz_command("egpws/qfeqnh_chng", "EGPWS QFEQNH change", function()
	if get(srpbz) > 0 then
		if get(egpws_mode) == 0 then set(egpws_mode, 1) else set(egpws_mode, 0) end
	end
end)
srpbz_command("egpws/dis_sound", "EGPWS Disable sound", dis_toggle(dis_sound))
srpbz_command("egpws/dis_gear", "EGPWS Disable gear", dis_toggle(dis_gear))
srpbz_command("egpws/dis_flaps", "EGPWS Disable flaps", dis_toggle(dis_flaps))
srpbz_command("egpws/dis_rppz", "EGPWS Disable rppz", dis_toggle(dis_rppz))
srpbz_command("egpws/dis_gs", "EGPWS Disable GS", dis_toggle(dis_gs))

-- overhead switch (its click sound is made in overhead/overhead.lua)
sasl.registerCommandHandler(sasl.createCommand("srpbz/onoff", "SRPBZ ON/OFF"), 0, function(phase)
	if phase == SASL_COMMAND_BEGIN then
		if get(srpbz) > 0 then set(srpbz, 0) else set(srpbz, 1) end
	end
	return 0
end)

if get(startup_running) > 0 then set(srpbz, 1) end -- loaded with engines running: switch on

local srpbz_test_was_on = false

local function srpbz_panel()
	local mode = get(mode_set)

	-- starting, test or failure: the failure lamp is lit
	if mode > 3 and (get(bus27_volt_left) > 5 or get(bus27_volt_right) > 5) then set(srpbz_fail_lamp, 1) end

	if get(srpbz) > 0 and (get(bus36_volt_left) > 0 or get(bus36_volt_right) > 0) then
		local light = get(srpbz_lit_set)
		set(srpbz_lit, light)
		set(srpbz_sppz_lit, (get(sppz_fail) > 0 or mode == 5) and light or 0)
		set(srpbz_rppz_lit, (get(rppz_fail) > 0 or mode == 5) and light or 0)
		set(srpbz_test_lit, get(on_ground) > 0 and light or 0)
	else
		set_dis_buttons(0)
		set(srpbz_lit, 0)
		set(srpbz_sppz_lit, 0)
		set(srpbz_rppz_lit, 0)
		set(srpbz_test_lit, 0)
	end

	if mode == 5 then -- test: everything lit
		srpbz_test_was_on = true
		set_dis_buttons(-1)
		set(egpws_mode, -1)
	elseif srpbz_test_was_on then
		srpbz_test_was_on = false
		set_dis_buttons(0)
		set(egpws_mode, 1)
	end
end

-- the two electronic altimeters differ by more than 60 m: both lamps are lit (moved from xtlua T154.vbe_cm, 2026-12-23)
defineProperty("vbe_1_on", globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_1_on"))
defineProperty("vbe_2_on", globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_2_on"))
defineProperty("vbe_alt_left", globalPropertyf("tu154b2/custom/gauges/alt/vbe_alt_left"))
defineProperty("vbe_alt_right", globalPropertyf("tu154b2/custom/gauges/alt/vbe_alt_right"))

local function altimeters_differ()
	local power = get(bus27_volt_left) > 0 and get(bus27_volt_right) > 0 and get(vbe_1_on) > 0 and get(vbe_2_on) > 0
	if power and get(ssos_alarmmsg) == 0 and math.abs(get(vbe_alt_left) - get(vbe_alt_right)) > 60 then
		set(check_alt_left_lamp, 1)
		set(check_alt_right_lamp, 1)
	end
end

function update()
	
	passed = get(frame_time)
	
	buttons_check()
	--switchers_check()
	
	lamps()
	altimeters_differ()
	srpbz_panel()
	
	if get(brightness) < 0.1 then set(brightness, 0.1) end

end