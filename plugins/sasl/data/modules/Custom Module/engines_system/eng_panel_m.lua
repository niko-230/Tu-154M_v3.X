-- eng_panel_m.lua
-- Glue logic for the engineer panel imported from the M donor (B -> M transplant).
--
-- 1. "Контроль УТ" (EGT test): the M panel has ONE test button
--    (tu154b2/custom/buttons/eng/control_ut). This project's engine gauge logic
--    (engine_gauges.lua / engines_panel.lua) reads three per-engine test datarefs
--    (sim/custom/gauges/eng/egt_1..3_test), which used to be pushed by the old B buttons.
--    The M button now drives all three.
--
-- 2. Caps of the "ground conditioning" and "SKV faster work" switches.
--    In this project the original cap datarefs
--    (tu154b2/custom/switchers/airbleed/ground_cond_on_cap / skv_faster_work_cap)
--    are used by the captain / F-O PKP lighting knobs, so the M panel caps get
--    their own datarefs instead (pure visual caps, as in the M donor).
--
-- 3. Power switches of the EGT gauges (ТВГ, eng1..3_temp_ctrl) and of the vibration
--    gauges (vibro_pwr1..3). They were switches on the old B panel; the M panel has none,
--    so after a cold & dark start they stayed OFF for good (only the "engines running"
--    start set them to 1) and the EGT / vibration gauges and the УТ test never worked.
--    With no switch to operate, they are held ON; the gauges still need 27 V and 115 V.
--
-- 4. (2026-12-23) Moved here from xtlua (T154.btwo), same behaviour: switches that fall back when their
--    cap is closed, the vibration bearing selector and the APU / РАП selector, the APU fire valve,
--    the АРД panel light, and АРТ / ВВР switched on when loaded with engines running.

createGlobalPropertyi("tu154b2/custom/switchers/airbleed/ground_cond_on_cap_eng", 0)   -- крышка наземного кондиционирования (панель БИ)
createGlobalPropertyi("tu154b2/custom/switchers/airbleed/skv_faster_work_cap_eng", 0)  -- крышка охлаждения ГК (панель БИ)

defineProperty("control_ut", globalPropertyi("tu154b2/custom/buttons/eng/control_ut")) -- кнопка контроль УТ (панель БИ, M)
defineProperty("egt_1_test", globalPropertyi("sim/custom/gauges/eng/egt_1_test"))
defineProperty("egt_2_test", globalPropertyi("sim/custom/gauges/eng/egt_2_test"))
defineProperty("egt_3_test", globalPropertyi("sim/custom/gauges/eng/egt_3_test"))

defineProperty("tvg1", globalPropertyi("sim/custom/gauges/eng/eng1_temp_ctrl"))
defineProperty("tvg2", globalPropertyi("sim/custom/gauges/eng/eng2_temp_ctrl"))
defineProperty("tvg3", globalPropertyi("sim/custom/gauges/eng/eng3_temp_ctrl"))
defineProperty("vibro_pwr1", globalPropertyi("sim/custom/gauges/eng/vibro_pwr1"))
defineProperty("vibro_pwr2", globalPropertyi("sim/custom/gauges/eng/vibro_pwr2"))
defineProperty("vibro_pwr3", globalPropertyi("sim/custom/gauges/eng/vibro_pwr3"))
local always_on = {tvg1, tvg2, tvg3, vibro_pwr1, vibro_pwr2, vibro_pwr3}

local control_ut_last = -1

local M = "tu154m/custom/"
local B = "tu154b2/custom/"

local function lookup(name) -- the tu154b2 switches are whole numbers
	return name:sub(1, #B) == B and globalPropertyi(name) or globalPropertyf(name)
end

-- cap closed: the switch under it goes to its rest position { cap, switch, rest position, button }
-- a button (НГ) goes back one frame later, so that the fire system (it runs after this file) sees the press
local caps = {}
for _, c in ipairs({
	{ M .. "b2/elev_trimm_1_pk_cap", M .. "b2/elev_trimm_1_pk", 0 },
	{ M .. "b2/elev_trimm_2_pk_cap", M .. "b2/elev_trimm_2_pk", 0 },
	{ M .. "elec/gen_1_bus_auto_cap", M .. "elec/gen_1_bus_auto", 0 },
	{ M .. "elec/gen_2_bus_auto_cap", M .. "elec/gen_2_bus_auto", 0 },
	{ M .. "elec/gen_3_bus_auto_cap", M .. "elec/gen_3_bus_auto", 0 },
	{ M .. "b2/rt12_1_dis_cap", M .. "b2/rt12_1_dis", 0 },
	{ M .. "b2/rt12_2_dis_cap", M .. "b2/rt12_2_dis", 0 },
	{ M .. "b2/rt12_3_dis_cap", M .. "b2/rt12_3_dis", 0 },
	{ M .. "b2/airflow_eject_cap", M .. "b2/airflow_eject", 0 },
	{ B .. "switchers/airbleed/heat_close_cap", B .. "buttons/eng/neutral_gas", 0, true },
	{ B .. "switchers/eng/srd_buzzer_cap", B .. "switchers/eng/srd_buzzer", 1 },
	{ B .. "switchers/eng/fuel_buzzer_cap", B .. "switchers/eng/fuel_buzzer", 1 },
}) do
	caps[#caps + 1] = { cap = lookup(c[1]), switch = lookup(c[2]), rest = c[3], button = c[4] }
end

local gear_fan = globalPropertyi(B .. "switchers/eng/gear_fan")
local rt12_2_cap = globalPropertyf(M .. "b2/rt12_2_dis_cap")

local vr_on = globalPropertyi("sim/graphics/VR/enabled")
local bearing_sel = globalPropertyf(M .. "gauges/eng/opora_sel_vibro") -- 1 = front, -1 = back, 0 = released
local bearing_front = globalPropertyf(M .. "gauges/eng/front_opora_push_vibro")
local bearing_back = globalPropertyf(M .. "gauges/eng/back_opora_push_vibro")
local bearing_held = false

local apu_valve = globalPropertyf(M .. "b2/apu_fire_crane")
local apu_valve_cap = globalPropertyf(M .. "b2/apu_fire_crane_cap")
local apu_rap_sel = globalPropertyf(M .. "gauges/elec/apu_rap_sel") -- -1, 0, 1
local apu_rap_move = globalPropertyf(M .. "gauges/elec/apu_rap_sel_move") -- click: 1 = up, -1 = down
local apu_rap_done = false

local ard_light_knob = globalPropertyf(M .. "lights/ard_panel_flood_set")
local ard_light = globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[30]")
local bus27_right = globalPropertyf(B .. "elec/bus27_volt_right")

if get(globalPropertyi("sim/operation/prefs/startup_running")) > 0 then -- loaded with engines running
	set(globalPropertyf(M .. "b2/art"), 1)
	set(globalPropertyf(M .. "b2/vvr_1"), 1)
	set(globalPropertyf(M .. "b2/vvr_2"), 1)
end

-- generator and APU gauges and lamps, МСРП clock. 2026-12-23: moved here from xtlua (T154.zmisc), same behaviour
local frame_time = globalPropertyf(B .. "time/frame_time")
local bus27_left = globalPropertyf(B .. "elec/bus27_volt_left")
local gen_volt = globalPropertyf(B .. "gauges/eng/bus115_volt")
local gen_volt_shown = globalPropertyf(M .. "gauges/eng/bus115_volt_new")
local gen_amp = globalPropertyf(B .. "gauges/eng/bus115_amp")
local gen_amp_shown = globalPropertyf(M .. "gauges/eng/bus115_amp_new")
local gen_amp_sel = globalPropertyi(B .. "switchers/eng/bus115_amp_sel")
local gen_amp_last = 0
local gen_lamps = {}
for i = 1, 3 do
	gen_lamps[i] = { from = globalPropertyf(B .. "lights/small/gen_fail_" .. i), lamp = globalPropertyf(M .. "lights/small/gen_fail_" .. i .. "_new") }
end
local apu_rpm = globalPropertyf(B .. "gauges/eng/apu_rpm")
local apu_rpm_shown = globalPropertyf(M .. "gauges/eng/apu_rpm_new")
local apu_gen_work = globalPropertyf(B .. "elec/gen4_work")
local apu_gen_lamp = globalPropertyf(M .. "lights/small/apu_gen_on_new")
local apu_lamp_test = globalPropertyi(B .. "buttons/lamp_test_apu")

local function lamp_step(from, lamp, passed) -- a lamp lights up and goes out in steps
	local now = get(lamp)
	if from < 0.08 and now < 0.08 then return 0 end
	local new, target = now * 10, math.floor(from * 10)
	if target > new and new < 10 then
		new = math.floor(new + 120 * passed)
	elseif target < 0.08 and new > 0 then
		new = math.floor(new - 120 * passed)
	elseif target < 9 and target > 6 then
		new = target
	end
	return new * 0.1
end

local function generator_and_apu(passed)
	set(gen_volt_shown, math.max(get(gen_volt), -120))
	local amp = get(gen_amp_shown)
	local delta = amp - gen_amp_last
	if delta > 0.5 then amp = amp - delta * 7 * passed
	elseif delta < 0 then amp = amp - delta * 8 * passed end
	set(gen_amp_shown, amp)
	local sel = get(gen_amp_sel)
	if sel >= 0 and sel <= 4 then gen_amp_last = get(gen_amp) end
	for _, g in ipairs(gen_lamps) do set(g.lamp, lamp_step(get(g.from), g.lamp, passed)) end

	set(apu_rpm_shown, get(apu_rpm))
	local work, test = get(apu_gen_work), get(apu_lamp_test)
	if work > 0 or test > 0 then
		if get(bus27_left) > 5 or get(bus27_right) > 5 then
			set(apu_gen_lamp, lamp_step(work > 0 and work or test, apu_gen_lamp, passed))
		end
	else
		set(apu_gen_lamp, lamp_step(0, apu_gen_lamp, passed))
	end
end

-- МСРП clock: runs while the МСРП has power; hours and minutes are set with the four commands
local msrp_power = globalPropertyf(B .. "msrp/msrp_power")
local sim_time = globalPropertyf("sim/time/total_running_time_sec")
local clock_hour = globalPropertyf(M .. "misc/itv_hour")
local clock_min = globalPropertyf(M .. "misc/itv_min")
local clock_start, clock_corr, clock_setting = 0, 0, false

local function clock_command(name, description, correction, hours)
	sasl.registerCommandHandler(sasl.createCommand(name, description), 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then
			local value = get(hours and clock_hour or clock_min)
			local tens = math.floor(value / 10)
			clock_corr = clock_corr + correction(tens, value - tens * 10)
			if hours then clock_setting = true end
		elseif phase == SASL_COMMAND_END and hours then
			clock_setting = false
		end
		return 1 -- FE_top_sounds.lua plays the click on the same command
	end)
end
clock_command("t154/itv_h_m", "T154 ITV H minus", function(tens, ones)
	if tens == 1 and ones > 3 then return -36000 elseif tens < 2 then return 36000 end
	return -72000
end, true)
clock_command("t154/itv_h_p", "T154 ITV H plus", function(tens, ones)
	if tens == 2 and ones == 3 then return -10800 elseif ones < 9 then return 3600 end
	return -32400
end, true)
clock_command("t154/itv_m_m", "T154 ITV M minus", function(tens) return tens < 5 and 600 or -3000 end)
clock_command("t154/itv_m_p", "T154 ITV M plus", function(_, ones) return ones < 9 and 60 or -540 end)

local function msrp_clock_run()
	if get(msrp_power) > 0 then
		if clock_start == 0 then
			clock_start = get(sim_time)
			clock_corr = 0
		end
		local seconds = get(sim_time) - clock_start + clock_corr
		if not clock_setting then set(clock_min, math.floor(seconds / 60) - get(clock_hour) * 60) end
		set(clock_hour, math.floor(seconds / 3600))
		if seconds > 86399.999 then
			clock_start = 0
			set(clock_min, 0)
			set(clock_hour, 0)
		end
	else
		clock_start, clock_corr = 0, 0
		set(clock_min, 0)
		set(clock_hour, 0)
	end
end

-- 2026-12-24: moved here from xtlua (T154.zmisc3): gauge selector commands, the engineer's lamp, oil cap and APU oil lamp
local function selector(name, switch, maximum)
	local property = globalProperty(switch)
	local function command(suffix, step)
		sasl.registerCommandHandler(sasl.createCommand("t154/" .. name .. "_" .. suffix, "T154 ELEC " .. name:gsub("_", " ") .. " " .. suffix), 0, function(phase)
			if phase == SASL_COMMAND_BEGIN then
				local new = get(property) + step
				if new >= 0 and new <= maximum then set(property, new) end
			end
			return 0
		end)
	end
	command("up", 1)
	command("dn", -1)
end
selector("bus115_sel1", B .. "switchers/eng/bus115_volt_sel", 9)
selector("bus115_sel2", B .. "switchers/eng/bus115_volt_phase_sel", 2)
selector("bus115_sel3", B .. "switchers/eng/bus115_amp_sel", 4)
selector("bus115_sel4", B .. "switchers/eng/bus115_amp_phase_sel", 2)
selector("bus36_sel", B .. "switchers/eng/bus36_volt_sel", 8)
selector("bus27_sel1", M .. "switchers/eng/bus27_volt_sel_new", 4)
selector("bus27_sel2", B .. "switchers/eng/bus27_amp2_sel", 3)

local lamp_angle = globalPropertyf(M .. "eng_light_angle")
local lamp_angle_now = globalPropertyf(M .. "eng_light_angle_result")
local lamp_button = globalPropertyf(M .. "eng_light_angle_btn")
local lamp_turning = 0

local function engineer_lamp(passed) -- first the button goes in, then the lamp turns
	if get(lamp_angle) ~= get(lamp_angle_now) and lamp_turning == 0 then lamp_turning = 1 end
	if lamp_turning > 0 then
		set(lamp_button, 1)
		lamp_turning = lamp_turning - 1.7 * passed
	elseif get(lamp_button) == 1 then
		set(lamp_angle_now, get(lamp_angle))
		set(lamp_button, 0)
		lamp_turning = 0
	end
end

local ground_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
local oil_cap = globalPropertyf(M .. "gauges/eng/oil_qty_cap")
local apu_oil = globalPropertyf(B .. "eng/apu_oil_q")
local apu_oil_test = globalPropertyf(M .. "gauges/eng/apu_oil_test")
local apu_oil_lamp = globalPropertyf(M .. "gauges/eng/apu_oil_test_lamp")

local function oil_check(passed)
	if get(ground_speed) > 0.5 then set(oil_cap, 0) end
	local now = get(apu_oil_lamp)
	if get(bus27_left) + get(bus27_right) > 5 and (get(apu_oil_test) > 0 or get(apu_oil) < 0.8) then
		if now < 1 then set(apu_oil_lamp, now + 6 * passed) end
	elseif now > 0 then
		set(apu_oil_lamp, now - 6 * passed)
	end
end

local function switches_under_caps()
	for _, c in ipairs(caps) do
		if get(c.cap) < 1 and (not c.button or c.seen) then
			set(c.switch, c.rest)
		end
		if c.button then c.seen = get(c.switch) ~= c.rest end
	end
	-- the РТ-12 cap of engine 2 can not open fully while the gear fan switch is on
	if get(gear_fan) > 0 and get(rt12_2_cap) > 0.6 then set(rt12_2_cap, 0.6) end
end

local function bearing_selector() -- springs back when released
	if get(vr_on) ~= 0 then return end
	if get(bearing_front) > 0 then
		set(bearing_sel, 1)
		bearing_held = true
	elseif get(bearing_back) > 0 then
		set(bearing_sel, -1)
		bearing_held = true
	elseif bearing_held then
		set(bearing_sel, 0)
		bearing_held = false
	end
end

local function apu_rap_selector() -- one step for one click
	local move = get(apu_rap_move)
	if move == 0 then
		apu_rap_done = false
	elseif not apu_rap_done then
		local position = get(apu_rap_sel)
		if move > 0 and position < 1 then
			set(apu_rap_sel, 1)
			apu_rap_done = true
		elseif move < 0 then
			set(apu_rap_sel, position > -1 and position - 1 or 0)
			apu_rap_done = true
		end
	end
end

function update()
	generator_and_apu(get(frame_time))
	msrp_clock_run()
	engineer_lamp(get(frame_time))
	oil_check(get(frame_time))
	switches_under_caps()
	bearing_selector()
	apu_rap_selector()
	set(apu_valve, 1)
	set(apu_valve_cap, 0)
	set(ard_light, get(bus27_right) > 5 and get(ard_light_knob) or 0)
	for _, p in ipairs(always_on) do
		if get(p) ~= 1 then set(p, 1) end
	end
	local ut = get(control_ut)
	if ut ~= control_ut_last then
		set(egt_1_test, ut)
		set(egt_2_test, ut)
		set(egt_3_test, ut)
		control_ut_last = ut
	end
end
