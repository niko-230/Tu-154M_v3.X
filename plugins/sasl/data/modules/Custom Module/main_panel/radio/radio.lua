-- thi is radio panel main script. VHF radios, CourseMP and ARK
size = {2048, 2048}

components = {

	vhf {
		position = {13, 658, 420, 93},
	},
	
	vhf {
		position = {13, 556, 420, 93},
		num = 1,
		frequency = globalPropertyf("sim/cockpit2/radios/actuators/com2_frequency_hz_833"),  -- set the frequency (matches vhf.lua's own com1_frequency_hz_833 pattern)

		-- controls
		vhf_left = globalPropertyi("tu154b2/custom/rotary/ovhd/vhf_2_left"),  -- knob
		vhf_right = globalPropertyi("tu154b2/custom/rotary/ovhd/vhf_2_right"),  -- knob
		vhf_on = globalPropertyi("tu154b2/custom/switchers/ovhd/vhf_2_on"),  -- power switch
		
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"), -- power
		com_power = globalPropertyi("sim/cockpit2/radios/actuators/com2_power"), -- sim com power
		vhf_cc = globalPropertyf("tu154b2/custom/radio/vhf2_cc"),
		fast_mode = globalProperty("sim/custom/radios/vhf2_100mode"), -- VHF2 fast tuning
	},
	
	course_mp {
		position = {288, 914, 410, 108},
	
	},
	
	
	
	course_mp {
		position = {288, 797, 410, 108},
		-- sources
		frequency = globalPropertyf("sim/cockpit2/radios/actuators/nav2_frequency_hz"),  -- set the frequency

		v_plank = globalPropertyf("sim/cockpit2/radios/indicators/nav2_hdef_dots_pilot"), -- horizontal deflection on course
		h_plank = globalPropertyf("sim/cockpit2/radios/indicators/nav2_vdef_dots_pilot"), -- vertical deflection on glideslope
		cr_flag = globalPropertyf("sim/cockpit2/radios/indicators/nav2_flag_from_to_pilot"), -- Nav-To-From indication, nav1, pilot, 0 is flag, 1 is to, 2 is from.
		gs_flag = globalPropertyf("sim/cockpit/radios/nav2_CDI"),  -- glideslope flag. 0 - flag is shown
		nav_deg = globalPropertyf("sim/cockpit2/radios/indicators/nav2_relative_bearing_deg"), -- nav1 bearing
		sim_fail = globalPropertyi("sim/operation/failures/rel_nav2"), -- fail
		distance = globalPropertyf("sim/cockpit2/radios/indicators/nav2_dme_distance_nm"),  -- distance in NM
		obs = globalPropertyi("sim/cockpit2/radios/actuators/nav2_obs_deg_mag_pilot"), -- OBS course
		
		nav_fail = globalPropertyi("tu154b2/custom/failures/nav2_fail"), -- fail
		dme_fail = globalPropertyi("tu154b2/custom/failures/dme2_fail"), -- fail
		
		-- controls
		sd75_on = globalPropertyi("tu154b2/custom/switchers/ovhd/sd75_2_on"), -- switch on
		curs_np_on = globalPropertyi("tu154b2/custom/switchers/ovhd/curs_np_on_2"), -- switch on
		
		-- power
		bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_right"),
		bus115_volt = globalPropertyf("tu154b2/custom/elec/bus115_3_volt"),
		
		nav_pow_cc = globalPropertyf("tu154b2/custom/radio/nav2_pow_cc"), -- потребление тока от КурсМП
		kursmp_pow = globalPropertyf("sim/cockpit2/radios/actuators/nav2_power"),
		
		nav_mode = globalPropertyi("tu154b2/custom/switchers/nav_2_mode"), -- режим НАВ1. Захват - VOR-DME
		nav_man_auto = globalPropertyi("tu154b2/custom/switchers/nav_2_man_auto"), -- режим ручной - автомат
		nav_mile_km = globalPropertyi("tu154b2/custom/switchers/nav_2_mile_km"), -- режим мили - км
		nav_left = globalPropertyi("tu154b2/custom/rotary/ovhd/nav_2_left"), -- левая крутилка
		nav_right = globalPropertyi("tu154b2/custom/rotary/ovhd/nav_2_right"), -- правая крутилка
		nav_but_1 = globalPropertyi("tu154b2/custom/buttons/ovhd/nav_2_but_1"), -- кнопка 1
		nav_but_2 = globalPropertyi("tu154b2/custom/buttons/ovhd/nav_2_but_2"), -- кнопка 2
		nav_but_3 = globalPropertyi("tu154b2/custom/buttons/ovhd/nav_2_but_3"), -- кнопка 3
		
		nav_course = globalPropertyi("tu154b2/custom/rotary/console/nav_2_course"), -- ручка установки курса
		
		-- results
		vor_dme = globalPropertyf("tu154b2/custom/radio/vor_dme_2"), -- distance
		vor_bear = globalPropertyf("tu154b2/custom/radio/vor_bear_2"), -- bearing
		
		nav_cs = globalPropertyf("tu154b2/custom/radio/nav2_cs"),
		nav_gs = globalPropertyf("tu154b2/custom/radio/nav2_gs"),

		nav_cs_flag = globalPropertyi("tu154b2/custom/radio/nav2_cs_flag"),
		nav_gs_flag = globalPropertyi("tu154b2/custom/radio/nav2_gs_flag"),
		
		nav_course_1 = globalPropertyf("tu154b2/custom/rotary/console/nav_2_course_1"),
		nav_course_10 = globalPropertyf("tu154b2/custom/rotary/console/nav_2_course_10"),
		nav_course_100 = globalPropertyf("tu154b2/custom/rotary/console/nav_2_course_100"),
		
		nav_to_lit = globalPropertyf("tu154b2/custom/lights/small/nav_2_to"),
		nav_from_lit = globalPropertyf("tu154b2/custom/lights/small/nav_2_from"),
		sta_type = globalPropertyi("tu154b2/custom/radio/ils_right"),
	},
	
	ark15 {},
	
	ark15 {
		-- source
		left_freq = globalPropertyf("sim/cockpit2/radios/actuators/adf2_left_frequency_hz"),  -- left frequency
		right_freq = globalPropertyf("sim/cockpit2/radios/actuators/adf2_right_frequency_hz"),  -- right frequency
		active = globalPropertyf("sim/cockpit2/radios/actuators/adf2_right_is_selected"),  -- selector of active disk. 0 - left, 1 - right 
		fail = globalPropertyf("sim/operation/failures/rel_adf2"),
		adf = globalPropertyf("sim/cockpit2/radios/indicators/adf2_relative_bearing_deg"),
		audio_selection = globalPropertyi("sim/cockpit2/radios/actuators/audio_selection_adf2"),

		-- controls
		ark_mode = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_mode"), -- режим АРК 1 0 - выкл, 1 - комп, 2 - ант, 3 - рам
		ark_channel = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_channel"), -- канал АРК 1
		ark_hundr_left = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_hundr_left"), -- сотни частоты 1 - 17
		ark_tens_left = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_tens_left"), -- десятки частоты 1 - 10 (0)
		ark_ones_left = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_ones_left"), -- единицы частоты 0 - 9
		ark_hundr_right = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_hundr_right"), -- сотни частоты 1 - 17
		ark_tens_right = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_tens_right"), -- десятки частоты 1 - 10 (0)
		ark_ones_right = globalPropertyi("tu154b2/custom/switchers/ovhd/ark_2_ones_right"), -- единицы частоты 0 - 9

		ark_ramka = globalPropertyi("tu154b2/custom/buttons/ovhd/ark_2_ramka"), -- кнопка рамки

		-- light
		ark_left_lit = globalPropertyf("tu154b2/custom/lights/ark2_left_lit"), -- подсветка левой части АРК 1
		ark_right_lit = globalPropertyf("tu154b2/custom/lights/ark2_right_lit"), -- подсветка правой части АРК 1
		ark_all_lit = globalPropertyf("tu154b2/custom/lights/ark2_all_lit"), -- подсветка АРК 1
		
		bus27_volt = globalPropertyf("tu154b2/custom/elec/bus27_volt_right"),
		bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_right"),

		ark15_cc = globalPropertyf("tu154b2/custom/radio/ark15_R_cc"), -- потребление тока АРК
		adf_pow = globalPropertyi("sim/cockpit2/radios/actuators/adf2_power"),
		ark_signal = globalPropertyf("tu154b2/custom/radio/ark15_R_signal"),
		-- results
		adf_bear = globalPropertyf("tu154b2/custom/radio/adf_bear_2"),
		side=2
	
	},
	
	spu {},
	mrp {}, -- marker receiver
	radio_fails {},
	
}

-- Radio knobs, volumes and lamps (moved from xtlua T154.radio, 2026-12-23)
local M = "tu154m/custom/"
local B = "tu154b2/custom/"
local X = "sim/cockpit2/radios/actuators/"

local bus27_left = globalPropertyf(B.."elec/bus27_volt_left")
local bus27_right = globalPropertyf(B.."elec/bus27_volt_right")
local cockpit_v1 = globalPropertyi(B.."b2/kontur_on")
local frame_time = globalPropertyf(B.."time/frame_time")

-- УКВ 1 and УКВ 2
local function vhf_set(num, bus27)
	return {
		num = num,
		bus27 = bus27,
		on = globalPropertyi(B.."switchers/ovhd/vhf_"..num.."_on"),
		left = globalPropertyi(B.."rotary/ovhd/vhf_"..num.."_left"),
		right = globalPropertyi(B.."rotary/ovhd/vhf_"..num.."_right"),
		mhz = globalPropertyi(X.."com"..num.."_frequency_Mhz"),
		khz = globalPropertyi(X.."com"..num.."_frequency_khz"),
		volume = globalPropertyf(X.."audio_volume_com"..num),
		fast_mode = globalPropertyf(M.."radios/vhf"..num.."_100mode"),
		knob_volume = globalPropertyf(M.."radios/vhf"..num.."_vol"),
		lamp = globalPropertyf(M.."radios/vhf"..num.."_ap_lit"),
		fast = 0, -- grows with quick knob clicks, above 1 = fast tuning in steps of 100 kHz
	}
end
local vhf_1 = vhf_set(1, bus27_left)
local vhf_2 = vhf_set(2, bus27_right)

-- УКВ 2 of cockpit v1 (own knobs) and the third VHF
local function own_set(num)
	return {
		mhz = globalPropertyf(M.."radios/vhfnew_"..num.."_mhz"),
		khz = globalPropertyf(M.."radios/vhfnew_"..num.."_khz"),
		left = globalPropertyf(M.."vhf"..num.."_left_rot"),
		right = globalPropertyf(M.."vhf"..num.."_right_rot"),
		knob_volume = globalPropertyf(M.."radios/vhf"..num.."new_vol"),
	}
end
local own_2 = own_set(2)
local own_3 = own_set(3)
local vhf_3_on = globalPropertyf(M.."switchers/ovhd/vhf_3_on")
local vhf_2_3_switch = globalPropertyf(M.."radios/vhf2_3_switch")
local com2_full = globalPropertyi(X.."com2_frequency_hz_833")
local com1_standby_mhz = globalPropertyi(X.."com1_standby_frequency_Mhz")
local com1_standby_khz = globalPropertyi(X.."com1_standby_frequency_khz")

local function vhf_powered(vhf)
	return get(vhf.bus27) > 5 and get(vhf.on) > 0
end

local function turn(knob, direction)
	set(knob, get(knob) + direction)
end

local function fast_click(vhf)
	if vhf.fast < 1 then vhf.fast = vhf.fast + 0.15 end
end

local function knob_command(name, description, action)
	sasl.registerCommandHandler(sasl.createCommand("t154/"..name, "T154 "..description), 0, function(phase)
		if phase == 0 then action() end
		return 0
	end)
end

for _, vhf in ipairs({ vhf_1, vhf_2 }) do
	local com = "com"..vhf.num
	for name, direction in pairs({ up = 1, dn = -1 }) do
		local word = direction > 0 and "up" or "down"
		local fine = sasl.findCommand("sim/radios/actv_"..com.."_fine_"..word.."_833")
		local coarse = sasl.findCommand("sim/radios/actv_"..com.."_coarse_"..word)
		local coarse_v1 = vhf.num == 1 and sasl.findCommand("sim/radios/actv_com1_coarse_"..word.."_833") or coarse

		knob_command("vhf/"..com.."_fine_"..name, "VHF "..com.." fine "..name, function()
			if vhf_powered(vhf) then
				sasl.commandOnce(fine)
				fast_click(vhf)
				if get(vhf.fast_mode) > 0 then
					local khz = get(vhf.khz)
					if direction < 0 then
						set(vhf.khz, math.floor(khz * 0.01) * 100)
					elseif khz < 901 then
						set(vhf.khz, math.ceil(khz * 0.01) * 100)
					else
						set(vhf.khz, 0)
					end
				end
			end
			turn(vhf.right, direction)
		end)

		knob_command("vhf/"..com.."_coarse_"..name, "VHF "..com.." coarse "..name, function()
			if get(cockpit_v1) == 0 then
				sasl.commandOnce(coarse)
			elseif vhf_powered(vhf) then
				sasl.commandOnce(coarse_v1)
			end
			turn(vhf.left, direction)
		end)
	end
end

local function own_mhz_command(num, own, name, direction)
	knob_command("vhf/vhf"..num.."_mhz_"..name, "VHF"..num.." mhz "..name, function()
		local mhz = get(own.mhz) + direction
		if mhz > 136 then mhz = 118 elseif mhz < 118 then mhz = 136 end
		set(own.mhz, mhz)
		turn(own.left, direction)
	end)
end
own_mhz_command(2, own_2, "up", 1)
own_mhz_command(2, own_2, "dn", -1)
own_mhz_command(3, own_3, "up", 1)
own_mhz_command(3, own_3, "dn", -1)

-- 8.33 kHz channels: steps of 5, the names ending with 20, 45, 70, 95 do not exist
local function next_channel(khz, step)
	khz = math.floor(khz / 5 + 0.5) * 5 + step
	if khz % 25 == 20 then khz = khz + step end
	return khz % 1000
end

local function own_2_khz(direction)
	return function()
		local khz = next_channel(get(own_2.khz), 5 * direction)
		fast_click(vhf_2)
		if get(vhf_2.fast_mode) > 0 then
			khz = (direction > 0 and math.ceil(khz * 0.01) or math.floor(khz * 0.01)) * 100
			if khz >= 1000 then khz = 0 end
		end
		set(own_2.khz, khz)
		turn(own_2.right, direction)
	end
end
knob_command("vhf/vhf2_khz_up", "VHF2 khz up", own_2_khz(1))
knob_command("vhf/vhf2_khz_dn", "VHF2 khz dn", own_2_khz(-1))

knob_command("vhf/vhf3_khz_up", "VHF3 khz up", function()
	if get(own_3.khz) < 975 then set(own_3.khz, get(own_3.khz) + 25) else set(own_3.khz, 0) end
	turn(own_3.right, 1)
end)
knob_command("vhf/vhf3_khz_dn", "VHF3 khz dn", function()
	if get(own_3.khz) > 0 then set(own_3.khz, get(own_3.khz) - 25) else set(own_3.khz, 975) end
	turn(own_3.right, -1)
end)

-- КУРС-МП fine knobs
for num = 1, 2 do
	for name, word in pairs({ up = "up", dn = "down" }) do
		local fine = sasl.findCommand("sim/radios/actv_nav"..num.."_fine_"..word)
		knob_command("nav/nav"..num.."_fine_"..name, "KURS-MP nav"..num.." fine "..name, function() sasl.commandOnce(fine) end)
	end
end

-- СПУ: the lower of its two volume knobs limits all radios
local spu_volume_1 = globalPropertyf(M.."radio/spu_volume1_n")
local spu_volume_2 = globalPropertyf(M.."radio/spu_volume2_n")
local spu_source = globalPropertyf(M.."radio/spu_source_n")
local ark_signal_1 = globalPropertyf(B.."radio/ark15_L_signal")
local ark_signal_2 = globalPropertyf(B.."radio/ark15_R_signal")
local volume_adf_1 = globalPropertyf(X.."audio_volume_adf1")
local volume_adf_2 = globalPropertyf(X.."audio_volume_adf2")
local volumes = {}
for i, name in ipairs({ "dme", "dme1", "dme2", "mark", "nav1", "nav2" }) do volumes[i] = globalPropertyf(X.."audio_volume_"..name) end

local function radio_volumes()
	local spu = 0
	if get(spu_source) < 1 then spu = math.min(get(spu_volume_1), get(spu_volume_2)) end
	set(volume_adf_1, spu * get(ark_signal_1))
	set(volume_adf_2, spu * get(ark_signal_2))
	for _, volume in ipairs(volumes) do set(volume, spu) end
	set(vhf_1.volume, math.min(get(vhf_1.knob_volume), spu))

	local com2_knob = vhf_2.knob_volume
	if get(cockpit_v1) == 1 then
		if get(vhf_2_3_switch) == 0 then
			com2_knob = own_2.knob_volume
		elseif get(vhf_3_on) > 0 then
			com2_knob = own_3.knob_volume
		else
			set(vhf_2.volume, 0)
			return
		end
	end
	set(vhf_2.volume, math.min(get(com2_knob), spu))
end

local first_frame = true

local function radio_frequencies()
	if first_frame then -- УКВ 2 of cockpit v1 starts on the standby frequency of radio 1
		first_frame = false
		if get(own_2.mhz) == 0 then
			set(own_2.mhz, get(com1_standby_mhz))
			set(own_2.khz, get(com1_standby_khz))
		end
	end
	for _, own in ipairs({ own_2, own_3 }) do
		if get(own.mhz) < 118 then set(own.mhz, 118) end
		if get(own.khz) > 999 then set(own.khz, 0) end
	end
	if get(cockpit_v1) == 1 then
		if get(vhf_2_3_switch) == 0 then
			set(com2_full, get(own_2.mhz) * 1000 + get(own_2.khz))
		elseif get(vhf_3_on) > 0 then
			set(vhf_2.mhz, get(own_3.mhz))
			set(vhf_2.khz, get(own_3.khz))
		else
			set(vhf_2.mhz, 0)
			set(vhf_2.khz, 0)
		end
	end
end

function update()
	local passed = get(frame_time)
	radio_frequencies()
	radio_volumes()
	for _, vhf in ipairs({ vhf_1, vhf_2 }) do
		if vhf.fast > 0 then vhf.fast = vhf.fast - passed else set(vhf.fast_mode, 0) end
		if vhf.fast > 1 then set(vhf.fast_mode, 1) end
		-- 121.500 lamp
		set(vhf.lamp, (vhf_powered(vhf) and get(vhf.mhz) == 121 and get(vhf.khz) == 500) and 1 or 0)
	end
	updateAll(components)
end
