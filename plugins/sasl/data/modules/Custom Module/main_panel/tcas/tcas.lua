-- this is TCAS root
size = {2048, 2048}


-- TCAS / transponder head of cockpit v2, and the display power for cockpit v1 (its panel is mfd640.lua).
-- 2026-12-23: moved here from xtlua (T154.tcasCAS67), same behaviour.
local T = "tu154m/custom/tcas2000/"
local B = "tu154b2/custom/"

local mode = globalPropertyf(T .. "mode") -- -1 = test, 0 = STBY, 1 = ON, 2 = ALT, 3 = VFR, 4 = TA, 5 = T/RA
local knob_l1 = globalPropertyf(T .. "l1")
local knob_l2 = globalPropertyf(T .. "l2")
local knob_r1 = globalPropertyf(T .. "r1")
local knob_r2 = globalPropertyf(T .. "r2")
local show_id = globalPropertyf(T .. "atcfid") -- 1 = flight ID, 0 = transponder code
local select_12 = globalPropertyf(T .. "sel12")
local display_on = globalPropertyf(T .. "tcas_pwr")
local line_1 = globalPropertys(T .. "line1")
local line_2 = globalPropertys(T .. "line2")
local line_1_sc = globalPropertys(T .. "line1_sc") -- SmartCopilot
local line_2_sc = globalPropertys(T .. "line2_sc")
local ta_sel = globalPropertyf(T .. "ta_sel")
local ta_sel_l = globalPropertyf(T .. "ta_sel_l")
local ta_sel_r = globalPropertyf(T .. "ta_sel_r")
local screen_test = globalPropertyf(T .. "cas67_screen_test")
local reply = globalPropertyf(T .. "cas67_reply")
local head_code = globalPropertyf(T .. "code")

local id_char = {}
for i = 1, 8 do id_char[i] = globalPropertyi(B .. "tcas2000/flt_no_" .. i) end
local vfr_code = globalPropertyi(B .. "tcas2000/sqwk_vfr")

local cockpit_v1 = globalPropertyi(B .. "b2/kontur_on") -- 1 = cockpit v1, 0 = cockpit v2
local screen_mode = globalPropertyi(B .. "tcas/screen_mode") -- 100 = off, -1 = fail, -10 = IDENT
local mode_switch = globalPropertyi(B .. "switchers/tcas/tcas_mode")
local button_sound = globalPropertyi(B .. "tcas/tcas_button")
local level_mode = globalPropertyi(B .. "tcas/level_mode")
local range_set = globalPropertyi(B .. "tcas/range_set")
local fl_mode = globalPropertyi(B .. "tcas/fl_mode")
local tcas_mode = globalPropertyi(B .. "tcas/mode_set")
local tcas_fail = globalPropertyi(B .. "tcas/tcas_fail")
local alt_fail = globalPropertyi(B .. "tcas/tcas_alt_fail")
local transponder_on = globalPropertyi(B .. "switchers/ovhd/tra_67_on") -- overhead CAS-67 ОТВЕТЧИК
local bus27_left = globalPropertyf(B .. "elec/bus27_volt_left")
local bus27_right = globalPropertyf(B .. "elec/bus27_volt_right")
local frame_time = globalPropertyf(B .. "time/frame_time")
local ismaster = globalPropertyi("scp/api/ismaster")
local startup_running = globalPropertyi("sim/operation/prefs/startup_running")

local sent_code = globalPropertyi("sim/cockpit2/radios/actuators/transponder_code")
local sent_id = globalPropertys("sim/cockpit2/radios/actuators/flight_id")
local transponder_light = globalPropertyi("sim/cockpit/radios/transponder_light")
local transponder_fail = globalPropertyi("sim/operation/failures/rel_xpndr")
local pressure_altitude = globalPropertyf("sim/flightmodel2/position/pressure_altitude")
local ping_pong = globalPropertyf("sim/graphics/animation/ping_pong_2")

-- 1-26 = A-Z, 27 = blank, 28-37 = 0-9, 38 = the mark shown for a blank while it is being set
local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789("
local WORD = { [0] = "STBY", [1] = "ON  ", [2] = "ALT ", [4] = "TA  ", [5] = "T/RA" }
local BLANK = "    "

local digit = { 0, 0, 0, 0 } -- the four digits of the head
local cursor = 0 -- digit or character being set, 0 = none
local cursor_time = 0
local fl_time = 0
local vfr_time = 0
local vfr_done = false
local test_time = 0
local mode_before = 0
local power_27 = false
local start_on = get(startup_running) > 0 and 3 or 0 -- loaded with engines running: seconds of steady power until the start is done

local function digits_from(code)
	digit[1] = math.floor(code * 0.001)
	digit[2] = math.floor(code * 0.01) - digit[1] * 10
	digit[3] = math.floor(code * 0.1) - digit[1] * 100 - digit[2] * 10
	digit[4] = code - digit[1] * 1000 - digit[2] * 100 - digit[3] * 10
end

local function code_from_digits()
	return digit[1] * 1000 + digit[2] * 100 + digit[3] * 10 + digit[4]
end

local function char(i)
	return string.sub(CHARS, i, i)
end

-- ===== knobs and buttons =====
local function turn(knob, up)
	local angle = get(knob)
	if up then
		set(knob, angle > 0 and angle - 36 or 324)
	else
		set(knob, angle < 324 and angle + 36 or 0)
	end
end

local function change_range(up)
	local range = get(range_set)
	if up then
		if get(screen_mode) < 100 and range < 4 then set(range_set, range + 1) end
	elseif range < 100 and range > 0 then
		set(range_set, range - 1)
	end
	turn(knob_l1, up)
end

local function change_level(up)
	local level = get(level_mode)
	if get(screen_mode) < 100 then
		if up and level > -1 then set(level_mode, level - 1) end
		if not up and level < 1 then set(level_mode, level + 1) end
	end
	turn(knob_l2, up)
end

local function change_mode(up)
	local now = get(mode)
	if get(screen_mode) < 100 and get(screen_test) == 0 and get(show_id) == 0 then
		if up and now < 5 then set(mode, now + 1) end
		if not up and now > -1 then set(mode, now - 1) end
	end
	turn(knob_r1, up)
end

local function change_value(up)
	if get(show_id) == 0 then
		if cursor >= 1 and cursor <= 4 then digit[cursor] = (digit[cursor] + (up and 1 or -1)) % 8 end
	elseif cursor >= 1 and cursor <= 8 then
		local i = get(id_char[cursor])
		if up then
			i = i < 37 and i + 1 or 1
		else
			i = i > 1 and i - 1 or 37
		end
		set(id_char[cursor], i)
	end
	cursor_time = 50
	turn(knob_r2, up)
end

local function screen_ready()
	local screen = get(screen_mode)
	return screen < 5 and screen > -1
end

local function press_id()
	if screen_ready() then
		set(show_id, get(show_id) < 1 and 1 or 0)
		cursor = 0
	end
end

local function press_12()
	if screen_ready() then set(select_12, get(select_12) < 1 and 1 or 0) end
end

local function press_power()
	if power_27 and get(transponder_on) > 0 then
		if get(display_on) > 0 then
			set(display_on, 0)
			set(show_id, 0)
		else
			set(display_on, 1)
		end
	end
end

local function press_cursor()
	local last
	if screen_ready() and get(show_id) == 0 then
		last = 4
	elseif get(show_id) == 1 then
		last = 8
	end
	if last then
		cursor = cursor < last and cursor + 1 or 0
		cursor_time = 50
	end
end

local cursor_held = 0
local function hold_cursor() -- held for more than 4 seconds: flight level
	cursor_held = cursor_held + get(frame_time)
	if cursor_held > 4 then
		set(fl_mode, 1)
		cursor = 0
	end
end

local function command(name, description, handler)
	sasl.registerCommandHandler(sasl.createCommand("tcas2000/" .. name, description), 0, function(phase)
		handler(phase)
		return 0
	end)
end

for _, knob in ipairs({ { "l1", "L1", change_range }, { "l2", "L2", change_level }, { "r1", "R1", change_mode }, { "r2", "R2", change_value } }) do
	command(knob[1] .. "_up", "TCAS2000 " .. knob[2] .. " u", function(phase) if phase == SASL_COMMAND_BEGIN then knob[3](true) end end)
	command(knob[1] .. "_dn", "TCAS2000 " .. knob[2] .. " d", function(phase) if phase == SASL_COMMAND_BEGIN then knob[3](false) end end)
end

for _, button in ipairs({ { "lpush", "LPUSH", press_power }, { "rpush", "RPUSH", press_cursor, hold_cursor }, { "12btn", "12 BTN", press_12 }, { "fidbtn", "FID BTN", press_id } }) do
	command(button[1], "TCAS2000 " .. button[2], function(phase)
		if phase == SASL_COMMAND_BEGIN then
			cursor_held = 0
			button[3]()
			set(button_sound, 1)
		elseif phase == SASL_COMMAND_END then
			set(button_sound, 0)
		elseif button[4] then
			button[4]()
		end
	end)
end

-- ===== display =====
local function show(upper, lower)
	set(line_1, upper)
	if lower then set(line_2, lower) end
end

local function flight_level()
	local text = "----"
	if get(alt_fail) == 0 then
		local level = math.floor(get(pressure_altitude) / 100)
		if level < 10 then
			text = "000" .. level
		elseif level < 100 then
			text = "00" .. level
		elseif level < 1000 then
			text = "0" .. level
		else
			text = tostring(level)
		end
	end
	show(text, " FL ")
end

local function blink_on()
	return math.abs(get(ping_pong)) > 0.5
end

local function show_code()
	local text = ""
	for i = 1, 4 do
		text = text .. ((i == cursor and not blink_on()) and " " or digit[i])
	end
	show(text)

	local screen = get(screen_mode)
	local now = get(mode)
	if screen == -1 then
		show(text, "FAIL")
		set(reply, 0)
	elseif screen == -10 then
		show(text, "IDNT")
		set(reply, 0)
	elseif now == -1 then -- test
		if test_time > 6 then
			show("))))", "))))")
			set(screen_test, -2)
		else
			flight_level()
			set(screen_test, -1)
		end
		set(reply, 0)
	elseif now == 3 then
		show(text, "VFR ")
		set(reply, get(transponder_light))
		if cursor ~= 0 then set(vfr_code, code_from_digits()) end
		if vfr_done then -- the VFR code is now the code, back to the mode before
			local code = get(vfr_code)
			digits_from(code)
			set(head_code, code)
			set(sent_code, code)
			set(mode, mode_before)
		end
	else
		show(text, WORD[now])
		set(reply, now == 0 and 0 or get(transponder_light))
		mode_before = now
	end
end

local function show_flight_id()
	if get(screen_mode) == -10 then set(show_id, 0) end
	local text = ""
	for i = 1, 8 do
		local c = get(id_char[i])
		if i == cursor then
			if not blink_on() or c < 1 or c > 37 then
				c = 27
			elseif c == 27 then
				c = 38
			end
		elseif c < 1 or c > 37 then
			c = 27
		end
		text = text .. char(c)
	end
	show(string.sub(text, 1, 4), string.sub(text, 5, 8))
end

local function head_logic(passed)
	-- test
	if get(mode) == -1 and test_time < 1 then test_time = 8 end
	if test_time > 1 then
		test_time = test_time - passed
		if test_time < 2 and get(mode) == -1 then
			set(mode, 0)
			set(screen_test, 0)
		end
		if get(display_on) == 0 then
			set(screen_test, 0)
			test_time = 0
		end
	end

	local screen = get(screen_mode)
	if screen < 100 then
		local id = ""
		for i = 1, 7 do
			local c = get(id_char[i])
			id = id .. char((c < 1 or c > 37) and 27 or c)
		end
		set(sent_id, id)

		if screen > -1 then
			if get(cockpit_v1) == 1 then -- the v1 panel sets the code; the head follows, so v2 continues with the same one
				local code = get(sent_code)
				set(head_code, code)
				digits_from(code)
			else
				local code = code_from_digits()
				set(head_code, code)
				set(sent_code, code)
			end
		end

		if get(transponder_fail) > 0 or get(select_12) > 0 then
			show("////", blink_on() and "FAIL" or BLANK)
			set(reply, 0)
		elseif get(mode) > 3 and get(tcas_fail) > 0 then
			set(mode, 2)
		elseif get(fl_mode) == 1 then
			flight_level()
		elseif get(show_id) == 0 then
			show_code()
		else
			show_flight_id()
		end
	else
		digits_from(get(head_code))
		set(mode, 0)
		show("////", "FAIL")
	end
	set(line_1_sc, get(line_1))
	set(line_2_sc, get(line_2))
end

-- TA/RA selectors of the variometers: 0 -> 0.5 (pressed) -> 1 -> 0.4 (pressed) -> 0
local function ta_selector()
	local now = get(ta_sel)
	local pressed = get(ta_sel_l) + get(ta_sel_r) > 0
	if get(tcas_mode) > 2 and pressed and now == 0 then
		set(ta_sel, 0.5)
	elseif now == 0.5 and not pressed then
		set(ta_sel, 1)
	elseif now == 1 and pressed then
		set(ta_sel, 0.4)
	elseif math.abs(now - 0.4) < 0.01 and not pressed then
		set(ta_sel, 0)
	end
end

function update()
	local passed = get(frame_time)
	local v1 = get(cockpit_v1) == 1

	ta_selector()

	if get(transponder_on) < 1 and get(screen_mode) < 100 then set(screen_mode, -1) end

	if get(fl_mode) > 0 then
		fl_time = fl_time - 0.05
		if fl_time < 2 then set(fl_mode, 0) end
	else
		fl_time = 40
	end

	if cursor > 0 and cursor_time > 0 then
		cursor_time = cursor_time - 4 * passed
		if cursor_time < 2 then cursor = 0 end
	end

	power_27 = get(bus27_left) > 5 or get(bus27_right) > 5
	if not (power_27 and get(transponder_on) > 0) then
		set(display_on, 0)
		if start_on > 0 then start_on = 3 end
	elseif start_on > 0 then -- loaded with engines running: on by itself, in STBY
		start_on = start_on - passed
		set(display_on, 1)
	elseif v1 then -- the v1 panel has no power button
		set(display_on, 1)
	end
	if get(display_on) < 1 then
		set(screen_mode, 100)
		set(mode, 0)
		set(level_mode, 0)
		set(range_set, 3)
	end

	-- in v1 the mode knob of the v1 panel sets the mode itself
	if not v1 then
		local now = get(mode)
		set(mode_switch, now < 3 and now or now - 1)
	end

	if get(ismaster) ~= 1 then
		head_logic(passed)
	else
		set(line_1, string.sub(get(line_1_sc), 1, 4))
		set(line_2, string.sub(get(line_2_sc), 1, 4))
	end

	if get(mode) == 3 then
		if vfr_time > 0 and cursor == 0 then vfr_time = vfr_time - passed end
	else
		vfr_time = 3
		vfr_done = false
	end
	if vfr_time <= 0 or get(screen_mode) == -10 then vfr_done = true end

	updateAll(components)
end


components = {
	
	tcas_panel {
		position = {0, 0, size[1], size[2]},
	},

	so72_panel {
		position = {23, 1046, 440, 167},
	},
	
	tcas_logic {
		position = {0, 0, size[1], size[2]},
	},
	
	tcas_gau {
		position = {11, 11, 482, 530},
		side = 1,
	},

	tcas_gau {
		position = {518, 11, 482, 530},
		var_on = globalPropertyi("tu154b2/custom/switchers/ovhd/var_right"),  -- оерхед. вар лев
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"), -- напряжение сети 27
		bus115_volt = globalPropertyf("tu154b2/custom/elec/bus115_3_volt"), -- напряжение на сети 115в
		vsi_brt = globalPropertyf("tu154b2/custom/gauges/vsi/vsi_brt_right"),  -- яркость
		vvi_int2 = globalPropertyf("tu154b2/custom/gauges/vvi_right"), -- VVI
		vvi_int = globalPropertyf("sim/custom/gauges/vvi_right_new"), -- VVI
		vvi_fail = globalPropertyi("sim/operation/failures/rel_cop_vvi"), -- fail
		vvi = globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_copilot"),
		static_fail = globalPropertyi("sim/operation/failures/rel_static"),
		side = 2,
	},
	
	
	

}