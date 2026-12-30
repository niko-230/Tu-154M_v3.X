-- this is ground service panel
size = {655, 880}

--defineProperty("save_state", globalPropertyi("tu154b2/custom/save_state")) -- принудительное сохранение состояния самолета
-- time
defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- flight time

defineProperty("show_ground_panel",globalPropertyi("tu154b2/custom/panels/show_ground_panel")) -- показать панель наземного обслуживания

defineProperty("reset_crew",globalPropertyi("tu154b2/custom/sound/reset_crew")) -- сброс фраз команды

defineProperty("failures_enabled", globalPropertyi("tu154b2/custom/failures/failures_enabled"))

defineProperty("have_pedals", globalPropertyi("tu154b2/custom/have_pedals"))

--defineProperty("save_state_enabled",globalPropertyi("tu154b2/custom/save_state_enabled")) -- включено ли сохранение состояния самолета
defineProperty("reset_state",globalPropertyi("tu154b2/custom/reset_state")) -- сброс состояния самолета


defineProperty("sounds_volume", globalPropertyi("tu154b2/custom/sounds_voulme")) -- общая громкость звуков

defineProperty("hide_eng_objects", globalPropertyi("tu154b2/custom/lang/hide_eng_objects")) -- спрятать английские объекты кабины
defineProperty("hide_rus_objects", globalPropertyi("tu154b2/custom/lang/hide_rus_objects")) -- спрятать английские объекты кабины

defineProperty("slider_1", globalProperty("sim/cockpit2/switches/custom_slider_on[0]")) -- window L
defineProperty("slider_2", globalProperty("sim/cockpit2/switches/custom_slider_on[1]")) -- window R
defineProperty("slider_3", globalProperty("sim/cockpit2/switches/custom_slider_on[2]")) -- cargo 1
defineProperty("slider_4", globalProperty("sim/cockpit2/switches/custom_slider_on[3]")) -- cargo 2
defineProperty("slider_5", globalProperty("sim/cockpit2/switches/custom_slider_on[4]")) -- pax door 1
defineProperty("slider_6", globalProperty("sim/cockpit2/switches/custom_slider_on[5]")) -- pax door 2
defineProperty("slider_7", globalProperty("sim/cockpit2/switches/custom_slider_on[6]")) -- kitchen door
defineProperty("slider_8", globalProperty("sim/cockpit2/switches/custom_slider_on[7]")) --
defineProperty("slider_9", globalProperty("sim/cockpit2/switches/custom_slider_on[8]")) -- yokes
defineProperty("slider_10", globalProperty("sim/cockpit2/switches/custom_slider_on[9]")) -- 
defineProperty("slider_11", globalProperty("sim/cockpit2/switches/custom_slider_on[10]")) -- 
defineProperty("slider_12", globalProperty("sim/cockpit2/switches/custom_slider_on[11]")) -- 


defineProperty("gear_blocks", globalPropertyi("tu154b2/custom/anim/gear_blocks")) -- установка блоков шасси
defineProperty("sensors_caps", globalPropertyi("tu154b2/custom/anim/sensors_caps")) -- установка крышек датчиков
defineProperty("engine_caps", globalPropertyi("tu154b2/custom/anim/engine_caps")) -- установка крышек двигателей

defineProperty("gpu_present", globalPropertyi("tu154b2/custom/anim/gpu_present")) -- 

defineProperty("ladder_1_call", globalPropertyi("tu154b2/custom/anim/ladder_1_call")) -- трап. 100 - скрыт. +50..0 - подъезжает, 0 - стоит возле замолета, 0..-50 - уезжает
defineProperty("ladder_2_call", globalPropertyi("tu154b2/custom/anim/ladder_2_call")) -- 
defineProperty("catering_call", globalPropertyi("tu154b2/custom/anim/catering_call")) -- 
defineProperty("deice_call", globalPropertyi("sim/custom/t154gnd/ai_started")) -- 
defineProperty("fuel_tanker_call", globalPropertyi("tu154b2/custom/anim/fuel_tanker_call")) -- 


defineProperty("ladder_1", globalPropertyf("tu154b2/custom/anim/ladder_1")) -- - скрыт. +50..0 - подъезжает, 0 - стоит возле замолета, 0..-50 - уезжает	100 
defineProperty("ladder_2", globalPropertyf("tu154b2/custom/anim/ladder_2")) -- 
defineProperty("catering", globalPropertyf("tu154b2/custom/anim/catering")) -- 
defineProperty("deice", globalPropertyf("tu154b2/custom/anim/deice")) -- 
defineProperty("deice2", globalPropertyf("tu154b2/custom/anim/deice2")) -- 


defineProperty("mil_tech", globalPropertyi("sim/custom/t154cfg/hide_mil")) 

defineProperty("fuel_tanker", globalPropertyf("tu154b2/custom/anim/fuel_tanker")) -- 

defineProperty("GS", globalPropertyf("sim/flightmodel/position/groundspeed"))  -- ground speed

defineProperty("eng_rpm1", globalProperty("sim/flightmodel/engine/ENGN_N2_[0]"))   
defineProperty("eng_rpm2", globalProperty("sim/flightmodel/engine/ENGN_N2_[1]"))
defineProperty("eng_rpm3", globalProperty("sim/flightmodel/engine/ENGN_N2_[2]"))

defineProperty("zone_1_pr",globalPropertyi("tu154b2/custom/payload/zone_1"))
defineProperty("zone_2_pr",globalPropertyi("tu154b2/custom/payload/zone_2"))
defineProperty("zone_4_pr",globalPropertyi("tu154b2/custom/payload/zone_4"))
defineProperty("zone_5_pr",globalPropertyi("tu154b2/custom/payload/zone_5"))
defineProperty("zone_6_pr",globalPropertyi("tu154b2/custom/payload/zone_6"))

defineProperty("cargo_1_pr",globalPropertyi("tu154b2/custom/payload/cargo_1"))
defineProperty("cargo_2_pr",globalPropertyi("tu154b2/custom/payload/cargo_2"))

defineProperty("kitchens_pr",globalPropertyi("tu154b2/custom/payload/kitchens"))

defineProperty("enable_walk", globalPropertyi("sim/custom/t154_camera/enable_walk"))


defineProperty("static_fail_L", globalPropertyi("sim/operation/failures/rel_static"))  -- static fail
defineProperty("static_fail_R", globalPropertyi("sim/operation/failures/rel_static2"))  -- static fail
defineProperty("rel_pitot", globalPropertyi("sim/operation/failures/rel_pitot")) -- Pitot 1 - Blockage
defineProperty("rel_pitot2", globalPropertyi("sim/operation/failures/rel_pitot2")) -- Pitot 2 - Blockage
defineProperty("alpha_fail", globalPropertyi("sim/operation/failures/rel_AOA"))  -- angle of attack fail

--defineProperty("parkbrake", globalPropertyf("sim/flightmodel/controls/parkbrake")) -- Parking Brake
--defineProperty("parkbrake", globalPropertyf("tu154b2/custom/SC/controls/parkbrake")) 

defineProperty("deflection_mtr_1", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[0]")) -- 
defineProperty("deflection_mtr_2", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[1]")) -- 
defineProperty("deflection_mtr_3", globalProperty("sim/flightmodel2/gear/tire_vertical_deflection_mtr[2]")) -- 


defineProperty("enable_crew_vo", globalPropertyi("tu154b2/custom/sounds/enable_crew_vo")) -- включены фразы екипажа
defineProperty("show_fail_panel",globalPropertyi("tu154b2/custom/panels/show_fail_panel")) -- показать панель отказов
defineProperty("show_gns", globalPropertyi("tu154b2/custom/anim/show_gns"))
--defineProperty("show_RXP",globalPropertyi("tu154b2/custom/anim/RXP"))
--defineProperty("RXP_ID",globalPropertyi("RXP/radios/indicators/gps_nav_id"))

defineProperty("thro_spread", globalPropertyf("tu154b2/custom/engines/thro_spread")) -- мощность стартера. 0.18 для нормального запуска

-- custom fails
defineProperty("pitot_fail1", globalPropertyi("tu154b2/custom/failures/pitot1")) -- Pitot 1 - Blockage
defineProperty("pitot_fail2", globalPropertyi("tu154b2/custom/failures/pitot2")) -- Pitot 2 - Blockage
defineProperty("static_fail_L", globalPropertyi("tu154b2/custom/failures/static1"))  -- static fail
defineProperty("static_fail_R", globalPropertyi("tu154b2/custom/failures/static2"))  -- static fail
defineProperty("uap_fail", globalPropertyi("tu154b2/custom/failures/AOA")) -- fail
ai_type = globalPropertyi("sim/custom/t154gnd/ai_fluid_type")
ai_timeout = globalPropertyf("sim/custom/t154gnd/ai_fluid_timeout_set")
defineProperty("ismaster", globalPropertyf("scp/api/ismaster")) -- Master. 0 = plugin not found, 1 = slave 2 = master

local text_-- font = loadBitmapFont(moduleDirectory .."/Custom Module/basic_font.fnt")


-- load images

defineProperty("bg_img", loadImage("ground_tex.png")) -- ENG
defineProperty("bg_img_rus", loadImage("ground_tex_RUS.png")) -- ENG

defineProperty("green_lamp", loadImage("overhead_tex.png", 1825, 706, 19, 19))
defineProperty("yellow_lamp", loadImage("overhead_tex.png", 1825, 672, 19, 19))

defineProperty("lev_img", loadImage("absu_ess_RUS.png", 432, 323, 30, 29))




-- sim/operation/toggle_yoke

yokes_cmd = findCommand("sim/operation/toggle_yoke")


function yokes_hnd(phase)
	if 0 == phase then
		set(slider_9, 1 - get(slider_9))
	end
	return 0
end

registerCommandHandler(yokes_cmd, 0, yokes_hnd)






local ladder_1_pos = get(ladder_1)
local ladder_2_pos = get(ladder_2)
local catering_pos = get(catering)
local deice_pos = get(deice)
local deice_pos2 = get(deice2)
local deice_process = 1
local deice_process_dir = 0
local fuel_tanker_pos = get(fuel_tanker)
local notLoaded = true

local failPanelShow = false

local reset_click = false
local MASTER = get(ismaster) ~= 1	

local function coldDarkReset()
	if get(eng_rpm1) < 10 and get(eng_rpm2) < 10 and get(eng_rpm3) < 10 then
		-- make acf empty
		set(zone_1_pr, 0)
		set(zone_2_pr, 0)
		set(zone_4_pr, 0)
		set(zone_5_pr, 0)
		set(zone_6_pr, 0)
		
		set(cargo_1_pr, 0)
		set(cargo_2_pr, 0)
		
		set(kitchens_pr, 20)
	end
	
	notLoaded = false
	return true

end




local load_counter = 0

function update()
	local passed = get(frame_time)
	--local groundspeed = get(GS)
	
	load_counter = load_counter + passed
	
	if notLoaded and load_counter > 3 then
		coldDarkReset()
	end
	
	-- main sound volume
	setMasterGain(get(sounds_volume))
	
	
	
	ladder_1_pos = get(ladder_1)
	ladder_2_pos = get(ladder_2)
    deice_pos = get(deice)
    deice_pos2 = get(deice2)
	catering_pos = get(catering)
	fuel_tanker_pos = get(fuel_tanker)	
	
	-- -100..0 - to acf
	-- 0..+100 - from acf

	-- ladder 1
	if get(ladder_1_call) == 1 then -- call to acf
		if ladder_1_pos == 500 then -- make it appear
			ladder_1_pos = -50
		elseif ladder_1_pos >= -50 and ladder_1_pos < 0 then -- move to the aircraft
			ladder_1_pos = ladder_1_pos + passed * 2.7
			if ladder_1_pos > 0 then ladder_1_pos = 0 end
		elseif ladder_1_pos > 0 then -- call it back from moved away position
			ladder_1_pos = ladder_1_pos - passed * 2.7
			if ladder_1_pos < 0 then ladder_1_pos = 0 end
		end
	else -- cal from acf
		if ladder_1_pos < 0 and ladder_1_pos > -50 then -- send back, if cancelled
			ladder_1_pos = ladder_1_pos - passed * 2.7
			if ladder_1_pos < -50 then ladder_1_pos = -50 end
		elseif ladder_1_pos >= 0 and ladder_1_pos < 50 then -- move from the aircraft
			ladder_1_pos = ladder_1_pos + passed * 2.7
			if ladder_1_pos > 50 then ladder_1_pos = 50 end
		end
	end
	
	-- ladder 2
	if get(ladder_2_call) == 1 then -- call to acf
		if ladder_2_pos == 500 then -- make it appear
			ladder_2_pos = -50
		elseif ladder_2_pos >= -50 and ladder_2_pos < 0 then -- move to the aircraft
			ladder_2_pos = ladder_2_pos + passed * 2.7
			if ladder_2_pos > 0 then ladder_2_pos = 0 end
		elseif ladder_2_pos > 0 then -- call it back from moved away position
			ladder_2_pos = ladder_2_pos - passed * 2.7
			if ladder_2_pos < 0 then ladder_2_pos = 0 end
		end
	else -- cal from acf
		if ladder_2_pos < 0 and ladder_2_pos > -50 then -- send back, if cancelled
			ladder_2_pos = ladder_2_pos - passed * 2.7
			if ladder_2_pos < -50 then ladder_2_pos = -50 end
		elseif ladder_2_pos >= 0 and ladder_2_pos < 50 then -- move from the aircraft
			ladder_2_pos = ladder_2_pos + passed * 2.7
			if ladder_2_pos > 50 then ladder_2_pos = 50 end
		end
	end
	
	
	-- catering
	if get(catering_call) == 1 then -- call to acf
		if catering_pos == 500 then -- make it appear
			catering_pos = -50
		elseif catering_pos >= -50 and catering_pos < 0 then -- move to the aircraft
			catering_pos = catering_pos + passed * 2.7
			if catering_pos > 0 then catering_pos = 0 end
		elseif catering_pos > 0 then -- call it back from moved away position
			catering_pos = catering_pos - passed * 2.7
			if catering_pos < 0 then catering_pos = 0 end
		end
	else -- cal from acf
		if catering_pos < 0 and catering_pos > -50 then -- send back, if cancelled
			catering_pos = catering_pos - passed * 2.7
			if catering_pos < -50 then catering_pos = -50 end
		elseif catering_pos >= 0 and catering_pos < 50 then -- move from the aircraft
			catering_pos = catering_pos + passed * 2.7
			if catering_pos > 50 then catering_pos = 50 end
		end
	end
    
	-- de_ice
	if get(deice_call) == 1 then -- call to acf
		if deice_pos == 500 then -- make it appear
			deice_pos = -50
		elseif deice_pos >= -50 and deice_pos < 0 then -- move to the aircraft
			deice_pos = deice_pos + passed * 3.5
			if deice_pos > 0 then deice_pos = 0 end
		elseif deice_pos > 0 then -- call it back from moved away position
			deice_pos = deice_pos - passed * 3.5
			if deice_pos < 0 then deice_pos = 0 end
		end
	elseif get(deice2) == 0 then  -- cal from acf
		if deice_pos > -50 and deice_pos < 1 then -- send back, if cancelled
			deice_pos = deice_pos - passed * 3.5
			if deice_pos < -50 and get(mil_tech) > 0 then deice_pos = -50 end
			if deice_pos < -45 and get(mil_tech) < 1 then deice_pos = 500 end
		end
	end
    
    if deice_pos == 0 and get(deice_call) == 1 then
        if deice_pos2 < 1 then
            deice_pos2 = deice_pos2 + passed * 0.2
        elseif deice_pos2 > 1 then
           deice_pos2 = deice_process
        end
    elseif get(deice_call) == 0 then
        if deice_pos2 > 0 then
            deice_pos2 = deice_pos2 - passed * 0.15
        else
          deice_pos2 = 0
        end
        deice_process = 1
        deice_process_dir = 0
    end
        
    if deice_pos2 > 1 then
        if deice_process_dir == 0 then
            deice_process = deice_process + passed * 0.25
        else
            deice_process = deice_process - passed * 0.25
        end
        if deice_process > 3.4 then
          deice_process_dir = 1
        elseif deice_process < 2.3 then
         deice_process_dir = 0
        end   
    end

    
    
    
    
	-- fuel tanker
	if get(fuel_tanker_call) == 1 then -- call to acf
		if fuel_tanker_pos == 500 then -- make it appear
			fuel_tanker_pos = -50
		elseif fuel_tanker_pos >= -50 and fuel_tanker_pos < 0 then -- move to the aircraft
			fuel_tanker_pos = fuel_tanker_pos + passed * 2.7
			if fuel_tanker_pos > 0 then fuel_tanker_pos = 0 end
		elseif fuel_tanker_pos > 0 then -- call it back from moved away position
			fuel_tanker_pos = fuel_tanker_pos - passed * 2.7
			if fuel_tanker_pos < 0 then fuel_tanker_pos = 0 end
		end
	else -- cal from acf
		if fuel_tanker_pos < 0 and fuel_tanker_pos > -50 then -- send back, if cancelled
			fuel_tanker_pos = fuel_tanker_pos - passed * 2.7
			if fuel_tanker_pos < -50 then fuel_tanker_pos = -50 end
		elseif fuel_tanker_pos >= 0 and fuel_tanker_pos < 50 then -- move from the aircraft
			fuel_tanker_pos = fuel_tanker_pos + passed * 2.7
			if fuel_tanker_pos > 50 then fuel_tanker_pos = 50 end
		end
	end
	
	MASTER = get(ismaster) ~= 1
	-- make all stuff disappear when acf moves
	if math.abs(get(GS)) > 1 or get(gear_blocks) < 1 or get(deflection_mtr_3) < 0.001 then -- 
		ladder_1_pos = 500
		ladder_2_pos = 500
		catering_pos = 500
		fuel_tanker_pos = 500
		
		set(ladder_1_call, 0)
		set(ladder_2_call, 0)
		set(catering_call, 0)
		set(fuel_tanker_call, 0)
		
		
		--set(gear_blocks, 0)
		
		--print(get(GS), "  ", get(gear_blocks), "  ", get(deflection_mtr_1), "  ", get(deflection_mtr_2), "  ", get(deflection_mtr_3))
	end

	-- make block disappear
	if (math.abs(get(GS)) > 2 or get(deflection_mtr_1) < 0.001 or get(deflection_mtr_2) < 0.001 or get(deflection_mtr_3) < 0.001) and MASTER then -- 
		set(gear_blocks, 0)

	end	
    
	if math.abs(get(GS)) > 0.2 or get(deflection_mtr_1) < 0.001 or get(deflection_mtr_2) < 0.001 or get(deflection_mtr_3) < 0.001 or get(gear_blocks) > 0 and MASTER then
        deice_pos = 500
        deice_pos2 = 0
    end
    
    
	
	set(ladder_1, ladder_1_pos)
	set(ladder_2, ladder_2_pos)
	set(catering, catering_pos)
	set(deice, deice_pos)
	set(deice2, deice_pos2)
	set(fuel_tanker, fuel_tanker_pos)
	
	
	
	-- set failures for Pitot tubes if blocked
	if get(sensors_caps) == 1 then
		set(static_fail_L, 6)
		set(static_fail_R, 6)
		set(rel_pitot, 6)
		set(rel_pitot2, 6)
		set(alpha_fail, 6)
	else -- set custom failures into sim
		set(static_fail_L, get(static_fail_L) * 6)
		set(static_fail_R, get(static_fail_R) * 6)
		set(rel_pitot, get(pitot_fail1) * 6)
		set(rel_pitot2, get(pitot_fail2) * 6)
		set(alpha_fail, get(uap_fail) * 6)
	end
	
	
	-- hide repair panel if not on ground
	--if get(gear_blocks) == 0 then set(show_fail_panel, 0) end
	if math.abs(get(GS)) > 1 or get(deflection_mtr_1) < 0.001 or get(deflection_mtr_2) < 0.001 or get(deflection_mtr_3) < 0.001 then -- 
		failPanelShow = false
		set(show_fail_panel, 0)
	else
		failPanelShow = true
	
	end

end



-- ===== ladders at the front doors, anti-icing treatment, snow on the fuselage, engine covers =====
-- 2026-12-24: moved here from xtlua (T154.zzgnd_tech), same names, commands and behaviour
local GND = "tu154m/custom/t154gnd/"
local gnd_values = {
	-- stremya = small stepladder, ladd = long ladder, autoladd = the aircraft's own ladder; 1 = front door, 2 = second door
	stremya1 = globalPropertyf(GND .. "stremya1"), stremya1_call = globalPropertyf(GND .. "stremya1_call"),
	stremya2 = globalPropertyf(GND .. "stremya2"), stremya2_call = globalPropertyf(GND .. "stremya2_call"),
	ladd1 = globalPropertyf(GND .. "ladd1"), ladd1_call = globalPropertyf(GND .. "ladd1_call"),
	ladd2 = globalPropertyf(GND .. "ladd2"), ladd2_call = globalPropertyf(GND .. "ladd2_call"),
	autoladd = globalPropertyf(GND .. "autoladd"), autoladd_call = globalPropertyf(GND .. "autoladd_call"),
	trap1_lit = globalPropertyf(GND .. "trap1_lit"), trap2_lit = globalPropertyf(GND .. "trap2_lit"),
	-- anti-icing
	ai_fluid_timeout_set = globalPropertyf(GND .. "ai_fluid_timeout_set"),
	ai_fluid_type = globalPropertyf(GND .. "ai_fluid_type"), ai_fluid_type_was = globalPropertyf(GND .. "ai_fluid_type_was"),
	ai_time = globalPropertyf(GND .. "ai_time"), ai_to_min = globalPropertyf(GND .. "ai_to_min"), ai_to_high = globalPropertyf(GND .. "ai_to_high"),
	ai_started = globalPropertyf(GND .. "ai_started"),
	ai_started_h = globalPropertyf(GND .. "ai_started_h"), ai_started_m = globalPropertyf(GND .. "ai_started_m"),
	snow_fuse = globalPropertyf(GND .. "snow_fuse"),
	-- values of other files
	stairs1 = ladder_1, stairs2 = ladder_2, stairs1_call = ladder_1_call, stairs2_call = ladder_2_call,
	gear_blocks = gear_blocks, engine_caps = engine_caps, deice2 = deice2,
	hide_ru = hide_rus_objects, hide_en = hide_eng_objects,
	N2_1 = eng_rpm1, N2_2 = eng_rpm2, N2_3 = eng_rpm3,
	door1 = globalPropertyf("tu154b2/custom/anim/pax_door_1"), door2 = globalPropertyf("tu154b2/custom/anim/pax_door_2"),
	efb_popup6 = globalPropertyf("tu154m/custom/t154_efb/popup_6"), efb_popup7 = globalPropertyf("tu154m/custom/t154_efb/popup_7"),
	efb_page = globalPropertyf("tu154m/custom/t154_efb/page"),
	hide_mil = globalPropertyf("tu154m/custom/t154cfg/hide_mil"),
	hide_autoladder = globalPropertyf("tu154m/custom/t154cfg/hide_autoladder"), sd_mode = globalPropertyf("tu154m/custom/t154cfg/sd_mode"),
	speed = globalPropertyf("sim/flightmodel2/position/groundspeed"), on_ground = globalPropertyi("sim/flightmodel/failures/onground_all"),
	head_z = globalPropertyf("sim/graphics/view/pilots_head_z"),
	zulu_h = globalPropertyi("sim/cockpit2/clock_timer/zulu_time_hours"), zulu_m = globalPropertyi("sim/cockpit2/clock_timer/zulu_time_minutes"),
	snowing = globalPropertyf("sim/weather/aircraft/snow_on_aircraft_ratio"), oat = globalPropertyf("sim/cockpit2/temperature/outside_air_temp_degc"),
}
-- g.name reads the value, g.name = x writes it
local g = setmetatable({}, {
	__index = function(_, name) return get(gnd_values[name]) end,
	__newindex = function(_, name, value) set(gnd_values[name], value) end,
})

g.ladd1, g.ladd2 = 28, 28 -- far from the aircraft

-- calls. A new ladder comes only after the other ones at the same door are cancelled
local HEAD_Z_FRONT = -18.218784 -- further back than this = not in the cockpit
local will_change = false

local function gnd_command(name, description, pressed, released)
	sasl.registerCommandHandler(sasl.createCommand("t154gnd/" .. name, description), 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then pressed()
		elseif phase == SASL_COMMAND_END then released() end
		return 0
	end)
end

local function cancel(...)
	for _, name in ipairs({ ... }) do g[name] = 0 end
end

local function stepladders_away()
	cancel("stremya1_call", "stremya2_call", "stremya1", "stremya2")
end

gnd_command("call_stremyanka", "Call Stremyanka", function()
	if g.efb_popup6 > 0 then
		if g.stremya1_call < 1 then cancel("stairs1_call", "ladd1_call") will_change = true
		else g.stremya1_call = 0 end
	elseif g.efb_popup7 > 0 then
		if g.stremya2_call < 1 then cancel("stairs2_call", "ladd2_call", "autoladd_call") will_change = true
		else g.stremya2_call = 0 end
	elseif g.head_z > HEAD_Z_FRONT then
		if g.door1 > 0.8 then
			if g.stremya1_call < 1 then cancel("stairs1_call", "ladd1_call", "stremya2_call") will_change = true
			else stepladders_away() end
		end
		if g.door2 > 0.8 and g.door1 == 0 then
			if g.stremya2_call < 1 then cancel("stairs2_call", "ladd2_call", "stremya1_call", "autoladd_call") will_change = true
			else stepladders_away() end
		end
	end
end, function()
	if g.efb_popup6 > 0 then
		if g.stairs1_call + g.ladd1_call < 1 and will_change then g.stremya1_call = 1 will_change = false end
	elseif g.efb_popup7 > 0 then
		if g.stairs2_call + g.ladd2_call + g.autoladd_call < 1 and will_change then g.stremya2_call = 1 will_change = false end
	elseif g.head_z > HEAD_Z_FRONT then
		if g.stairs1_call + g.ladd1_call < 1 and will_change then
			if g.door1 < g.door2 then g.stremya2_call = 1 g.stremya2 = 20
			else g.stremya1_call = 1 g.stremya1 = 20 end
			will_change = false
		end
	end
end)

gnd_command("call_lestnica", "Call Lestnica", function()
	if g.efb_popup6 > 0 then
		if g.ladd1_call < 1 then cancel("stairs1_call", "stremya1_call", "autoladd_call") will_change = true
		else g.ladd1_call = 0 end
	end
	if g.efb_popup7 > 0 then
		if g.ladd2_call < 1 then cancel("stairs2_call", "stremya2_call", "autoladd_call") will_change = true
		else g.ladd2_call = 0 end
	end
end, function()
	if g.efb_popup6 > 0 and g.stairs1_call + g.stremya1_call < 1 and will_change then
		g.ladd1_call = 1 will_change = false
	end
	if g.efb_popup7 > 0 and g.stairs2_call + g.stremya2_call + g.autoladd_call < 1 and will_change then
		g.ladd2_call = 1 will_change = false
	end
end)

gnd_command("call_autolest", "Call Autolest", function()
	if g.efb_popup7 > 0 then
		if g.autoladd_call < 1 then cancel("stairs2_call", "stremya2_call", "ladd2_call") will_change = true
		else g.autoladd_call = 0 end
	end
end, function()
	if g.efb_popup7 > 0 and g.stairs2_call + g.stremya2_call + g.ladd2_call < 1 and will_change then
		g.autoladd_call = 1 will_change = false
	end
end)

-- fitting engine covers is cancelled while any engine turns; covers already on stay on
local engine_caps_was = -1
local function engine_covers()
	if g.engine_caps > 0 and engine_caps_was == 0 and (g.N2_1 > 5 or g.N2_2 > 5 or g.N2_3 > 5) then g.engine_caps = 0 end
	engine_caps_was = g.engine_caps
end

local function raise(name, limit, step)
	if g[name] < limit then g[name] = g[name] + step else g[name] = limit end
end
local function lower(name, step)
	if g[name] > 0 then g[name] = g[name] - step else g[name] = 0 end
end

-- stepladder or automatic ladder: 0 = away, 20 = at the door
local function door_ladder(name, door, ladd, stairs, free, passed)
	if g[door] > 0 and g.speed < 0.35 then
		if g[name .. "_call"] > 0 and g[door] > 0.9 and g[ladd] > 15 and math.abs(g[stairs]) > 25 and free then
			raise(name, 20, 3 * passed)
		else
			lower(name, 3 * passed)
		end
	else
		lower(name, 15 * passed)
		g[name .. "_call"] = 0
	end
end

-- long ladder: 28 = away, 0 = at the door; comes only with the chocks on and the passenger stairs away
local function long_ladder(name, stairs, passed)
	if g.gear_blocks > 0 and math.abs(g[stairs]) > 48 then
		if g[name .. "_call"] > 0 then lower(name, 2 * passed) else raise(name, 28, 2 * passed) end
	else
		raise(name, 28, 3 * passed)
		if g.gear_blocks < 1 then g[name .. "_call"] = 0 end
	end
end

local function ladders(passed)
	g.hide_en = g.hide_ru > 0 and 0 or 1 -- cockpit language

	g.trap1_lit = g.stairs1_call + g.ladd1_call + g.stremya1_call
	g.trap2_lit = g.stairs2_call + g.ladd2_call + g.stremya2_call + g.autoladd_call
	if g.stairs1_call > 0 then cancel("ladd1_call", "stremya1_call") end
	if g.stairs2_call > 0 then cancel("ladd2_call", "stremya2_call", "autoladd_call") end
	if g.hide_autoladder > 0 then cancel("autoladd_call", "autoladd") end
	g.sd_mode = 1 - g.hide_autoladder
	if g.door1 < 0.95 then g.stremya1 = 0 end
	if g.door2 < 0.95 then cancel("stremya2", "autoladd") end

	door_ladder("stremya1", "door1", "ladd1", "stairs1", true, passed)
	long_ladder("ladd1", "stairs1", passed)
	door_ladder("stremya2", "door2", "ladd2", "stairs2", g.autoladd == 0, passed)
	door_ladder("autoladd", "door2", "ladd2", "stairs2", g.stremya2 == 0, passed)
	long_ladder("ladd2", "stairs2", passed)
end

-- fluids by type: protection time (s), treatment time with and without snow (min), shown protection from-to (min), snow removal speed
local fluids = {
	[0] = { protect = 400, time = 3, snow_time = 1.5, from = 6, to = 10, clean = 0.005 },
	[1] = { protect = 1675, time = 3, snow_time = 7.5, from = 20, to = 45, clean = 0.002 },
	[2] = { protect = 670, time = 3, snow_time = 7.5, from = 10, to = 20, clean = 0.0025 },
	[3] = { protect = 2400, time = 3, snow_time = 7.5, from = 35, to = 75, clean = 0.0018 },
	[4] = { protect = 2400, time = 6, snow_time = 2, from = 35, to = 75, clean = 0.005 },
}
local fluid_timeout = 0

local function anti_icing(passed)
	local fluid = fluids[g.ai_fluid_type]
	if g.ai_started < 1 and fluid then
		fluid_timeout = fluid.protect * (1.65 - g.snowing)
		g.ai_time = (fluid.time + g.snow_fuse * fluid.snow_time) * 60 + 200 * (1 - g.hide_mil)
		g.ai_to_min = fluid.from
		g.ai_to_high = fluid.to
	end

	if g.gear_blocks < 1 and g.speed < 1 and g.on_ground > 0 then
		if g.ai_started > 0 then
			if g.ai_time > 0 then
				g.ai_time = g.ai_time - passed
				if g.ai_time > 5 and g.ai_fluid_timeout_set < 50 then g.ai_fluid_timeout_set = 50 end
			elseif g.snow_fuse >= 0.01 then
				g.ai_time = g.ai_time + 30 -- still snow on the fuselage: go on
			else
				g.ai_fluid_timeout_set = fluid_timeout
				g.ai_fluid_type_was = g.ai_fluid_type + 1
				g.ai_started_h = g.zulu_h
				g.ai_started_m = g.zulu_m
				g.ai_started = 0
			end
		end
	elseif g.ai_started > 0 then
		g.ai_started = 0
	elseif g.efb_page == 41 then
		g.efb_page = 4
	end

	if g.ai_fluid_timeout_set > 0 and g.on_ground > 0 then
		g.ai_fluid_timeout_set = g.ai_fluid_timeout_set - passed
	elseif g.on_ground < 1 then
		g.ai_fluid_timeout_set = 0
	end
	if g.speed > 100 and g.ai_fluid_type_was > 0 then g.ai_fluid_type_was = 0 end
end

local function snow_on_fuselage(passed)
	local snow = g.snow_fuse
	if g.speed < 4 and g.ai_fluid_timeout_set < 5 then
		if g.snowing > 0 and snow < 1 then g.snow_fuse = snow + 0.015 * g.snowing * passed end
	elseif g.speed > 30 then
		if snow > 0 then g.snow_fuse = snow - 0.0004 * g.speed * passed end
	elseif g.ai_started > 0 and g.deice2 > 1 then
		local fluid = fluids[g.ai_fluid_type]
		if snow > 0 and fluid then g.snow_fuse = snow - fluid.clean * passed end
	elseif g.oat > 1 then
		if snow > 0 then g.snow_fuse = snow - 0.0001 * g.oat * passed end
	end
end

-- runs after the flight model, when every other file has already set its values for this frame
if sasl.registerFlightLoop and sasl.scheduleFlightLoop then
	local AFTER_FLIGHT_MODEL = 1
	sasl.scheduleFlightLoop(sasl.registerFlightLoop(AFTER_FLIGHT_MODEL, function()
		local passed = get(frame_time)
		engine_covers()
		ladders(passed)
		anti_icing(passed)
		snow_on_fuselage(passed)
		return -1 -- every frame
	end), -1)
end

components = {

	
	-- background
	textureLit {
		position = {0, 0, size[1], size[2]},
		image = get(bg_img),
		visible = function()
			return get(hide_eng_objects) == 0
		end,
	},
	textureLit {
		position = {0, 0, size[1], size[2]},
		image = get(bg_img_rus),
		visible = function()
			return get(hide_eng_objects) == 1
		end,
	},
	
	
	------------------
	-- state lamps --
	------------------
	
	-- left window
	textureLit {
		position = {232, 787, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_1) == 0
		end,
	},
	
	-- pax door 1
	textureLit {
		position = {232, 744, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_5) == 0
		end,
	},	
	
	-- sensors caps
	textureLit {
		position = {232, 658, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(sensors_caps) == 0
		end,
	},	
	
	-- pax door 2
	textureLit {
		position = {232, 613, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_6) == 0
		end,
	},	
	
	-- gear blocks
	textureLit {
		position = {232, 392, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(gear_blocks) == 0
		end,
	},	
	
	-- engine covers
	textureLit {
		position = {232, 333, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(engine_caps) == 0
		end,
	},	
	
	-- right window
	textureLit {
		position = {396, 788, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_2) == 0
		end,
	},	
	
	-- GPU
	textureLit {
		position = {396, 720, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(gpu_present) == 0
		end,
	},		
	
	textureLit {
		position = {396, 720, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(gpu_present) == 1
		end,
	},

	
	-- cargo 1
	textureLit {
		position = {396, 665, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_3) == 0
		end,
	},

	-- kitchen door
	textureLit {
		position = {396, 619, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_7) == 0
		end,
	},

	--  cargo 2
	textureLit {
		position = {396, 392, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(slider_4) == 0
		end,
	},
	
	--  de-icing
	textureLit {
		position = {396, 288, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(deice_call) > 0
		end,
	},

	--  de-iced
	textureLit {
		position = {396, 288, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(ai_timeout) > 10 and get(deice_call) == 0
		end,
	},


	-- ladder 1
	textureLit {
		position = {232, 702, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(ladder_1_call) == 1
		end,
	},

	textureLit {
		position = {232, 702, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(ladder_1_call) == 0
		end,
	},

	-- ladder 2
	textureLit {
		position = {232, 571, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(ladder_2_call) == 1
		end,
	},

	textureLit {
		position = {232, 571, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(ladder_2_call) == 0
		end,
	},

	-- catering
	textureLit {
		position = {396, 576, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(catering_call) == 1
		end,
	},

	textureLit {
		position = {396, 576, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(catering_call) == 0
		end,
	},

	-- tanker
	textureLit {
		position = {396, 531, 22,22},
		image = get(yellow_lamp),
		visible = function()
			return get(fuel_tanker_call) == 1
		end,
	},

	textureLit {
		position = {396, 531, 22,22},
		image = get(green_lamp),
		visible = function()
			return get(fuel_tanker_call) == 0
		end,
	},




	
	
	
	---------------------
	-- clickables --
	---------------------
	
	
	-- change language
	clickable {
		position = {6, 824, 275, 45},
      
		onMouseDown = function() 
			set(hide_rus_objects, 1 - get(hide_rus_objects))
			set(hide_eng_objects, 1 - get(hide_rus_objects))
			set(save_state, 1)
			return true
		end,
	},		
	
	
	-- HIDE/SHOW YOKES
	clickable {
		position = {366, 824, 275, 45},
      
		onMouseDown = function() 
			set(slider_9, 1 - get(slider_9))
			return true
		end,
	},		
		

	--------------------------
	-- windows and doors --
	--------------------------
	
	
	-- left window
	clickable {
		position = {23, 782, 200, 35},
      
		onMouseDown = function() 
			set(slider_1, 1 - get(slider_1))
			return true
		end,
	},		
			
	-- pax door 1
	clickable {
		position = {23, 737, 200, 35},
      
		onMouseDown = function() 
			set(slider_5, 1 - get(slider_5))
			return true
		end,
	},	
	
	-- sensors caps
	clickable {
		position = {23, 650, 200, 35},
      
		onMouseDown = function() 
			if get(GS) <= 0.1 then set(sensors_caps, 1 - get(sensors_caps)) end
			return true
		end,
	},	
	
	-- pax door 2
	clickable {
		position = {23, 607, 200, 35},
      
		onMouseDown = function() 
			set(slider_6, 1 - get(slider_6))
			return true
		end,
	},		
	
	-- gear blocks
	clickable {
		position = {23, 385, 200, 35},
      
		onMouseDown = function() 
			if get(ismaster)~=1 then
				if get(gear_blocks) ~= 1 and get(GS) < 2 then 
					set(gear_blocks, 1) 
				else 
					set(gear_blocks, 0) 		
				end
			end
			return true
		end,
	},

	-- engine covers
	clickable {
		position = {23, 325, 200, 35},
      
		onMouseDown = function() 
			set(engine_caps, 1 - get(engine_caps))
			if get(eng_rpm1) > 5 or get(eng_rpm2) > 5 or get(eng_rpm3) > 5 then set(engine_caps, 0) end
			return true
		end,
	},

	-- right window
	clickable {
		position = {424, 782, 200, 35},
      
		onMouseDown = function() 
			set(slider_2, 1 - get(slider_2))
			return true
		end,
	},


	-- GPU
	clickable {
		position = {424, 715, 200, 35},
      
		onMouseDown = function() 
			set(gpu_present, 1 - get(gpu_present))
			return true
		end,
	},

	-- cargo 1
	clickable {
		position = {424, 660, 200, 35},
      
		onMouseDown = function() 
			set(slider_3, 1 - get(slider_3))
			return true
		end,
	},

	-- kitchen door
	clickable {
		position = {424, 613, 200, 35},
      
		onMouseDown = function() 
			set(slider_7, 1 - get(slider_7))
			return true
		end,
	},

	-- cargo 2
	clickable {
		position = {424, 386, 200, 35},
      
		onMouseDown = function() 
			set(slider_4, 1 - get(slider_4))
			return true
		end,
	},


	-----------------------------
	-- ground stuff --
	-----------------------------

	-- ladder 1
	clickable {
		position = {23, 695, 200, 35},
      
		onMouseDown = function() 
			set(ladder_1_call, 1 - get(ladder_1_call))
			return true
		end,
	},		

	-- ladder 2
	clickable {
		position = {23, 565, 200, 35},
      
		onMouseDown = function() 
			set(ladder_2_call, 1 - get(ladder_2_call))
			return true
		end,
	},	

	-- catering
	clickable {
		position = {424, 570, 200, 35},
      
		onMouseDown = function() 
			set(catering_call, 1 - get(catering_call))
			return true
		end,
	},	

	-- tanker
	clickable {
		position = {424, 526, 200, 35},
      
		onMouseDown = function() 
			set(fuel_tanker_call, 1 - get(fuel_tanker_call))
			return true
		end,
	},	
		-- deice
	clickable {
		position = {424, 280, 200, 35},
      
		onMouseDown = function()
			if get(deice_call)==0 and get(gear_blocks)==0 then
				set(deice_call,1)
				set(ai_type,1)
			end
			return true
		end,
	},	
	---------------------------
	-- service button --
	---------------------------
	clickable {
		position = {424, 230, 200, 35},
      
		onMouseDown = function() 
			if failPanelShow then 
				set(show_fail_panel, 1 - get(show_fail_panel))
			else
				set(show_fail_panel, 0)
			end
			
			return true
		end,
		
	},

	
	-- reset crew button
	clickable {
		position = {23, 230, 200, 35},
      
		onMouseDown = function() 
			if reset_click then
				set(reset_crew, 0)
			end
			
			if not reset_click then 
				set(reset_crew, 1)
				reset_click = true
			end
			
			return true
		end,
		onMouseUp = function()
			reset_click = false
			set(reset_crew, 0)
			return true
		end,
		
	},
	
	
	-- sounds volume  
	lever_hor{
       position = { 456, 125, 139, 29},
       value = sounds_volume,
       lever_img = get(lev_img),
       minimum = 0,
       maximum = 1000,
	   --addFunc = function() set(save_state, 1) return true end,
   },	

	clickable {
		position = {426, 125, 30, 29},
      
		onMouseDown = function() 
			local a = get(sounds_volume) - 100
			if a < 0 then a = 0 end
			set(sounds_volume, a)
			--set(save_state, 1)
			return true
		end,
	},

	clickable {
		position = {595, 125, 30, 29},
      
		onMouseDown = function() 
			local a = get(sounds_volume) + 100
			if a > 1000 then a = 1000 end
			set(sounds_volume, a)
			--set(save_state, 1)
			return true
		end,
	},	
	
	
	
	-- enable crew voices
	text_draw {
		position = {32, 200, 55, 60},
		text = function()
			if get(enable_crew_vo) == 1 then return "CREW VO ENABLED"
			else return	"CREW VO DISABLED" end
		end,
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},

	clickable {
		position = {23, 190, 200, 35},
      
		onMouseDown = function() 
			set(enable_crew_vo, 1 - get(enable_crew_vo))
			--set(save_state, 1)
			return true
		end,
	},



	-- Enable failures
	text_draw {
		position = {32, 158, 55, 60},
		text = function()
			if get(failures_enabled) == 0 then return "FAILURES OFF"
			elseif get(failures_enabled) == 1 then return "FAILURES LOW"
			elseif get(failures_enabled) == 2 then return "FAILURES MEDIUM"
			elseif get(failures_enabled) == 3 then return "FAILURES HIGH"
			end
			--if get(failures_enabled) == 1 then return "FAILURES ENABLED"
			--else return	"FAILURES DISABLED" end
		end,
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},

	clickable {
		position = {23, 148, 200, 35},
      
		onMouseDown = function() 
			local a = get(failures_enabled) + 1
			if a > 3 then a = 0 end
			set(failures_enabled, a)
			--set(save_state, 1)			
			return true
		end,
	},

    
    
    
	
	-- reset all axies
	text_draw {
		position = {32, 78, 55, 60},
		text = "NW uses YAW",
		-- font = text_font,
		color = {0,0,0,1},
		visible = function()
			return get(have_pedals) == 0
		end,
	},

	text_draw {
		position = {32, 78, 55, 60},
		text = "NW uses Tiller",
		-- font = text_font,
		color = {0,0,0,1},
		visible = function()
			return get(have_pedals) == 1
		end,
	},
    

--[[
	
	text_draw {
		position = {32, 50, 55, 60},
		text = "WARNING, HOLD FOR 5 SEC",
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},
	text_draw {
		position = {32, 30, 55, 60},
		text = "TO RESET ALL JOYSTICKS",
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},

--]]
	
	clickable {
		position = {23, 70, 200, 35},
      
		onMouseDown = function() 
			set(have_pedals, 1-get(have_pedals))
			--set(save_state, 1)
			return true
		end,
		onMouseUp = function() 
			--set(have_pedals, 0)
			--set(save_state, 1)
			return true
		end,
	},	
    
    
	
	-- walk
	text_draw {
		position = {32, 36, 55, 60},
		text = function()
			if get(enable_walk) == 1 then return "Walking ENABLED"
			else return	"Walking DISABLED" end
		end,
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},

	clickable {
		position = {23, 26, 200, 35},
      
		onMouseDown = function() 
			set(enable_walk, 1 - get(enable_walk))
			--set(save_state, 1)
			return true
		end,
	},

	-- Select GNS or KLN or RXP
	text_draw {
		position = {32, 120, 55, 60},
		text = function()
			return "KLN90 INSTALLED"
		end,
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},

	clickable {
		position = {23, 110, 200, 35},
      
		onMouseDown = function() 
			set(show_gns, 0) -- KLN only in both cockpits, GNS option removed entirely
			return true
		end,
	},	
	
	-- set starter torque
	
	text_draw {
		position = {507, 52, 55, 60},
		text = function()
			return math.floor(get(thro_spread)*10)/10
		end,
		-- font = text_font,
		color = {0,0,0,1},
		visible = true,
	},
	
	clickable {
		position = {426, 47, 30, 29},
      
		onMouseDown = function() 
			local a = get(thro_spread) 
			if a > 0 then a = a- 0.1 end
			set(thro_spread, a)
			--set(save_state, 1)
			return true
		end,
	},

	clickable {
		position = {595, 47, 30, 29},
      
		onMouseDown = function() 
			local a = get(thro_spread) 
			if a < 1 then a = a + 0.1 end
			set(thro_spread, a)
			--set(save_state, 1)
			return true
		end,
	},	
	
	-- clickable {
		-- position = {476, 12, 100, 29},
      
		-- onMouseDown = function() 
			-- set(starter_torq, 0.2)
			-- set(save_state, 1)
			-- return true
		-- end,
	-- },	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	--------------------------------

	-- close button
	clickable {
		position = {size[1] - 15, size[2] - 15, 15, 15 },
      
		onMouseDown = function() 
			set(show_ground_panel, 0)
			
			return true
		end,
	}, 


}