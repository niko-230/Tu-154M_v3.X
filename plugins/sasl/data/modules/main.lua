print("This is the Tu154B-2 for XP12")
size = { 4096, 4096 }
print("Lua version is", _VERSION)

-- 2026-12-23: the values made by xtlua were renamed from sim/custom/... to tu154m/custom/...
-- (SASL cannot create names that start with sim/). Files that still ask for the old name
-- (also the compiled ones) are given the new name here. Must stay above everything else.
for _, finder in ipairs({ "globalProperty", "globalPropertyd", "globalPropertyf", "globalPropertyi", "globalPropertys",
	"globalPropertyia", "globalPropertyiae", "globalPropertyfa", "globalPropertyfae" }) do
	local original = _G[finder]
	_G[finder] = function(name, ...)
		if type(name) == "string" and string.sub(name, 1, 11) == "sim/custom/" then
			name = "tu154m/custom/" .. string.sub(name, 12)
		end
		-- 2026-12-23: tu154m/custom/kontur/... renamed to tu154m/custom/mfd/... (the СРПБЗ values kontur/srpbz... keep their names)
		if type(name) == "string" and string.sub(name, 1, 21) == "tu154m/custom/kontur/" and string.sub(name, 22, 26) ~= "srpbz" then
			name = "tu154m/custom/mfd/" .. string.sub(name, 22)
		end
		return original(name, ...)
	end
end

if jit and jit.os ~= "Windows" then
	jit.off()
	jit.flush()
	print("LuaJIT disabled")
end


sasl.options.set3DRendering(true)
sasl.options.setAircraftPanelRendering(true)
sasl.options.setInteractivity(true)
sasl.options.setRenderingMode2D(SASL_RENDER_2D_MULTIPASS)
sasl.options.setUpdateDrawingReady (true)
addSearchPath(moduleDirectory .. "/Custom Module/KLN90/")
addSearchPath(moduleDirectory .. "/Custom Module/Custom Sounds")
addSearchPath(moduleDirectory .. "/Custom Module/gui")
addSearchPath(moduleDirectory .. "/Custom Module")
addSearchPath(moduleDirectory .. "/Custom Module/main_panel")
addSearchPath(moduleDirectory .. "/Custom Module/main_panel/taws")
addSearchPath(moduleDirectory .. "/Custom Module/uns_fms")
-- UNS screen switch (1 = new UNS screen + UNS 2D panel, 0 = original X-Plane CDU screen).
-- Created this early because tu154_cockpit.obj uses it to swap the screens.
createGlobalPropertyi("tu154b2/custom/uns/face", 1)
nd_display = sasl.gl.createRenderTarget ( 500 , 400 )

--include("dataref_creator_4.lua")

sasl.gl.setRenderTextPixelAligned(true )

-- 3D panel issue workaround
fixedPanelWidth = 4096
fixedPanelHeight = 4096

math.randomseed(os.time()) -- randomise random :)

xplane_version = globalProperty("sim/version/xplane_internal_version")

-- global functions
function interpolate(tbl, value)
	local lastActual = 0
	local lastReference = 0
	for _k, v in pairs(tbl) do
		if value == v[1] then
			return v[2]
		end
		if value < v[1] then
			local a = value - lastActual
			local m = v[2] - lastReference
			return lastReference + a / (v[1] - lastActual) * m
		end
		lastActual = v[1]
		lastReference = v[2]
	end
	return value - lastActual + lastReference
end

-- return the sign of given number as +1 or -1
function sign(x)
	if x >= 0 then return 1 else return -1 end
end

-- return the integer 0 or 1 by give boolean
function bool2int(var)
	if var then
		return 1
	else
		return 0
	end
end

function line(x, x1, y1, x2, y2) -- returns Y on the line with two points by given X
	-- (x - x1)/(x2 - x1) = (y - y1)/(y2 - y1) -- line function

	if x2 - x1 ~= 0 then
		return (x - x1) * (y2 - y1) / (x2 - x1) + y1
	else
		return 0
	end
end

-- returns true if current beacon is ILS
function isILS(freq)
	if (10810 > freq) or (11195 < freq) then
		return false
	end
	local v, f = math.modf(freq / 100)
	v = math.floor(f * 10 + 0.001)
	return 1 == (v % 2)
end

--[[
test_panel = subpanel {
	position = { 50, 50, 1000, 500 };
	noBackground = true;
	noClose = true;
	resizeProportional = true;
	savePosition = true;
	name = "test_panel";	
	components = {
		rectangle {
			position = { 0, 0, 1000, 500 },
			color = {1,1,1,1};
		};
		
		afl_ch {
			position = { 0, 0, 1000, 500 },
		},
		
		
	};
}

test_panel.visible = true
--]]
-- absu_data={}
-- elec_data={}
-- engines_data={}
-- failures_data={}
-- kskv_data={}
tcas_data_tbl={}
sys_data_tbl={}
components = {

-- internal logic

	
	--creator_script {}, -- script for converting custom DataRef file to creator code.
	dataref_creator_1 {}, -- main datarefs. controls and indicatios
	dataref_creator_2 {}, -- internal datarefs
	dataref_creator_3 {}, -- failures datarefs
	
	save_state {}, -- safe current state
	tablet {}, -- the tablet (EFB)
	
	time_logic {},
	flap_aero {},
	transsonic {},
	uns_logic {}, -- UNS (CDU739) power/gps_power logic
	
	-- KLN90 {
			-- --position = { 0, 0, 2048, 2048 } 
			-- position = { 1018, 506, 1029, 329 }  
	-- },	

	-- gauges and systems
	main_panel { -- panel for simulated 2D gauges
		position = {0, 0, 2048, 2048},
	}, 
	overhead {},
	animation {},
	electric_system{},
	lights_system{},
	apu_system {},
	engines_system {},
	fuel_system {},
	hydro_system {},
	kskv {},
	start_system {},
	controls {},
	fire_system {},
	antiice{},
	msrp {},
	brake_system {},
	sounds {},
	panels_2d {},
	walk {}, -- walking in and around the plane
	--camera_shake {},


}

-- dme_display.lua reads custom datarefs (nav_1/2_mile_km) created by
-- dataref_creator_1 above, so it must load after the components table
-- has been built, not before.
include("dme_display.lua")

-- ils_display.lua now also reads custom datarefs (curs_np_on_1/2, bus36/115_volt)
-- created by dataref_creator_1, so it must load after the components table too.
include("ils_display.lua")

-- vhf2_display.lua reads tu154b2/custom/switchers/ovhd/vhf_2_on and
-- tu154b2/custom/elec/bus27_volt_right, both created by dataref_creator_1,
-- so it must also load after the components table.
include("vhf2_display.lua")

-- RSBN channel number screen (cockpit v1, M donor RSBN panel), same method as VHF2 (2026-12-12, user).
-- Reads tu154b2/custom/radio/rsbn_cc and the rsbn_ch_ten/one settings, so it loads after the components table too.
include("rsbn_display.lua")

-- UNS screen (cockpit v1): 3D screen device, UNS 2D panel and Aircraft > UNS menu.
-- Reads tu154b2/custom/uns1_on (dataref_creator_1), so it loads after the components table too.
include("uns_display.lua")
