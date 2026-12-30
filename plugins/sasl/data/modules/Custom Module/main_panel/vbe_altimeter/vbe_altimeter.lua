-- this is an electronic altimeter
size = {424, 424}

defineProperty("gauge_num", 0)

-- current altitude
--defineProperty("msl_alt", globalPropertyf("sim/flightmodel2/position/pressure_altitude"))  -- 
defineProperty("p_stat", globalPropertyf("tu154b2/custom/svs/p_s_smoothed"))
defineProperty("temp", globalPropertyf("sim/weather/aircraft/temperature_ambient_deg_c"))
--defineProperty("msl_press", globalPropertyf("sim/weather/barometer_sealevel_inhg"))  -- pressire at sea level in.Hg
-- failures
defineProperty("static_fail", globalPropertyi("sim/operation/failures/rel_static"))  -- static fail
-- enviroment
defineProperty("external_view", globalPropertyi("sim/graphics/view/view_is_external"))
-- sources
defineProperty("alt_mtr", globalPropertyf("tu154b2/custom/gauges/alt/vbe_alt_left"))  -- indicated altitude in meters
defineProperty("pressure", globalPropertyf("tu154b2/custom/gauges/alt/vbe_press_left"))  -- pressure in hPa
defineProperty("brt_knob", globalPropertyf("tu154b2/custom/gauges/alt/vbe_brt_left"))  -- brightness knob
defineProperty("press_knob", globalPropertyi("tu154b2/custom/gauges/alt/vbe_press_knob_left"))  -- pressure knob
defineProperty("fl_knob", globalPropertyi("tu154b2/custom/gauges/alt/vbe_fl_knob_left"))  -- flight level knob
defineProperty("vbe_mode", globalPropertyi("tu154b2/custom/gauges/alt/vbe_mode_left"))  -- meters/feet mode

defineProperty("vbe_flightlevel", globalPropertyf("tu154b2/custom/gauges/alt/vbe_flightlevel_left"))  -- эшелон

defineProperty("mode_button", globalPropertyi("tu154b2/custom/gauges/alt/vbe_mode_but_left"))  -- mode button

defineProperty("bus27_volt", globalPropertyf("tu154b2/custom/elec/bus27_volt_left")) -- напряжение сети 27
defineProperty("bus115_volt", globalPropertyf("tu154b2/custom/elec/bus115_1_volt")) -- напряжение на сети 115в

defineProperty("vbe_on", globalPropertyi("tu154b2/custom/switchers/ovhd/vbe_1_on"))  -- power switcher

defineProperty("vbe_std", globalPropertyi("tu154b2/custom/gauges/alt/vbe_std_left"))  -- включение стандартного давления
-- time
defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- flight time

-- caps
defineProperty("sensors_caps", globalPropertyi("tu154b2/custom/anim/sensors_caps"))  -- чехлы и крышки

defineProperty("warning_volume_ratio", globalPropertyf("sim/operation/sound/warning_volume_ratio")) -- 

-- failures
defineProperty("fail", globalPropertyi("sim/operation/failures/rel_ss_alt")) -- 



-- Smart Copilot
defineProperty("ismaster", globalPropertyf("scp/api/ismaster")) -- Master. 0 = plugin not found, 1 = slave 2 = master
defineProperty("hascontrol_1", globalPropertyf("scp/api/hascontrol_1")) -- Have control. 0 = plugin not found, 1 = no control 2 = has control

-- Kontur

kontur_90th = globalPropertyi("sim/custom/b2/kontur_90th") -- 
vbe_side = globalPropertyi("tu154b2/custom/switchers/vbe_select")
vbe_msl = globalPropertyf("tu154b2/custom/gauges/alt/vbe_msl")
real_alt = globalPropertyi("sim/custom/t154cfg/ppd_icing")
sim_alt = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
sim_alt_2 = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_copilot")
qnh_set = globalPropertyf("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_pilot")
qnh_set_2 = globalPropertyf("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_copilot")
--defineProperty("db1", globalPropertyf("tu154b2/custom/controlls/debug1"))



-- load images
defineProperty("scale_img", loadImage("vbe_scale.png", 0, 82, 424, 424))
defineProperty("green_img", loadImage("vbe_scale.png", 445, 450, 60, 60))
defineProperty("yellow_img", loadImage("vbe_scale.png", 445, 387, 60, 60))
defineProperty("hpa_rus_img", loadImage("vbe_scale.png", 441, 346, 68, 35))
defineProperty("hpa_eng_img", loadImage("vbe_scale.png", 441, 304, 68, 35))
defineProperty("borderg_img", loadImage("vbe_scale.png", 5, 3, 153, 50))
defineProperty("ft_img", loadImage("vbe_scale.png", 448, 259, 46, 35))
defineProperty("mtr_img", loadImage("vbe_scale.png", 448, 224, 46, 35))
defineProperty("ALT_img", loadImage("vbe_scale.png", 437, 182, 68, 33))
defineProperty("PR_img", loadImage("vbe_scale.png", 266, 14, 107, 36))
defineProperty("E_img", loadImage("vbe_scale.png", 442, 122, 27, 46))
defineProperty("minus_img", loadImage("vbe_scale.png", 442, 128, 27, 35))
defineProperty("needle_img", loadImage("vbe_scale.png", 178, 8, 320, 6))
defineProperty("digitsImage", loadImage("black_digit_strip.png", 12, 195, 40, 784))
defineProperty("bold_digitsImage", loadImage("bold_digit_strip.png", 12, 195, 40, 784))

-- sounds
local switcher_sound = loadSample(moduleDirectory .. '/Custom Sounds/metal_switch.wav')
local vbe_alarm_snd = loadSample(moduleDirectory .. '/Custom Sounds/vbe_alarm.wav')

local power = true
local mode = get(vbe_mode) -- 0 - meters, 1 - feet
local brightness = 0.5

local mod_but_last = 0

local press = get(pressure)
local press_knob_last = get(press_knob)
local fl_knob_last = get(fl_knob)

local flight_level_show = 0
local flight_level = 0

local show_border = true

--local vbe_MSL = 0
local altitude_ft = 0
local altitude_mtr = 0
local altitude_msl = 0
local altitude_100 = 250
local altitude_1000 = 15
local show_E = false
local minus_10 = true
local minus_1 = false
local negative = false
local needle_angle = 0
local show_pr2 = false

local test = false
local self_test_timer = 0

local border_mode = 0 -- 0 - hide, 1 - blink, 2 - show
local border_blink_timer = 0
local mode_last = border_mode
local switcher_last = get(vbe_on)

-- H and P knobs (moved from xtlua T154.vbe_cm, 2026-12-23). Holding a knob counts real time, at the pace of 25 FPS
local side_name = get(gauge_num) == 0 and "left" or "right"
local side_letter = get(gauge_num) == 0 and "l" or "r"
local h_rot = globalPropertyf("tu154m/custom/gauges/alt/vbe_"..side_name.."_h_rot")
local p_rot = globalPropertyf("tu154m/custom/gauges/alt/vbe_"..side_name.."_p_rot")
local h_push = globalPropertyf("tu154m/custom/gauges/alt/vbe_"..side_name.."_h_push")
local p_push = globalPropertyf("tu154m/custom/gauges/alt/vbe_"..side_name.."_p_push")
local alt_thousands = globalPropertyf("tu154m/custom/gauges/alt/vbe_cm_"..side_letter.."_alt_1000")
local alt_hundreds = globalPropertyf("tu154m/custom/gauges/alt/vbe_cm_"..side_letter.."_alt_100")

local knob_held = 0 -- how long the knob is held, seconds
local knob_step_timer = 0
local knob_mode_last = 0

local function knobs_powered()
	return get(bus27_volt) > 0 and get(vbe_on) > 0
end

-- number of steps due in this frame, one step every "period" seconds
local function knob_steps(period)
	knob_step_timer = knob_step_timer + get(frame_time)
	local steps = math.floor(knob_step_timer / period + 0.001)
	knob_step_timer = knob_step_timer - steps * period
	return steps
end

local function knob_command(name, description, handler)
	sasl.registerCommandHandler(sasl.createCommand("vbe/vbe_"..side_letter.."_"..name, "VBE_"..string.upper(side_letter).." "..description), 0, function(phase)
		if phase == 0 then
			knob_held = 0
			knob_step_timer = 0
		elseif phase == 1 then
			knob_held = knob_held + get(frame_time)
		end
		handler(phase)
		return 0
	end)
end

local function pressure_knob(direction)
	return function(phase)
		if phase == 0 then
			if knobs_powered() then set(pressure, get(pressure) + direction) end
			set(p_rot, 25 * direction)
		elseif phase == 1 and knob_held > 0.1 then
			local steps
			if knob_held < 3 then
				steps = knob_steps(0.44)
			else
				if get(p_rot) ~= 45 * direction then knob_step_timer = 0 end -- fast turning starts now
				steps = knob_steps(0.04)
				set(p_rot, 45 * direction)
			end
			if knobs_powered() then set(pressure, get(pressure) + steps * direction) end
		elseif phase == 2 then
			set(p_rot, 0)
		end
	end
end

local function level_knob(direction)
	return function(phase)
		local feet = get(vbe_mode) == 1
		if phase == 0 then
			if knobs_powered() then set(vbe_flightlevel, get(vbe_flightlevel) + (feet and 30.48 or 100) * direction) end
			set(h_rot, 25 * direction)
		elseif phase == 1 and knob_held > 0.7 then
			local steps = knob_steps(0.04)
			if knobs_powered() then set(vbe_flightlevel, get(vbe_flightlevel) + (feet and 60.96 or 100) * steps * direction) end
			set(h_rot, 45 * direction)
		elseif phase == 2 then
			set(h_rot, 0)
		end
	end
end

knob_command("p_plus", "P plus", pressure_knob(1))
knob_command("p_minus", "P minus", pressure_knob(-1))
knob_command("h_plus", "H plus", level_knob(1))
knob_command("h_minus", "H minus", level_knob(-1))

local function vbe_knobs()
	-- knobs pushed: flight level 0, pressure 1013
	if knobs_powered() then
		if get(h_push) > 0 then set(vbe_flightlevel, 0) end
		if get(p_push) > 0 then set(pressure, 1013) end
	end

	-- meters / feet changed: round the flight level to hundreds of the new unit
	local mode_now = get(vbe_mode)
	if mode_now ~= knob_mode_last then
		if mode_now == 0 then
			set(vbe_flightlevel, math.floor(get(vbe_flightlevel) / 100 + 0.5) * 100)
		else
			set(vbe_flightlevel, math.floor(get(vbe_flightlevel) * 3.28084 / 100 + 0.5) * 100 / 3.28084)
		end
		knob_mode_last = mode_now
	end

	-- altitude as separate thousands and hundreds
	local altitude, step = get(alt_mtr), 5
	if mode_now ~= 0 then altitude, step = altitude / 0.3048, 10 end
	local round = altitude > 0 and math.floor or math.ceil
	local thousands = round(altitude * 0.001)
	set(alt_thousands, thousands)
	set(alt_hundreds, round((altitude - thousands * 1000) / step) * step)
end

-- 2026-12-28 (user): colour altimeter of the M donor (T154.vbe_cm and its acf pages), only in cockpit v1 while the tablet has
-- Navigation = Kontur + KLN. Same altitude, pressure, selected altitude, M / FT and brightness as the round altimeter.
local cm = {
	chosen = globalPropertyi("tu154m/custom/mfd/kontur"),
	cockpit_v1 = globalPropertyi("tu154b2/custom/b2/kontur_on"),
	on_ground = globalPropertyi("sim/flightmodel/failures/onground_all"),
	blink = globalPropertyf("sim/graphics/animation/ping_pong_2"),
	-- 0 = none, 1 = pressure, 2 = selected altitude, 3 = M / FT, 4 = brightness, 5 = test (on the ground)
	step_out = createGlobalPropertyf("tu154m/custom/gauges/alt/vbe_cm_"..side_letter.."_btn_mode", 0),
	lamp_out = createGlobalPropertyf("tu154m/custom/gauges/alt/vbe_cm_"..side_letter.."_test2", 0), -- lamp on the frame: on from -0.99 to -0.4
	active = false, starting = true, testing = false, test = 0, sweep = -1, step = 0, idle = 0, held = 0, ticks = 0, V = {},
}
local CM_RATE = 0.125 -- of the test screens per second: 0.005 a frame at 25 FPS
local CM_REPEAT = 25  -- steps per second while a button is held

function cm.ready() return cm.active and power and not cm.starting and not cm.testing end
function cm.change(by, ticks, long)
	if cm.step == 1 then set(pressure, get(pressure) + by * ticks)
	elseif cm.step == 2 then
		local feet = get(vbe_mode) == 1
		local size = feet and 152.4 or 100
		if long then size = size + (feet and 457.2 or 300) end
		set(vbe_flightlevel, math.max(0, get(vbe_flightlevel) + by * size * ticks))
	elseif cm.step == 4 then set(brt_knob, math.max(0.1, math.min(1, get(brt_knob) + 0.05 * by * ticks))) end
end
function cm.command(name, description, handler)
	sasl.registerCommandHandler(sasl.createCommand("vbecm_"..side_letter.."/"..name, "VBE-CM "..string.upper(side_letter).." "..description), 0, function(phase)
		if cm.active then handler(phase) end
		return 0
	end)
end
cm.command("vbe_btn1_cmnd", "BTN1", function(phase)
	if phase ~= 0 or not cm.ready() then return end
	cm.idle = 0
	cm.step = cm.step < (get(cm.on_ground) > 0 and 5 or 4) and cm.step + 1 or 0
end)
function cm.plus_minus(by)
	return function(phase)
		if phase == 0 then
			cm.held, cm.ticks = 0, 0
			if cm.ready() then
				cm.idle = 0
				if by < 0 and cm.step == 0 then set(vbe_flightlevel, 0)
				elseif by > 0 and cm.step == 3 then set(vbe_mode, 1 - get(vbe_mode))
				elseif by > 0 and cm.step == 5 then cm.testing, cm.sweep = true, 0
				else cm.change(by, 1) end
			elseif by < 0 and cm.test == 3 then -- ВЫХОД
				cm.test, cm.testing, cm.sweep = 0, false, 0
			end
		elseif phase == 1 and cm.ready() then
			cm.held = cm.held + get(frame_time)
			if cm.held > 0.4 then
				cm.idle = 0
				cm.ticks = cm.ticks + get(frame_time) * CM_REPEAT
				local n = math.floor(cm.ticks)
				cm.ticks = cm.ticks - n
				if n > 0 then cm.change(by, n, cm.held > 2) end
			end
		elseif phase == 2 and get(vbe_mode) == 1 and get(vbe_flightlevel) > 0 then
			set(vbe_flightlevel, cm.level() * 0.3048)
		end
	end
end
cm.command("vbe_btn2_cmnd", "BTN2", cm.plus_minus(-1))
cm.command("vbe_btn3_cmnd", "BTN3", cm.plus_minus(1))
cm.command("vbe_btn23_cmnd", "BTN2 + BTN3", function(phase)
	if phase == 0 and cm.ready() and cm.step == 1 then
		cm.idle = 0
		set(pressure, 1013)
	end
end)
function cm.level() -- as shown: whole 100 m or 500 ft
	local level = get(vbe_flightlevel)
	if get(vbe_mode) == 1 then return math.floor((level * 3.28084 * 0.01 + 0.49) * 0.2) * 500 end
	return math.floor(level * 0.01 + 0.001) * 100
end
function cm.update(passed)
	local before = cm.active
	cm.active = get(cm.chosen) > 0 and get(cm.cockpit_v1) > 0
	if not cm.active then
		if before then cm.step = 0 set(cm.step_out, 0) set(cm.lamp_out, 0) end
		return
	end
	-- the start test: after power on, or when the tablet brings this altimeter
	if not power or not before then cm.starting, cm.testing, cm.test, cm.sweep, cm.step = true, false, 0, -1, 0 end
	if power then
		if cm.starting then
			cm.sweep = cm.sweep + CM_RATE * passed
			if cm.sweep >= 1.5 then
				cm.starting, cm.test, cm.sweep = false, 0, 0
				set(brt_knob, 0.7)
			else cm.test = cm.sweep > 1 and 2 or 1 end
		elseif cm.testing then
			if cm.sweep < 1 then cm.sweep, cm.test = cm.sweep + CM_RATE * passed, 1
			else cm.test, cm.step = 3, 0 end
		end
	end
	cm.idle = cm.step > 0 and cm.idle + passed or 0
	if cm.idle > 13 or (cm.step == 5 and get(cm.on_ground) < 1) then cm.step = 0 end
	set(cm.step_out, cm.step)
	set(cm.lamp_out, power and cm.sweep or 0)

	local V = cm.V
	V.mode, V.test, V.sweep, V.step = get(vbe_mode), cm.test, cm.sweep, cm.step
	V.thousands, V.hundreds, V.level = get(alt_thousands), get(alt_hundreds), cm.level()
	V.needle = V.hundreds * 0.36
	V.pressure = get(pressure)
	V.bright = math.floor(get(brt_knob) * 100 + 0.5)
	cm.light = cm.starting and math.max(0, math.min(0.7, cm.sweep * 2)) or get(brt_knob) ^ 0.8
	local lit = math.abs(get(cm.blink)) <= 0.3
	V.border = 0
	if cm.testing then
		V.thousands, V.hundreds, V.level, V.needle = 12, 100, 0, 36
		if cm.test == 3 and lit then V.border = 1 end
	elseif V.level > 0 and not cm.starting then
		local off = math.abs(V.level - V.thousands * 1000 - V.hundreds)
		if off >= (V.mode == 0 and 150 or 500) then V.border = 2
		elseif off >= (V.mode == 0 and 60 or 200) then V.border = lit and 2 or 0
		else V.border = 1 end
	end
end

-- { conditions: value, 0 "=" / 1 "at most" / 2 "at least", number }, { 1 = picture, x, y, width, height }, { 3 = needle, the same },
-- { 2 = number: digits, value, middle, y, digit width, height, digits, size in the picture }, { 4 = moving picture, ..., from, to, travel }
cm.page = {
	{ { { "mode", 0, 0 } }, { 1, "VBE/bg_M-1", 22, 22, 380, 380 } },
	{ { { "mode", 0, 1 } }, { 1, "VBE/bg_FT-1", 22, 22, 380, 380 } },
	{ { { "test", 0, 3 } }, { 1, "VBE/bg_test-1", 22, 22, 380, 380 } },
	{ { { "needle", 2, 0 } }, { 3, "VBE/needle-1", 203.5, 44.5, 18, 335 } },
	{ {}, { 1, "VBE/black_2-1", 153.125, 258.125, 117.75, 42 } },
	{ {}, { 1, "VBE/black-1", 178.393, 107.5, 72.357, 29 } },
	{ { { "step", 0, 2 } }, { 1, "VBE/sel_2-1", 156, 261, 112, 36 } },
	{ { { "step", 0, 1 } }, { 1, "VBE/sel-1", 178, 109, 72, 26 } },
	{ { { "thousands", 2, 1 } }, { 2, "TYPE/norm-4", "thousands", 166, 180.226, 32.5, 53.69, 2, 30.625, 52.5 } },
	{ {}, { 2, "TYPE/short-4", "hundreds", 245.786, 182.542, 28.223, 39.417, 3, 24.5, 42 } },
	{ {}, { 2, "TYPE/wide-4", "level", 212, 262.78, 21.335, 36.512, 5, 30.625, 52.5 } },
	{ {}, { 2, "TYPE/short2-4", "pressure", 212.107, 109.611, 17.924, 26.778, 4, 24.5, 42 } },
	{ { { "mode", 0, 0 }, { "thousands", 1, 0.9 } }, { 1, "VBE/100-1", 130, 186, 40, 37.667 } },
	{ { { "mode", 0, 1 }, { "thousands", 1, 2.9 } }, { 1, "VBE/100-1", 130, 186, 40, 37.667 } },
	{ { { "step", 0, 1 } }, { 1, "VBE/infop2-1", 358, 66, 36, 48 } },
	{ { { "step", 0, 1 } }, { 1, "VBE/infop1-1", 360, 306, 36, 48 } },
	{ { { "step", 0, 2 } }, { 1, "VBE/infoh2-1", 358, 66, 36, 48 } },
	{ { { "step", 0, 2 } }, { 1, "VBE/infoh1-1", 360, 306, 36, 48 } },
	{ { { "step", 0, 3 } }, { 1, "VBE/infomft_1-1", 343, 349, 55, 18 } },
	{ { { "step", 0, 5 } }, { 1, "VBE/infotest-1", 343, 349, 55, 18 } },
	{ { { "step", 0, 4 } }, { 1, "VBE/infob_bg-1", 39.5, 336.6, 65, 51.8 } },
	{ { { "step", 0, 4 } }, { 2, "TYPE/wide-4", "bright", 54, 364.609, 14.759, 25.806, 3, 30.625, 52.5 } },
	{ { { "step", 0, 4 } }, { 1, "VBE/infob2-1", 358, 77, 36, 36 } },
	{ { { "step", 0, 4 } }, { 1, "VBE/infob1-1", 360, 306, 36, 36 } },
	{ { { "border", 0, 1 } }, { 1, "VBE/border-1", 153, 258, 118, 42 } },
	{ { { "border", 0, 2 } }, { 1, "VBE/border_2-1", 153, 258, 118, 42 } },
	{ {}, { 1, "VBE/border_3-1", 178.25, 108.567, 71.583, 28.95 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 1, "VBE/bg_test_scr-1", 22, 22, 380, 380 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0, 1, 0 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.66, 1, 35 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.66, 1, 52 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.66, 1, 85 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.695, 1, 115 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.605, 1, 150 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.515, 1, 185 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.425, 1, 220 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.335, 1, 255 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.245, 1, 290 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.155, 1, 325 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_bl_line-1", -2, -2, 40, 420, 0.065, 1, 360 } },
	{ { { "test", 2, 1 }, { "test", 0, 1 }, { "sweep", 2, 0 } }, { 4, "VBE/test_wh_line-1", -2, -2, 40, 420, 0, 1, 393 } },
	{ { { "test", 2, 1 }, { "test", 0, 2 } }, { 1, "VBE/bg_test_start-1", 22, 22, 380, 380 } },
}
cm.pictures = {}
function cm.picture(name, x, y, w, h)
	local key = x and name..","..x or name
	local p = cm.pictures[key]
	if p == nil then
		local file = sasl.getAircraftPath().."/cockpit_3d/generic/"..name..".png"
		if x then p = loadImage(file, x, y, w, h) else p = loadImage(file) end
		cm.pictures[key] = p or false
	end
	return p
end
cm.shows = { [0] = function(a, b) return a == b end, [1] = function(a, b) return a <= b end, [2] = function(a, b) return a >= b end }
function cm.number(i, tint)
	local _, sheet, key, middle, y, w, h, digits, cw, ch = unpack(i)
	local value = cm.V[key]
	local s = string.format("%0"..digits.."d", math.floor(math.abs(value) + 0.5))
	local x, started = middle - #s * w / 2, false
	-- the black round the figures is see-through
	sasl.gl.setBlendFunction(BLEND_ONE, BLEND_ONE_MINUS_SOURCE_COLOR)
	local function put(cell, at)
		local from, to, low = math.floor(cell * cw + 0.5), math.floor((cell + 1) * cw + 0.5), math.floor(5 * ch + 0.5)
		local p = cm.picture(sheet, from, low, to - from, math.floor(ch))
		if p then drawTexture(p, at, y, w, h, tint) end
	end
	if value < 0 then put(12, x - w) end
	for n = 1, #s do
		local c = tonumber(s:sub(n, n))
		if c > 0 then started = true end
		put((c == 0 and not started and n < #s) and 14 or c, x) -- 14 = leading zero of this set of figures
		x = x + w
	end
	cm.blending()
end
function cm.blending() -- usual blending, the picture stays solid
	sasl.gl.setBlendFunctionSeparate(BLEND_SOURCE_ALPHA, BLEND_ONE_MINUS_SOURCE_ALPHA, BLEND_ONE, BLEND_ONE_MINUS_SOURCE_ALPHA)
end
function cm.paint()
	drawRectangle(0, 0, size[1], size[2], 0, 0, 0, 1)
	if not power or (cm.starting and cm.sweep < 0) then return end
	local b = cm.light
	local tint = { b, b, b, 1 }
	for _, line in ipairs(cm.page) do
		local show = true
		for _, c in ipairs(line[1]) do
			if not cm.shows[c[2]](cm.V[c[1]] or 0, c[3]) then show = false break end
		end
		if show then
			local i = line[2]
			if i[1] == 2 then cm.number(i, tint)
			else
				local p = cm.picture(i[2])
				if p and i[1] == 3 then drawRotatedTexture(p, cm.V.needle, i[3], i[4], i[5], i[6], tint)
				elseif p then
					local x = i[3]
					if i[1] == 4 then x = x + math.max(0, math.min(1, (cm.V.sweep - i[7]) / (i[8] - i[7]))) * i[9] end
					drawTexture(p, x, i[4], i[5], i[6], tint)
				end
			end
		end
	end
end
-- 2026-12-28 (user), for FPS: painted once into one picture, again only when something shown on it has changed
cm.painted = {}
function cm.draw()
	local on = power and not (cm.starting and cm.sweep < 0)
	local old, V = cm.painted, cm.V
	local new = not cm.screen or old.on ~= on or old.light ~= cm.light
	if on then
		for key, value in pairs(V) do
			if old[key] ~= value then
				if key ~= "sweep" or V.test == 1 then new = true end
				old[key] = value
			end
		end
	end
	if new then
		old.on, old.light = on, cm.light
		if not cm.screen then cm.screen = sasl.gl.createRenderTarget(size[1], size[2]) end
		sasl.gl.setRenderTarget(cm.screen, true)
		cm.blending()
		cm.paint()
		sasl.gl.resetBlending()
		sasl.gl.restoreRenderTarget()
	end
	drawTexture(cm.screen, 0, 0, size[1], size[2], { 1, 1, 1, 1 })
end
function draw()
	if cm.active then cm.draw() else drawAll(components) end
end

function update()
	
	local MASTER = get(ismaster) ~= 1	

	
	local passed = get(frame_time)
	local num = get(gauge_num)
	vbe_knobs()
	-- check switchers and make it sound
	if get(vbe_on) ~= switcher_last then
		
	end
	switcher_last = get(vbe_on)
	
	-- check power
	power = get(bus27_volt) > 13 and get(vbe_on) == 1 and get(fail) < 6
	
	
	-- set brightness
	if not power then 
		brightness = 0
		set(pressure, 1013)
		set(vbe_mode, 0)
		self_test_timer = 0
		flight_level = 0
	else brightness = get(brt_knob) ^ 0.8 end
	
	-- set modes
	local mod_but = get(mode_button)
	mode = get(vbe_mode)
	
if MASTER then 
	
	if mod_but ~= mod_but_last and mod_but == 1 then
		mode = 1 - mode
	end
	mod_but_last = mod_but
	
	set(vbe_mode, mode) 
end
	
	-- check pressure knob rotation
	local press_knob_now = get(press_knob)

	while press_knob_now > 11 do
		press_knob_now = press_knob_now - 10
	end
	while press_knob_now < -1 do
		press_knob_now = press_knob_now + 10
	end
	
	set(press_knob, press_knob_now)
	
	-- set new pressure
	press = get(pressure)
	
if MASTER then 
	
	local press_knob_diff = press_knob_now - press_knob_last
	
	press_knob_last = press_knob_now
	
	if power and math.abs(press_knob_diff) < 5 then
		press = press + press_knob_diff
	end
	-- limit pressure
	if press > 1080 then press = 1080
	elseif press < 700 then press = 700 end
	if get(vbe_std) == 1 then press = 1013 end
	
	set(pressure, press) 

end
	
	
	-- check FL knob rotation
	flight_level = get(vbe_flightlevel)

if MASTER then 	
	local fl_knob_now = get(fl_knob)

	while fl_knob_now > 11 do
		fl_knob_now = fl_knob_now - 10
	end
	while fl_knob_now < -1 do
		fl_knob_now = fl_knob_now + 10
	end
	
	set(fl_knob, fl_knob_now)
	
	local fl_knob_diff = fl_knob_now - fl_knob_last
	
	fl_knob_last = fl_knob_now
	
		
	if power and math.abs(fl_knob_diff) < 5 then
		if mode == 0 then
			flight_level = flight_level + fl_knob_diff * 100
		else
			flight_level = flight_level + fl_knob_diff * 30.4799990246
		end
	end
	
	if flight_level > 13000 then flight_level = 13000
	elseif flight_level < 0 then flight_level = 0 end

	-- set(db1,flight_level)
	set(vbe_flightlevel, flight_level) 
	


	if mode == 0 then
		flight_level_show = flight_level
	else
		flight_level_show = math.floor(flight_level *3.28084/100 + 0.5)*100
	end

	
	-- calculate altitude
	local staticFail = get(static_fail) == 6 or get(sensors_caps) == 1
	--local msl = get(msl_alt) * 3.28083 -- real alt MSL in feet

	-- if not staticFail then
		-- vbe_MSL = msl -- update altitudes for left altimeters
	-- end

	--local press_inHg = press * 0.0295300586467
	
	if power and not staticFail then
		local temperature=get(temp)
		local p_s=get(p_stat)
		if get(real_alt)==0 and get(kontur_90th)~=0 then --use default altimeters if realistic altimeter option is off
			if num==0 then
				set(qnh_set,press*0.02953)
				altitude_mtr=get(sim_alt) * 0.3048			
			else
				set(qnh_set_2,press*0.02953)
				altitude_mtr=get(sim_alt_2)* 0.3048
			end
			altitude_msl=altitude_mtr / 0.3048 - (press*0.02952998 - 29.92) * 1000			
		else	
			local t_avg=(288.15-temperature-273.15)/2*11000/math.max(11000,altitude_mtr)+temperature+273.15
			altitude_mtr=28.96*t_avg*math.log(press*100/p_s)
			altitude_msl=28.96*t_avg*math.log(101325/p_s)*3.28084			
		end
		--altitude_ft =get(msl_alt)  + (press_inHg - 29.92) * 1000  -- calculate barometric altitude in feet
	end
	
	--altitude_mtr = altitude_ft * 0.3048 -- meters
	altitude_ft=altitude_mtr*3.28084
	set(alt_mtr, altitude_mtr)
	if num==get(vbe_side) then
		set(vbe_msl,altitude_msl)
	end
else
	altitude_mtr=get(alt_mtr)
	altitude_ft=altitude_mtr*3.28084
end	

	
	-- show altitude thousands
	if mode == 0 then 
		if altitude_mtr > 0 then altitude_1000 = math.floor((altitude_mtr) * 0.001)
		else altitude_1000 = math.ceil((altitude_mtr) * 0.001) end
	else 
		if altitude_ft > 0 then altitude_1000 = math.floor((altitude_ft) * 0.001)
		else altitude_1000 = math.ceil((altitude_ft) * 0.001) end
	end

	-- show altitude hundreads
	if mode == 0 then 
		if altitude_mtr > 0 then 
			altitude_100 = math.floor((altitude_mtr - altitude_1000 * 1000) * 0.2) * 5
		else
			altitude_100 = math.ceil((altitude_mtr - altitude_1000 * 1000) * 0.2) * 5
		end
	else 
		if altitude_ft > 0 then 
			altitude_100 = math.floor((altitude_ft - altitude_1000 * 1000) / 15) * 15
		else
			altitude_100 = math.ceil((altitude_ft - altitude_1000 * 1000) / 15) * 15
		end
	end

	if altitude_100 <= -100 then 
		altitude_100 = math.abs(altitude_100) 
		negative = true
	else negative = false
	end	
	
--	print(altitude_ft, "  ", altitude_1000, "  ", altitude_100)
	
	
	-- check E flag
	show_E = altitude_1000 < 1 and altitude_1000 > -1
	
	-- check minus flags
	minus_1 = negative and altitude_1000 > -1
	minus_10 = altitude_1000 <= -1
	
	-- set needle angle
	needle_angle = altitude_100 * 360 / 1000 + 90
	
	-- set border indication
	if mode == 0 then
		local FL_diff = math.abs(math.floor(altitude_mtr * 0.2) * 5 - flight_level_show)
		if FL_diff >= 150 and flight_level_show > 0 then border_mode = 2 -- show border
		elseif FL_diff >= 60 and flight_level_show > 0 then border_mode = 1 -- blink border
		else border_mode = 0 -- hide border
		end
	else
		local FL_diff = math.abs(math.floor(altitude_ft / 15) * 15 - flight_level_show)
		if FL_diff >= 500 and flight_level_show > 0 then border_mode = 2 -- show border
		elseif FL_diff >= 200 and flight_level_show > 0 then border_mode = 1 -- blink border
		else border_mode = 0 -- hide border	
		end
	end
	
	if border_mode == 2 then
		show_border = true
	elseif border_mode == 1 then
		border_blink_timer = border_blink_timer + passed
		if border_blink_timer > 0.5 then
			border_blink_timer = 0
			show_border = not show_border
		end
	else
		show_border = false
	end
	
	-- sounds
	local external = get(external_view) == 1
	if ((mode_last ~= border_mode and border_mode == 1) or (mode_last == 0 and border_mode == 2) or (mode_last == 2 and border_mode == 1)) and self_test_timer > 8 and num == 0 and not external and get(kontur_90th) == 1 then
		playSample(vbe_alarm_snd, false)
	end
	mode_last = border_mode
	
	
	setSampleGain(vbe_alarm_snd, 1000 * get(warning_volume_ratio))
	
	-- self test after power ON
	self_test_timer = self_test_timer + passed
	if self_test_timer < 17 then
		if self_test_timer < 6 then
			if not isSamplePlaying(vbe_alarm_snd) and self_test_timer > 2 and self_test_timer < 3.5 and num == 0 and not external and get(kontur_90th) == 1 then
				playSample(vbe_alarm_snd, false) 
			elseif external or self_test_timer >= 3.5 then
				stopSample(vbe_alarm_snd)
			end
			mode = 0
			show_E = false
			minus_1 = false
			minus_10 = false
			show_pr2 = false
			altitude_100 = 888
			altitude_1000 = 88
			flight_level_show = 88800
			show_border = false
			needle_angle = self_test_timer * 30 + 90
			border_mode = 2
		elseif self_test_timer < 12 then
			mode = 1
			show_E = false
			minus_1 = false
			minus_10 = false
			show_pr2 = false
			altitude_100 = 888
			altitude_1000 = 88
			flight_level_show = 88800
			show_border = true
			needle_angle = self_test_timer * 30 + 90	
			border_mode = 2
		elseif self_test_timer < 16 then
			mode = 1
			show_pr2 = true
			show_E = false
			minus_1 = false
			minus_10 = false
			altitude_100 = -1
			altitude_1000 = 0
			flight_level_show = 0
			show_border = false
			border_mode = 2
		else
			show_pr2 = false
			mode = 0
			show_border = false
		end
	end
	
	cm.update(passed)


end



components = {
	
	-- green background
	textureLit {
		position = {0, 0, size[1], size[2]},
		image = get(green_img),
		visible = function()
			return power and mode == 0
		end,
	},

	-- yellow background
	textureLit {
		position = {0, 0, size[1], size[2]},
		image = get(yellow_img),
		visible = function()
			return power and mode == 1
		end,
	},


    -- altitude needle
    needle {
        position = { 47.5, 47, 320, 320 },
        image = get(needle_img),
        angle = function() 
			return needle_angle
        end,
		visible = function()
			return power and not negative and altitude_100 >= 0
		end,
    },


	-- ALT flag
	texture {
		position = {185, 213, 60, 25},
		image = get(ALT_img),
		visible = function()
			return power and mode == 1 and not show_pr2
		end,
	},

	-- FT flag
	texture {
		position = {270, 168, 30, 25},
		image = get(ft_img),
		visible = function()
			return power and mode == 1 and not show_pr2
		end,
	},
	-- M flag
	texture {
		position = {270, 168, 30, 25},
		image = get(mtr_img),
		visible = function()
			return power and mode == 0 and not show_pr2
		end,
	},

	-- E flag
	texture {
		position = {137, 171, 22, 41},
		image = get(E_img),
		visible = function()
			return power and show_E
		end,
	},

	
	
	-- altitude digits 10000
	digitstape {
        position = { 135, 168, 60, 50},
        image = bold_digitsImage,
        digits = 2,
        showLeadingZeros = false,
		allowNonRound = false,
		fractional = 0,
		showSign = false,
        value = function()
           return altitude_1000
        end,
		visible = function()
			return power and (altitude_1000 >= 1 or altitude_1000 <= -1)
		end,		
    };

	-- minus flag
	texture {
		position = {137, 175, 22, 33},
		image = get(minus_img),
		visible = function()
			return power and minus_10
		end,
	},
	-- minus flag
	texture {
		position = {167, 175, 22, 33},
		image = get(minus_img),
		visible = function()
			return power and minus_1
		end,
	},	

	-- altitude digits 100
	digitstape {
        position = { 175, 168, 100, 40},
        image = bold_digitsImage,
        digits = 4,
        showLeadingZeros = function()
			return math.abs(altitude_1000) >=1
		end,
		allowNonRound = false,
		fractional = 0,
		showSign = true,
        value = function()
           return altitude_100
        end,
		visible = function()
			return power and not show_pr2
		end,		
    };	

	-- green border
	textureLit {
		position = {132, 245, 153, 51},
		image = get(green_img),
		visible = function()
			return power and mode == 0
		end,
	},
	-- yellow border
	textureLit {
		position = {132, 245, 153, 51},
		image = get(yellow_img),
		visible = function()
			return power and mode == 1
		end,
	},	
	-- flight level digits
	digitstape {
        position = { 145, 250, 130, 40},
        image = digitsImage,
        digits = 5,
        showLeadingZeros = false,
		allowNonRound = false,
		fractional = 0,
		showSign = false,
        value = function()
           return flight_level_show
        end,
		visible = function()
			return power and (border_mode > 0 or flight_level_show == 0) and not show_pr2
		end,		
    };	
	digitstape {
        position = { 223, 250, 26, 40},
        image = digitsImage,
        digits = 1,
        showLeadingZeros = false,
		allowNonRound = false,
		fractional = 0,
		showSign = false,
        value = 0,
		visible = function()
			return power and flight_level_show == 0 and not show_pr2
		end,		
    };	


	-- border
	texture {
		position = {132, 245, 153, 51},
		image = get(borderg_img),
		visible = function()
			return power and show_border
		end,
	},
	
	-- PR-2
	texture {
		position = {137, 171, 107, 36},
		image = get(PR_img),
		visible = function()
			return power and show_pr2
		end,
	},


	-- green border
	textureLit {
		position = { 164, 92, 96, 48},
		image = get(green_img),
		visible = function()
			return power and mode == 0
		end,
	},
	-- yellow border
	textureLit {
		position = { 164, 92, 96, 48},
		image = get(yellow_img),
		visible = function()
			return power and mode == 1
		end,
	},



	-- pressure digits
	digitstape {
        position = { 160, 100, 90, 35},
        image = digitsImage,
        digits = 4,
        showLeadingZeros = false,
		allowNonRound = false,
		fractional = 0,
		size = 2,
		showSign = false,
        value = function()
           if self_test_timer <=12 then return 1888
		   else return press end
        end,
		visible = function()
			return power and not show_pr2
		end,		
		
    };
	
	-- hPa rus
	texture {
		position = {186, 140, 50, 25},
		image = get(hpa_rus_img),
		visible = function()
			return power and mode == 0
		end,
	},
	-- hPa eng
	texture {
		position = {185, 140, 50, 25},
		image = get(hpa_eng_img),
		visible = function()
			return power and mode == 1 and not show_pr2
		end,
	},
	
	-- brightness controll
	rectangle_ctr {
		R = 0,
		G = 0,
		B = 0,
		A = function()
			return 1 - brightness
		end, -- controll via alpha
		position_x = 0,
		position_y = 0,
		width = size[1],
		height = size[2],
		visible = function()
			return power
		end,
	},	
	
	-- foreground
	texture {
		position = {0, 0, size[1], size[2]},
		image = get(scale_img),
	},
}