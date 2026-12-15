function deferred_dataref(name,type,notifier)
	print("Deffered dataref: "..name)
	dref=XLuaCreateDataRef(name, type,"yes",notifier)
	return wrap_dref_any(dref,type) 
end

simDR_36v = find_dataref("tu154b2/custom/elec/bus36_volt_left")
weather_sys = find_dataref("sim/custom/kontur/weather_sys")
weather_lit = find_dataref("sim/custom/kontur/weather_lit")
simDR_sw_sound = find_dataref("tu154b2/custom/lights/tech_light_set")
ubs_pow_l = find_dataref("sim/custom/ubs/left_power")
ubs_pow_r = find_dataref("sim/custom/ubs/right_power")

nodata = deferred_dataref("sim/custom/kontur/nodata", "number")
nodata_r = deferred_dataref("sim/custom/kontur/nodata_r", "number")


function ubs_ovhd_onoff_l_CMDhandler(phase, duration)
     if phase == 0 then
        if ubs_pow_l > 0 then
                ubs_pow_l = 0
        else
                ubs_pow_l = 1
        end  
        if simDR_sw_sound > -1 then
            simDR_sw_sound = -1
        else
            simDR_sw_sound = 0
        end
    end    	
end

function ubs_ovhd_onoff_r_CMDhandler(phase, duration)
     if phase == 0 then
        if ubs_pow_r > 0 then
                ubs_pow_r = 0
        else
                ubs_pow_r = 1
        end  
        if simDR_sw_sound > -1 then
            simDR_sw_sound = -1
        else
            simDR_sw_sound = 0
        end
    end    	
end	


UBS_L_ON_func	= create_command("ubs/ovhd_onoff_l", "UBS L OVHD ONOFF", ubs_ovhd_onoff_l_CMDhandler)
UBS_R_ON_func	= create_command("ubs/ovhd_onoff_r", "UBS R OVHD ONOFF", ubs_ovhd_onoff_r_CMDhandler)


-- 2026-12-08: the Kontur "no data" codes (nodata / nodata_r) are no longer worked out, no screen shows them;
-- the two datarefs stay for smartcopilot.cfg. WX panel lighting (both cockpits) stays:
function after_physics()
    if weather_sys == 1 and simDR_36v > 0 then
        weather_lit = 1
    else
        weather_lit = 0
    end
end
