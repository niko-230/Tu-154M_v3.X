-- this is light controls

-- electric system
defineProperty("bus27_volt_left", globalPropertyf("tu154b2/custom/elec/bus27_volt_left"))
defineProperty("bus27_volt_right", globalPropertyf("tu154b2/custom/elec/bus27_volt_right"))

defineProperty("bus115_1_volt", globalPropertyf("tu154b2/custom/elec/bus115_1_volt"))
defineProperty("bus115_3_volt", globalPropertyf("tu154b2/custom/elec/bus115_3_volt"))


defineProperty("cockpit_light_cc_left", globalPropertyf("tu154b2/custom/elec/cockpit_light_cc_left"))-- нагрузка на левую сеть от освещения в кабине
defineProperty("cockpit_light_cc_right", globalPropertyf("tu154b2/custom/elec/cockpit_light_cc_right"))-- нагрузка на правую сеть от освещения в кабине
defineProperty("cockpit_light_cc_115", globalPropertyf("tu154b2/custom/elec/cockpit_light_cc_115"))-- нагрузка на сеть 115 от освещения в кабине


-- generators
defineProperty("gen1_work_bus", globalPropertyi("tu154b2/custom/elec/gen1_work"))  -- generators connected to the busses and working
defineProperty("gen2_work_bus", globalPropertyi("tu154b2/custom/elec/gen2_work"))
defineProperty("gen3_work_bus", globalPropertyi("tu154b2/custom/elec/gen3_work"))
defineProperty("gen4_work_bus", globalPropertyi("tu154b2/custom/elec/gen4_work"))
defineProperty("gpu_work_bus", globalPropertyi("tu154b2/custom/elec/gpu_work"))

-- light outside
--defineProperty("percent_lights_on", globalPropertyf("sim/graphics/scenery/percent_lights_on")) -- процент света в городах рядом

-- nonHDR lights
defineProperty("default_cockpit_flood", globalProperty("sim/cockpit2/switches/panel_brightness_ratio[0]")) -- main cockpit flood
defineProperty("default_eng_panel_flood", globalProperty("sim/cockpit2/switches/panel_brightness_ratio[1]")) -- eng panel flood
defineProperty("default_pedestal_flood", globalProperty("sim/cockpit2/switches/panel_brightness_ratio[2]")) -- center panel flood

defineProperty("cabin_2d_light", globalPropertyf("tu154b2/custom/lights/cabin_2d_light")) -- 

defineProperty("exit_lamp", globalPropertyf("tu154b2/custom/lights/exit_lamp")) -- 
defineProperty("fasten_seatbelts_lamp", globalPropertyf("tu154b2/custom/lights/fasten_seatbelts_lamp")) -- 
defineProperty("nosmoking_lamp", globalPropertyf("tu154b2/custom/lights/nosmoking_lamp")) -- 
defineProperty("toilet_busy_lamp", globalPropertyf("tu154b2/custom/lights/toilet_busy_lamp")) -- 
defineProperty("seats_leters_lamp", globalPropertyf("tu154b2/custom/lights/seats_leters_lamp")) -- 

defineProperty("nvu_lit", globalPropertyf("tu154b2/custom/lights/nvu_panel_int")) -- 

defineProperty("HDR_on", globalPropertyf("sim/graphics/settings/HDR_on")) -- settings for HDR
-- 1 заливающее освещение левой боковой панели
-- 2 заливающее освещение правой боковой панели
-- 3 заливающее освещение передней панели
-- 4 заливающее освещение средний пульт
-- 5 заливающее освещение верхней панели передн
-- 6 заливающее освещение верхней панели задн
-- 7 заливающее освещение панели БИ
-- 8 левый фонарик
-- 9 освещение салона


-- свет для левой боковой панели
defineProperty("l1_0", globalProperty("sim/weapons/vx[0]")) set(l1_0, 1)  --r
defineProperty("l1_1", globalProperty("sim/weapons/vx[1]")) set(l1_1, 0.7)  --g
defineProperty("l1_2", globalProperty("sim/weapons/vx[2]")) set(l1_2, 0.2)  --b
defineProperty("l1_3", globalProperty("sim/weapons/vx[3]")) set(l1_3, 0)  --alfa
defineProperty("l1_4", globalProperty("sim/weapons/vx[4]")) set(l1_4, 0.6) --size
defineProperty("l1_5", globalProperty("sim/weapons/vx[5]")) set(l1_5, 0)  --dx
defineProperty("l1_6", globalProperty("sim/weapons/vx[6]")) set(l1_6, 0)  --dy
defineProperty("l1_7", globalProperty("sim/weapons/vx[7]")) set(l1_7, -90)  --dz
defineProperty("l1_8", globalProperty("sim/weapons/vx[8]")) set(l1_8, 20)  --width


-- свет для правой боковой панели
defineProperty("l2_0", globalProperty("sim/weapons/vy[0]")) set(l2_0, 1)  --r
defineProperty("l2_1", globalProperty("sim/weapons/vy[1]")) set(l2_1, 0.7)  --g
defineProperty("l2_2", globalProperty("sim/weapons/vy[2]")) set(l2_2, 0.2)  --b
defineProperty("l2_3", globalProperty("sim/weapons/vy[3]")) set(l2_3, 0)  --alfa
defineProperty("l2_4", globalProperty("sim/weapons/vy[4]")) set(l2_4, 0.6) --size
defineProperty("l2_5", globalProperty("sim/weapons/vy[5]")) set(l2_5, 0)  --dx
defineProperty("l2_6", globalProperty("sim/weapons/vy[6]")) set(l2_6, 0)  --dy
defineProperty("l2_7", globalProperty("sim/weapons/vy[7]")) set(l2_7, -90)  --dz
defineProperty("l2_8", globalProperty("sim/weapons/vy[8]")) set(l2_8, 20)  --width

-- свет для передней панели
defineProperty("l3_0", globalProperty("sim/weapons/vz[0]")) set(l3_0, 1)  --r
defineProperty("l3_1", globalProperty("sim/weapons/vz[1]")) set(l3_1, 0.7)  --g
defineProperty("l3_2", globalProperty("sim/weapons/vz[2]")) set(l3_2, 0.2)  --b
defineProperty("l3_3", globalProperty("sim/weapons/vz[3]")) set(l3_3, 0)  --alfa
defineProperty("l3_4", globalProperty("sim/weapons/vz[4]")) set(l3_4, 0.6) --size
defineProperty("l3_5", globalProperty("sim/weapons/vz[5]")) set(l3_5, 0)  --dx
defineProperty("l3_6", globalProperty("sim/weapons/vz[6]")) set(l3_6, 0)  --dy
defineProperty("l3_7", globalProperty("sim/weapons/vz[7]")) set(l3_7, -50)  --dz
defineProperty("l3_8", globalProperty("sim/weapons/vz[8]")) set(l3_8, 0.5)  --width

-- свет для среднего пульта
defineProperty("l4_0", globalProperty("sim/weapons/x[0]")) set(l4_0, 1)  --r
defineProperty("l4_1", globalProperty("sim/weapons/x[1]")) set(l4_1, 0.7)  --g
defineProperty("l4_2", globalProperty("sim/weapons/x[2]")) set(l4_2, 0.2)  --b
defineProperty("l4_3", globalProperty("sim/weapons/x[3]")) set(l4_3, 1)  --alfa
defineProperty("l4_4", globalProperty("sim/weapons/x[4]")) set(l4_4, 0.9) --size
defineProperty("l4_5", globalProperty("sim/weapons/x[5]")) set(l4_5, 0)  --dx
defineProperty("l4_6", globalProperty("sim/weapons/x[6]")) set(l4_6, 0)  --dy
defineProperty("l4_7", globalProperty("sim/weapons/x[7]")) set(l4_7, -50)  --dz
defineProperty("l4_8", globalProperty("sim/weapons/x[8]")) set(l4_8, 1)  --width

-- свет для передней части верхнего щитка
defineProperty("l5_0", globalProperty("sim/weapons/y[0]")) set(l5_0, 1)  --r
defineProperty("l5_1", globalProperty("sim/weapons/y[1]")) set(l5_1, 0.7)  --g
defineProperty("l5_2", globalProperty("sim/weapons/y[2]")) set(l5_2, 0.2)  --b
defineProperty("l5_3", globalProperty("sim/weapons/y[3]")) set(l5_3, 0)  --alfa
defineProperty("l5_4", globalProperty("sim/weapons/y[4]")) set(l5_4, 0.5) --size
defineProperty("l5_5", globalProperty("sim/weapons/y[5]")) set(l5_5, 0)  --dx
defineProperty("l5_6", globalProperty("sim/weapons/y[6]")) set(l5_6, 0)  --dy
defineProperty("l5_7", globalProperty("sim/weapons/y[7]")) set(l5_7, -160)  --dz
defineProperty("l5_8", globalProperty("sim/weapons/y[8]")) set(l5_8, 20)  --width

-- свет для задней части верхнего щитка
defineProperty("l6_0", globalProperty("sim/weapons/z[0]")) set(l6_0, 1)  --r
defineProperty("l6_1", globalProperty("sim/weapons/z[1]")) set(l6_1, 0.7)  --g
defineProperty("l6_2", globalProperty("sim/weapons/z[2]")) set(l6_2, 0.2)  --b
defineProperty("l6_3", globalProperty("sim/weapons/z[3]")) set(l6_3, 0)  --alfa
defineProperty("l6_4", globalProperty("sim/weapons/z[4]")) set(l6_4, 0.4) --size
defineProperty("l6_5", globalProperty("sim/weapons/z[5]")) set(l6_5, 0)  --dx
defineProperty("l6_6", globalProperty("sim/weapons/z[6]")) set(l6_6, 0)  --dy
defineProperty("l6_7", globalProperty("sim/weapons/z[7]")) set(l6_7, 0)  --dz
defineProperty("l6_8", globalProperty("sim/weapons/z[8]")) set(l6_8, -1)  --width

-- свет для панели борт-инжинера
defineProperty("l7_0", globalProperty("sim/weapons/L[0]")) set(l7_0, 1)  --r
defineProperty("l7_1", globalProperty("sim/weapons/L[1]")) set(l7_1, 0.7)  --g
defineProperty("l7_2", globalProperty("sim/weapons/L[2]")) set(l7_2, 0.2)  --b
defineProperty("l7_3", globalProperty("sim/weapons/L[3]")) set(l7_3, 0)  --alfa
defineProperty("l7_4", globalProperty("sim/weapons/L[4]")) set(l7_4, 2) --size
defineProperty("l7_5", globalProperty("sim/weapons/L[5]")) set(l7_5, 0)  --dx
defineProperty("l7_6", globalProperty("sim/weapons/L[6]")) set(l7_6, 30)  --dy
defineProperty("l7_7", globalProperty("sim/weapons/L[7]")) set(l7_7, -90)  --dz
defineProperty("l7_8", globalProperty("sim/weapons/L[8]")) set(l7_8, 15)  --width

-- свет для панели борт-инжинера
defineProperty("l7_1_0", globalProperty("sim/weapons/N[0]")) set(l7_1_0, 1)  --r
defineProperty("l7_1_1", globalProperty("sim/weapons/N[1]")) set(l7_1_1, 0.7)  --g
defineProperty("l7_1_2", globalProperty("sim/weapons/N[2]")) set(l7_1_2, 0.2)  --b
defineProperty("l7_1_3", globalProperty("sim/weapons/N[3]")) set(l7_1_3, 0)  --alfa
defineProperty("l7_1_4", globalProperty("sim/weapons/N[4]")) set(l7_1_4, 1.4) --size
defineProperty("l7_1_5", globalProperty("sim/weapons/N[5]")) set(l7_1_5, 0)  --dx
defineProperty("l7_1_6", globalProperty("sim/weapons/N[6]")) set(l7_1_6, 30)  --dy
defineProperty("l7_1_7", globalProperty("sim/weapons/N[7]")) set(l7_1_7, -30)  --dz
defineProperty("l7_1_8", globalProperty("sim/weapons/N[8]")) set(l7_1_8, 20)  --width

-- свет для левого фонарика
defineProperty("l8_0", globalProperty("sim/weapons/M[0]")) set(l8_0, 1)  --r
defineProperty("l8_1", globalProperty("sim/weapons/M[1]")) set(l8_1, 0.7)  --g
defineProperty("l8_2", globalProperty("sim/weapons/M[2]")) set(l8_2, 0.2)  --b
defineProperty("l8_3", globalProperty("sim/weapons/M[3]")) set(l8_3, 0)  --alfa
defineProperty("l8_4", globalProperty("sim/weapons/M[4]")) set(l8_4, 1.0) --size
defineProperty("l8_5", globalProperty("sim/weapons/M[5]")) set(l8_5, 0)  --dx
defineProperty("l8_6", globalProperty("sim/weapons/M[6]")) set(l8_6, 0)  --dy
defineProperty("l8_7", globalProperty("sim/weapons/M[7]")) set(l8_7, -90)  --dz
defineProperty("l8_8", globalProperty("sim/weapons/M[8]")) set(l8_8, 10)  --width

-- свет в салоне
defineProperty("l9_0", globalProperty("sim/weapons/Prad[0]")) set(l9_0, 1)  --r
defineProperty("l9_1", globalProperty("sim/weapons/Prad[1]")) set(l9_1, 0.7)  --g
defineProperty("l9_2", globalProperty("sim/weapons/Prad[2]")) set(l9_2, 0.5)  --b
defineProperty("l9_3", globalProperty("sim/weapons/Prad[3]")) set(l9_3, 1)  --alfa
defineProperty("l9_4", globalProperty("sim/weapons/Prad[4]")) set(l9_4, 2.5) --size  -- 2026-12-14: was 30 (cabin lights reached the whole aircraft, big FPS cost); Lincoln value
defineProperty("l9_5", globalProperty("sim/weapons/Prad[5]")) set(l9_5, 1)  --dx
defineProperty("l9_6", globalProperty("sim/weapons/Prad[6]")) set(l9_6, 0.1)  --dy
defineProperty("l9_7", globalProperty("sim/weapons/Prad[7]")) set(l9_7, 0)  --dz
defineProperty("l9_8", globalProperty("sim/weapons/Prad[8]")) set(l9_8, 1)  --width

-- 2026-12-14: cabin main ceiling lights (cent_light1/2 in cockpit_lt.obj): same as Prad but 5 m reach
defineProperty("l12_0", globalProperty("sim/weapons/Rrad[0]")) set(l12_0, 1)  --r
defineProperty("l12_1", globalProperty("sim/weapons/Rrad[1]")) set(l12_1, 0.7)  --g
defineProperty("l12_2", globalProperty("sim/weapons/Rrad[2]")) set(l12_2, 0.5)  --b
defineProperty("l12_3", globalProperty("sim/weapons/Rrad[3]")) set(l12_3, 1)  --alfa
defineProperty("l12_4", globalProperty("sim/weapons/Rrad[4]")) set(l12_4, 5)  --size
defineProperty("l12_5", globalProperty("sim/weapons/Rrad[5]")) set(l12_5, 1)  --dx
defineProperty("l12_6", globalProperty("sim/weapons/Rrad[6]")) set(l12_6, 0.1)  --dy
defineProperty("l12_7", globalProperty("sim/weapons/Rrad[7]")) set(l12_7, 0)  --dz
defineProperty("l12_8", globalProperty("sim/weapons/Rrad[8]")) set(l12_8, 1)  --width

-- свет для передней панели
defineProperty("l10_0", globalProperty("sim/weapons/V_msc[0]")) set(l10_0, 6)  --r
defineProperty("l10_1", globalProperty("sim/weapons/V_msc[1]")) set(l10_1, 3.15)  --g
defineProperty("l10_2", globalProperty("sim/weapons/V_msc[2]")) set(l10_2, 1.05)  --b
defineProperty("l10_3", globalProperty("sim/weapons/V_msc[3]")) set(l10_3, 0)  --alfa
defineProperty("l10_4", globalProperty("sim/weapons/V_msc[4]")) set(l10_4, 0.25) --size
defineProperty("l10_5", globalProperty("sim/weapons/V_msc[5]")) set(l10_5, 0)  --dx
defineProperty("l10_6", globalProperty("sim/weapons/V_msc[6]")) set(l10_6, 0)  --dy
defineProperty("l10_7", globalProperty("sim/weapons/V_msc[7]")) set(l10_7, -0.5)  --dz
defineProperty("l10_8", globalProperty("sim/weapons/V_msc[8]")) set(l10_8, 0.2)  --width


-- свет для правой боковой панели
defineProperty("l11_0", globalProperty("sim/weapons/Qrad[0]")) set(l11_0, 1)  --r
defineProperty("l11_1", globalProperty("sim/weapons/Qrad[1]")) set(l11_1, 0.7)  --g
defineProperty("l11_2", globalProperty("sim/weapons/Qrad[2]")) set(l11_2, 0.35)  --b
defineProperty("l11_3", globalProperty("sim/weapons/Qrad[3]")) set(l11_3, 0)  --alfa
defineProperty("l11_4", globalProperty("sim/weapons/Qrad[4]")) set(l11_4, 2.5) --size  -- 2026-12-14: was 15; Lincoln value
defineProperty("l11_5", globalProperty("sim/weapons/Qrad[5]")) set(l11_5, 1)  --dx
defineProperty("l11_6", globalProperty("sim/weapons/Qrad[6]")) set(l11_6, 0.1)  --dy
defineProperty("l11_7", globalProperty("sim/weapons/Qrad[7]")) set(l11_7, 0)  --dz
defineProperty("l11_8", globalProperty("sim/weapons/Qrad[8]")) set(l11_8, 1)  --width






-- panel lights
defineProperty("nvu_lit", globalPropertyf("tu154b2/custom/lights/nvu_panel_int")) -- 
defineProperty("mid_left_panel_int", globalPropertyf("tu154b2/custom/lights/mid_left_panel_int"))  -- яркость свечения пъедестала
defineProperty("left_panel_int", globalPropertyf("tu154b2/custom/lights/left_panel_int"))  -- яркость свечения встроенного освещения панели КВС
defineProperty("right_panel_int", globalPropertyf("tu154b2/custom/lights/right_panel_int"))   -- яркость свечения встроенного освещения панели 2П
defineProperty("mid_right_panel_int", globalPropertyf("tu154b2/custom/lights/mid_right_panel_int"))  -- яркость свечения встроенного освещения средней передней панели
defineProperty("ovhd_panel_int", globalPropertyf("tu154b2/custom/lights/ovhd_panel_int"))   -- яркость свечения встроенного освещения верхней панели
defineProperty("left_panel_flood", globalPropertyf("tu154b2/custom/lights/left_panel_flood"))   -- яркость заливающего света левой панели
defineProperty("right_panel_flood", globalPropertyf("tu154b2/custom/lights/right_panel_flood"))   -- яркость заливающего света правой панели
defineProperty("mid_panel_flood", globalPropertyf("tu154b2/custom/lights/mid_panel_flood"))   -- яркость заливающего света центральной панели
defineProperty("front_panel_flood", globalPropertyf("tu154b2/custom/lights/front_panel_flood"))   -- яркость заливающего света передней панели
defineProperty("ovhd_front_panel_flood", globalPropertyf("tu154b2/custom/lights/ovhd_front_panel_flood"))   -- яркость заливающего света передней части оверхеда
defineProperty("ovhd_back_panel_flood", globalPropertyf("tu154b2/custom/lights/ovhd_back_panel_flood"))   -- яркость заливающего света задней части оверхеда
defineProperty("km_panel_flood", globalPropertyf("tu154b2/custom/lights/km_panel_flood"))   -- яркость освещения панели БИ
defineProperty("eng_panel_flood", globalPropertyf("tu154b2/custom/lights/eng_panel_flood"))   -- яркость освещения панели БИ
defineProperty("azs_panel_flood", globalPropertyf("tu154b2/custom/lights/azs_panel_flood"))   -- освещение панели АЗС
defineProperty("left_spotlight_flood", globalPropertyf("tu154b2/custom/lights/left_spotlight_flood"))   -- яркость левого фонарика


-- controls
defineProperty("cabinl_flood_set", globalPropertyi("tu154b2/custom/lights/cabinl_flood_set"))   -- выключатель освещения кабины

defineProperty("mid_left_panel_int_set", globalPropertyf("tu154b2/custom/lights/mid_left_panel_int_set"))   -- регулятор встроенного освещения передней панели КВС
defineProperty("left_panel_int_set", globalPropertyf("tu154b2/custom/lights/left_panel_int_set"))   -- регулятор встроенного освещения левой панели
defineProperty("right_panel_int_set", globalPropertyf("tu154b2/custom/lights/right_panel_int_set"))   -- регулятор встроенного освещения правой панели
defineProperty("mid_right_panel_int_set", globalPropertyf("tu154b2/custom/lights/mid_right_panel_int_set"))   -- регулятор встроенного освещения передней панели 2П
defineProperty("ovhd_panel_int_set", globalPropertyf("tu154b2/custom/lights/ovhd_panel_int_set"))   -- регулятор встроенного освещения верхней панели
defineProperty("left_panel_flood_set", globalPropertyf("tu154b2/custom/lights/left_panel_flood_set"))   -- регулятор яркости заливающего света левой панели
defineProperty("right_panel_flood_set", globalPropertyf("tu154b2/custom/lights/right_panel_flood_set"))   -- регулятор яркости заливающего света правой панели
defineProperty("mid_panel_flood_set", globalPropertyf("tu154b2/custom/lights/mid_panel_flood_set"))   -- регулятор яркости заливающего света центральной панели

defineProperty("front_panel_flood_set", globalPropertyf("tu154b2/custom/lights/front_panel_flood_set"))   -- регулятор яркости заливающего света передней панели
defineProperty("ovhd_front_panel_flood_set", globalPropertyf("tu154b2/custom/lights/ovhd_front_panel_flood_set"))   -- регулятор яркости заливающего света передней части оверхеда
defineProperty("ovhd_back_panel_flood_set", globalPropertyf("tu154b2/custom/lights/ovhd_back_panel_flood_set"))   -- регулятор яркости заливающего света заднией части оверхеда

defineProperty("eng_panel_flood_set", globalPropertyf("tu154b2/custom/lights/eng_panel_flood_set"))   -- регулятор яркости освещения панели БИ
defineProperty("km_panel_flood_set", globalPropertyf("tu154b2/custom/lights/km_panel_flood_set"))   -- регулятор яркости освещения панели БИ
defineProperty("azs_panel_flood_set", globalPropertyi("tu154b2/custom/lights/azs_panel_flood_set"))   -- выключатель освещения панели АЗС

defineProperty("sign_belts", globalPropertyi("tu154b2/custom/switchers/ovhd/sign_belts")) -- транспарант пристегните ремни
defineProperty("sign_nosmoke", globalPropertyi("tu154b2/custom/switchers/ovhd/sign_nosmoke")) -- транспарант пристегните ремни
defineProperty("sign_exit", globalPropertyi("tu154b2/custom/switchers/ovhd/sign_exit")) -- транспарант пристегните ремни

defineProperty("nvu_power_on", globalPropertyi("tu154b2/custom/switchers/console/nvu_power_on"))

defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- time of frame
-- defineProperty("db1", globalPropertyf("tu154b2/custom/controlls/debug1"))
-- defineProperty("db2", globalPropertyf("tu154b2/custom/controlls/debug2"))


local bright_tbl = {{ -5000, 0},    -- bugs workaround
				  { 0, 0 },   -- 
				  { 0.1, 0.6 },   -- 
            	  { 0.5, 0.85 },   -- 
           		  { 1, 1 },    -- 
          		  { 10000, 1000 }}   -- bugs workaround


				  
				  
				  
				  
local toilet_timer_before = 90
local toilet_use_timer = 60



-- Groza control panel on the front panel (Groza_Glass.obj): its lit labels follow the
-- middle front panel light knob, but only at dusk/night (hidden in daylight)
local rls_panel_lit = createGlobalPropertyf("tu154b2/custom/lights/rls_panel_lit", 0)
local sun_pitch_rls = globalPropertyf("sim/graphics/scenery/sun_pitch_degrees")

-- 2026-12-02 FPS: the instrument spill lights in objects/azs_panels.obj now exist once per position
-- (instead of 10 copies, one per knob step). Each knob dims its lights through its own
-- instrument_brightness_ratio channel, with the same 10 steps as before (power gating stays in the object).
local inst_sp_channels = {
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[2]"), globalProperty("tu154b2/custom/lights/left_panel_int_set"), 1 },
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[3]"), globalProperty("tu154b2/custom/lights/mid_right_panel_int_set"), 1 },
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[5]"), globalProperty("tu154b2/custom/lights/right_panel_int_set"), 1 },
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[6]"), globalProperty("tu154b2/custom/switchers/airbleed/ground_cond_on_cap"), 1 },
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[7]"), globalProperty("tu154b2/custom/switchers/airbleed/skv_faster_work_cap"), 1 },
	{ globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[8]"), globalProperty("tu154b2/custom/lights/km_panel_flood_set"), 0.1 },
}

local function inst_sp_update()
	for _, c in ipairs(inst_sp_channels) do
		local step = math.ceil(get(c[2]) / c[3] - 0.001)
		if step < 0 then step = 0 elseif step > 10 then step = 10 end
		set(c[1], step / 10)
	end
end

defineProperty("cabin_bus36_left", globalPropertyf("tu154b2/custom/elec/bus36_volt_left"))
defineProperty("cabin_bus36_right", globalPropertyf("tu154b2/custom/elec/bus36_volt_right"))

-- ===== soft lamps: each lamp of the cockpit objects follows its on/off value smoothly =====
-- 2026-12-24: moved here from xtlua (T154.zsmooth_lights), same names and same speed
local soft_lamps = {}
local function soft_lamp(source, lamp)
	soft_lamps[#soft_lamps + 1] = { globalProperty(source), globalPropertyf(lamp) }
end

-- tu154b2/custom/lights/<name> -> tu154m/custom/lights/<name>_new
for _, name in ipairs({
	"wpt_lamp", "msg_lamp", "trimm_zero_pitch", "trimm_zero_roll", "trimm_zero_course", "toga", "decision_height",
	"roll_right_high", "pull_up", "wrong_trimm", "controll_roll", "controll_pitch", "yoke_sign", "triangle", "controll_thrust",
	"course_lim", "gs_lim", "fire", "damper_course", "damper_roll", "damper_pitch", "pitch_control_fail", "roll_control_fail",
	"no_reserve_c", "no_reserve_g", "ga_main_fail", "ga_reserve_fail", "gs_low", "srpbz_fail", "warning_terrain", "azimuth_autonom",
	"change_ch_o", "diss_memory", "correct_on", "dist_autonom", "nvu_vor_automat", "mgv_control_fail", "nvu_fail", "stuard_call",
	"cockpit_p_low", "fp_eng_fail_1", "fp_reverse_1", "fp_eng_fail_2", "fp_eng_fail_3", "fp_reverse_3", "flaps_1_valve",
	"flaps_2_valve", "spoilers_mid_left", "spoilers_inn_left", "spoilers_inn_right", "spoilers_mid_right", "flaps_unsync",
	"slats_unsync", "gears_green_left", "gears_green_front", "gears_green_right", "gears_red_left", "gears_red_front",
	"gears_red_right", "gears_not_ext", "alpha_high", "g_force_high", "small/fuel_flow_from_4", "small/fuel_flow_from_2",
	"small/fuel_porc_reserv", "small/fuel_flow_from_3", "small/fuel_tank2_right_fail", "small/fuel_tank2_left_fail",
	"small/fuel_tank3_left_fail", "small/fuel_tank3_right_fail", "small/fuel_reserv_trans_left", "small/fuel_reserv_trans_right",
	"small/msrp_mars", "small/msrp_up2", "small/msrp_mlp_aux", "small/msrp_mlp_main", "small/antiice_wings", "small/antiice_eng_3",
	"small/antiice_eng_2", "small/antiice_slats", "small/antiice_eng_1", "small/vd15_lamp", "absu_work", "small/tks_main_fail",
	"auasp_lamp", "exit_lamp", "small/pnp_rsbn_left", "small/pnp_sp_left", "small/pnp_vor_left", "small/pnp_nv_left",
	"small/pnp_nv_right", "small/pnp_vor_right", "small/pnp_sp_right", "small/pnp_rsbn_right", "small/sp50_c1", "small/sp50_g1",
	"small/sp50_g2", "small/sp50_c2", "small/transponder_green", "small/dme_km_left", "small/dme_mile_left", "small/dme_km_right",
	"small/dme_mile_right", "small/oil_meter_1", "small/oil_meter_2", "small/oil_meter_3", "marker_2", "marker_3", "marker_1",
	"stab_m", "vor_lamp", "stab_v", "nvu_lamp", "stab_h", "stab_roll", "stab_pitch", "zk_lamp", "thrust_automat", "course",
	"glideslope", "no_ag_controll", "sns_lamp", "speed_high", "check_alt_left", "check_alt_right", "sso_connect", "fuel_less_2500",
	"sso_danger", "roll_left_high", "apu/pta6_fail", "apu/start_apu", "apu/high_rpm", "apu/high_temp", "apu/work_mode",
	"apu/start_ready", "apu/low_oil_press", "apu/fuel_press", "apu/low_oil", "apu/doors_open", "engines/eng1_reverse_lock",
	"engines/eng1_reverse_doors", "engines/eng1_vna33", "engines/eng1_vna0", "engines/eng1_bypass_valve",
	"engines/eng1_filter_fail", "engines/eng1_oil_p", "engines/eng1_fuel_p", "engines/eng1_oil_level", "engines/eng1_chips",
	"engines/eng1_t_high", "engines/eng1_dangerous_vibro", "engines/eng1_high_vibro", "engines/eng2_dangerous_vibro",
	"engines/eng2_high_vibro", "engines/eng2_oil_level", "engines/eng2_chips", "engines/eng2_t_high", "engines/eng2_oil_p",
	"engines/eng2_bypass_valve", "engines/eng2_filter_fail", "engines/eng2_vna33", "engines/eng2_vna0", "engines/eng_at_on",
	"engines/eng_block", "engines/eng3_dangerous_vibro", "engines/eng3_high_vibro", "engines/eng3_oil_level", "engines/eng3_chips",
	"engines/eng3_t_high", "engines/eng3_oil_p", "engines/eng3_fuel_p", "engines/eng3_bypass_valve", "engines/eng3_filter_fail",
	"engines/eng3_vna33", "engines/eng3_vna0", "engines/eng3_reverse_lock", "engines/eng3_reverse_doors", "ra56_pitch_fail_1",
	"ra56_pitch_fail_2", "ra56_pitch_fail_3", "ra56_roll_fail_1", "ra56_roll_fail_2", "ra56_roll_fail_3", "ra56_course_fail_1",
	"ra56_course_fail_2", "ra56_course_fail_3", "nvu_no_reserve", "fire/smoke_1", "fire/smoke_zone2_left", "fire/smoke_zone3",
	"fire/smoke_zone2_right", "fire/smoke_zone4", "fire/smoke_2", "fire/smoke_zone5_left", "fire/smoke_zone5_right",
	"fire/smoke_zone6", "button/fire_ng", "fire/fire_eng_1", "fire/fire_eng_2", "fire/fire_eng_3", "button/fire_turn_1",
	"button/fire_turn_2", "button/fire_turn_3", "fire/overheat_eng_1", "fire/overheat_eng_2", "fire/overheat_eng_3",
	"fire/fuel_off_eng_1", "fire/fuel_off_eng_2", "fire/fuel_off_eng_3", "fire/check_overheat", "fire/fire_apu", "fire/turn_on_spz",
	"left_front_pax_door", "left_mid_pax_door", "other_hatches", "right_mid_pax_door", "cargo_front_door", "cargo_back_door",
	"turn63_lamp", "nosewheel_turn_off", "busters_off", "water_level_1", "water_level_12", "water_level_14", "water_level_0",
	"gears_red_left_eng", "gears_red_front_eng", "gears_red_right_eng", "gears_green_left_eng", "gears_green_front_eng",
	"gears_green_right_eng", "engines/eng2_fuel_p", "small/transponder1_fail", "small/transponder1_kd", "small/transponder1_kp",
	"small/leftside_yellow", "small/front_hydr_fail_1", "small/front_hydr_fail_2", "small/front_hydr_fail_3",
	"small/front_hydr_fail_4", "small/stu_roll", "small/stu_pitch", "small/stu_toga", "small/at_2", "small/at_1", "small/nav_1_to",
	"small/nav_1_from", "small/nav_2_to", "small/nav_2_from", "small/bkk_ok", "small/heat_ok_1", "small/heat_ok_2",
	"small/heat_ok_3", "small/left_bus_on_tr2", "small/right_bus_on_tr1", "small/pts250_n1", "small/pts250_n2", "small/vu_on_1",
	"small/turn_off_bat_1", "small/left_bus_use_bat", "small/turn_off_bat_3", "small/vu_on_2", "small/turn_off_bat_2",
	"small/right_bus_use_bat", "small/turn_off_bat_4", "small/bus_connected", "small/emerg_inv_115", "small/bus_npk_1",
	"small/bus_npk_2", "small/starter_high_rpm_1", "small/starter_high_rpm_2", "small/fuel_tank1_used", "small/starter_high_rpm_3",
	"small/fuel_flow_auto_fail", "small/fuel_cut_off_1", "small/fuel_cut_off_2", "small/fuel_cut_off_3", "small/fuel_level_automat",
	"small/skv_overheat", "small/eng_hydr_fail_1", "small/eng_hydr_fail_2", "small/eng_hydr_fail_3", "small/eng_hydr_fail_4",
	"small/skv_overpress_left", "small/skv_overpress_right", "small/skv_bleed_fail_1", "small/skv_bleed_fail_2",
	"small/skv_bleed_fail_3", "small/skv_tail_temp", "small/skv_bleed_closed_1", "small/skv_bleed_closed_2",
	"small/skv_bleed_closed_3", "small/apd_work_1", "small/apd_work_2", "small/apd_work_3", "small/close_toilet",
	"small/srd_low_press", "small/srd_overpress", "small/soi_ice_detected", "small/soi_work", "small/tail_temp_high",
	"small/lavatory_heat", "small/galley_heat", "small/turn_on_aux", "small/tks_contr_fail", "small/fuel_pump_1",
	"small/fuel_pump_2", "small/fuel_pump_3", "small/fuel_pump_4", "small/fuel_pump_10", "small/fuel_pump_11",
	"small/fuel_pump_left_5", "small/fuel_pump_left_6", "small/fuel_pump_left_7", "small/fuel_pump_left_8",
	"small/fuel_pump_left_9", "small/fuel_pump_right_5", "small/fuel_pump_right_6", "small/fuel_pump_right_7",
	"small/fuel_pump_right_8", "small/fuel_pump_right_9",
}) do
	soft_lamp("tu154b2/custom/lights/" .. name, "tu154m/custom/lights/" .. name .. "_new")
end
-- lamps with other names
soft_lamp("tu154m/custom/lights/engines/eng1_stop_gas", "tu154m/custom/lights/engines/eng1_stop_gas_new")
soft_lamp("tu154m/custom/lights/engines/eng2_stop_gas", "tu154m/custom/lights/engines/eng2_stop_gas_new")
soft_lamp("tu154m/custom/lights/engines/eng3_stop_gas", "tu154m/custom/lights/engines/eng3_stop_gas_new")
soft_lamp("tu154b2/custom/lights/small/apu_gen_on", "tu154m/custom/lights/small/apu_gen_on_new2")
soft_lamp("tu154b2/custom/lights/engines/eng1_stp", "tu154m/custom/lights/engines/eng1_temp_podsh")
soft_lamp("tu154b2/custom/lights/engines/eng2_stp", "tu154m/custom/lights/engines/eng2_temp_podsh")
soft_lamp("tu154b2/custom/lights/engines/eng3_stp", "tu154m/custom/lights/engines/eng3_temp_podsh")

-- "2500 kg left" lamp of the engineer: its own value during the engineer's lamp test, else the pilots' lamp
local lamp_2500 = globalPropertyf("tu154m/custom/lights/small/fuel_2500_new")
local lamp_2500_eng = globalPropertyf("tu154b2/custom/lights/small/fuel_2500")
local lamp_2500_front = globalPropertyf("tu154b2/custom/lights/fuel_less_2500")
local lamp_test_eng = globalPropertyi("tu154b2/custom/buttons/lamp_test_engines")
-- engineer's FIRE lamp: fire_panel.lua sets it every frame, here it only fades towards 0
local lamp_fire = globalPropertyf("tu154m/custom/lights/fire/fire_switch")

local function soft(target, lamp, step)
	local now = get(lamp)
	local new
	if target >= 0.999 and now >= 0.99 then new = 1
	elseif target <= 0.001 and now <= 0.01 then new = 0
	else new = now + (target - now) * step end
	if new ~= now then set(lamp, new) end
end

local function soft_lamps_update()
	local step = math.min(1, 11 * get(frame_time))
	for _, l in ipairs(soft_lamps) do soft(get(l[1]), l[2], step) end
	soft(0, lamp_fire, step)
	soft(get(lamp_test_eng) > 0 and get(lamp_2500_eng) or get(lamp_2500_front), lamp_2500, step)
end

if sasl.registerFlightLoop and sasl.scheduleFlightLoop then
	-- runs after the flight model, when every other file has already set its values for this frame
	local AFTER_FLIGHT_MODEL = 1
	sasl.scheduleFlightLoop(sasl.registerFlightLoop(AFTER_FLIGHT_MODEL, function()
		soft_lamps_update()
		return -1 -- every frame
	end), -1)
end

function update()

local passed = get(frame_time)

-- calculate light coefficients depending on bus voltages
local light_coef_27 = (get(bus27_volt_left) + get(bus27_volt_right)) / (29 * 2) -- настроить светимость так, чтобы при половине питания свет все-же был.

local light_coef_115 = (get(bus115_1_volt) + get(bus115_3_volt)) / (117 * 2)


local current_115 = 0

-- internal panel lights
local pedestal_int = get(mid_left_panel_int_set) * light_coef_115
set(mid_left_panel_int, pedestal_int * 0.1)

local nvu_int = get(mid_left_panel_int_set) * light_coef_115 * get(nvu_power_on)
set(nvu_lit, nvu_int * 0.1)

local left_pan_int = get(left_panel_int_set) * light_coef_115
set(left_panel_int, left_pan_int * 0.1)

local right_pan_int = get(right_panel_int_set) * light_coef_115
set(right_panel_int, right_pan_int * 0.1)

local mid_pan_int = get(mid_right_panel_int_set) * light_coef_115
set(mid_right_panel_int, mid_pan_int * 0.1)
local rls_night = math.max(0, math.min(1, (6 - get(sun_pitch_rls)) / 10)) -- 0 with the sun above +6 deg, full below -4 deg
set(rls_panel_lit, mid_pan_int * 0.1 * rls_night)

local ovhd_pan_int = get(ovhd_panel_int_set) * light_coef_115
set(ovhd_panel_int, ovhd_pan_int * 0.1)


-- panel flood lights
local left_flood = get(left_panel_flood_set) * light_coef_27
set(l1_3, left_flood * 1.5)
set(left_panel_flood, left_flood)

local right_flood = get(right_panel_flood_set) * light_coef_27
set(l2_3, right_flood * 1.5)
set(right_panel_flood, right_flood)

local front_flood = get(front_panel_flood_set) * light_coef_27
set(l3_3, front_flood * 1.5)
set(front_panel_flood, front_flood)

local pedestal_flood = get(mid_panel_flood_set) * light_coef_27
set(l4_3, pedestal_flood * 1.5)
set(mid_panel_flood, pedestal_flood)

local ovhd_fr_flood = get(ovhd_front_panel_flood_set) * light_coef_27
set(l5_3, ovhd_fr_flood * 1.5)
set(ovhd_front_panel_flood, ovhd_fr_flood )

local ovhd_bk_flood = get(ovhd_back_panel_flood_set) * light_coef_27
set(l6_3, ovhd_bk_flood * 1.5)
set(ovhd_back_panel_flood, ovhd_bk_flood)

local eng_flood = get(eng_panel_flood_set) * light_coef_27
set(l7_3, eng_flood * 1.5)
set(l7_1_3, eng_flood * 1.5)
set(eng_panel_flood, eng_flood)
    
    
local km_flood = get(km_panel_flood_set) * light_coef_27
set(l10_3, km_flood * 0.5)  -- KM panel spill lamps under the oil quantity indicator: max brightness 1/3 of original (was 1.5)
set(km_panel_flood, km_flood)

local azs_flood = get(azs_panel_flood_set) * light_coef_27
set(azs_panel_flood, azs_flood)


-- cockpit lights
local non_HDR = 1 - get(HDR_on) -- enable default lights if HDR is disabled

local cockpit_flood = get(cabinl_flood_set) * light_coef_27
set(default_cockpit_flood, interpolate(bright_tbl, cockpit_flood) * 0.8) 

set(default_eng_panel_flood, interpolate(bright_tbl, eng_flood) * non_HDR)
set(default_pedestal_flood, interpolate(bright_tbl, pedestal_flood) * non_HDR)

-- cabin lights
-- if (get(gen1_work_bus) + get(gen2_work_bus) + get(gen3_work_bus) > 1 or get(gpu_work_bus) == 1) and get(percent_lights_on) > 0.15 then
	-- --set(cockpit_light_cc_115, 25)
	-- set(cabin_2d_light, non_HDR * light_coef_115)
-- else
	-- set(cockpit_light_cc_115, 0)
	set(cabin_2d_light, 0)
--end
 
set(l9_3, light_coef_27)
-- with 36 V on, the cabin lights are never dimmer than full (moved from xtlua T154.systems, 2026-12-23)
if light_coef_27 < 1 and (get(cabin_bus36_left) > 5 or get(cabin_bus36_right) > 5) then set(l9_3, 1) end
set(l12_3, light_coef_27)
set(l11_3, light_coef_27/8)

-- cabin signs
set(exit_lamp, get(sign_exit) * light_coef_27)
set(fasten_seatbelts_lamp, get(sign_belts) * light_coef_27)
set(nosmoking_lamp, get(sign_nosmoke) * light_coef_27)

-- toilet lamp
toilet_timer_before = toilet_timer_before - passed

if toilet_timer_before < 0 then
	
	set(toilet_busy_lamp, light_coef_27) -- turn on the light
	toilet_use_timer = toilet_use_timer - passed
	
	if toilet_use_timer < 0 then
		toilet_use_timer = math.random(60, 300) -- set new time for toilet use
		toilet_timer_before = math.random(120, 600) -- set new time before next toilet use
		set(toilet_busy_lamp, 0) -- turn off the light
	end

end

set(seats_leters_lamp, light_coef_27)



-- calculate currents
local current_27 = left_flood + right_flood + front_flood + pedestal_flood * 0.7 
current_27 = current_27 + ovhd_fr_flood * 0.7 + ovhd_bk_flood * 0.7 + eng_flood + azs_flood * 1.5 + cockpit_flood * 0.5

set(cockpit_light_cc_left, current_27 * get(bus27_volt_left) / 58)
set(cockpit_light_cc_right, current_27 * get(bus27_volt_right) / 58)



inst_sp_update() -- 2026-12-02 FPS: azs_panels.obj instrument spill light brightness

end