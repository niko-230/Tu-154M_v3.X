-- ILS/NAV frequency displays for the two NAV screens.
-- LEFT screen  = NAV1
-- RIGHT screen = NAV2
-- Power follows the same Kurs-MP N1/N2 switches as the distance displays
-- (curs_np_on_1/2 + both buses), since both screens belong to the same unit.
--
-- Device size 484 x 130 (= 242 x 65 with 2x the dots, same method as the VHF2
-- screen's 440 x 130) matches the real shape of the screen surfaces in
-- tu154_cockpit.obj (about 3.7 : 1). The old 310 x 65 (4.8 : 1) got squeezed
-- ~22% narrower in the sim.

nav1_freq_hz = globalPropertyf("sim/cockpit2/radios/actuators/nav1_frequency_hz")
nav2_freq_hz = globalPropertyf("sim/cockpit2/radios/actuators/nav2_frequency_hz")

-- Power switches: SD-67 1 / SD-67 2 on the overhead (files call them sd75_1_on / sd75_2_on).
-- The Kurs-MP 1/2 switches keep all their other functions (Kurs-MP needles, ABSU, SP-50 lamps).
sd67_on_1 = globalPropertyi("tu154b2/custom/switchers/ovhd/sd75_1_on")
sd67_on_2 = globalPropertyi("tu154b2/custom/switchers/ovhd/sd75_2_on")
bus36_volt = globalPropertyf("tu154b2/custom/elec/bus36_volt_pts250_2")
bus115_volt = globalPropertyf("tu154b2/custom/elec/bus115_1_volt")

-- Screen brightness follows the sun, same method and dusk curve as VHF2
-- (vhf2_display.lua). Full brightness in daylight keeps today's daytime look;
-- dimmed at night so the red digits no longer blow out / bloom in the dark.
sun_pitch = globalPropertyf("sim/graphics/scenery/sun_pitch_degrees")

local NIGHT_BRIGHTNESS = 0.20  -- screen brightness at night (same as VHF2)
local DAY_BRIGHTNESS = 1.0     -- screen brightness in daylight (unchanged from before)
local TWILIGHT_START = -6.0    -- sun pitch (deg) where it is fully night
local TWILIGHT_END = 15.0      -- sun pitch (deg) where full daylight brightness is reached

local function fullBrightness()
	local pitch = get(sun_pitch)
	if pitch <= TWILIGHT_START then
		return NIGHT_BRIGHTNESS
	elseif pitch >= TWILIGHT_END then
		return DAY_BRIGHTNESS
	else
		local t = (pitch - TWILIGHT_START) / (TWILIGHT_END - TWILIGHT_START)
		return NIGHT_BRIGHTNESS + t * (DAY_BRIGHTNESS - NIGHT_BRIGHTNESS)
	end
end

-- Screen brightness knobs (the small knob on the left shaft of each Kurs-MP unit):
-- 0..1, 1 = full. Same as the DME knobs (dme_display.lua): driven by click zones in
-- tu154_cockpit.obj, knobs animated in cockpit_1_RUS.obj. Dims the lit digits and the
-- comma glow (ils_freq_text.lua); the faint unlit segments keep following daylight.
ils_bright_l = createGlobalPropertyf("tu154b2/custom/lights/ils_bright_l", 1.0)
ils_bright_r = createGlobalPropertyf("tu154b2/custom/lights/ils_bright_r", 1.0)

-- Night factor for the painted comma (0 = day, 1 = dark), written by ils_freq_text.lua.
-- The painted comma mesh in cockpit_front_panel_RUS.obj / cockpit_front_panel_kontur_RUS.obj
-- hides above 0.5; in the dark the screen draws a soft white comma at the same spot instead
-- (no cockpit flood light reaches the overhead, so the paint went almost black at night).
ils_comma_night = createGlobalPropertyf("tu154b2/custom/lights/ils_comma_night", 0.0)

-- 2026-12-18 (user): the Kurs-MP face lit textures follow SD-75 1 / SD-75 2 power too (same check as the
-- screens): 1 = powered. Used by ATTR_light_level in cockpit_front_panel_RUS.obj / cockpit_front_panel_kontur_RUS.obj.
kursmp_face_1 = createGlobalPropertyf("tu154b2/custom/lights/kursmp_face_1", 0)
kursmp_face_2 = createGlobalPropertyf("tu154b2/custom/lights/kursmp_face_2", 0)

-- 2026-12-30 (user): the faces glow only when powered and the sun is low, same rule as the KLN (main_panel.lua):
-- starts at 6 deg of sun height, full at 3 deg and below. The digits are not affected.
local function dusk()
	return math.max(0, math.min(1, (6 - get(sun_pitch)) / 3))
end

local function powered_1()
	local p = get(sd67_on_1) == 1 and get(bus36_volt) > 30 and get(bus115_volt) > 100
	set(kursmp_face_1, p and dusk() or 0)
	return p
end

local function powered_2()
	local p = get(sd67_on_2) == 1 and get(bus36_volt) > 30 and get(bus115_volt) > 100
	set(kursmp_face_2, p and dusk() or 0)
	return p
end

-- RIGHT screen = NAV2
ils_display_r = avionicsDevice {
	name = "ILS Freq Display R",
	id = "tu154b2/ils_display_r",
	size = {484, 130},
	screenClear = true,
	brightnessCallback = fullBrightness,
	components = {
		ils_freq_text { freqHz = nav2_freq_hz, powered = powered_2, bright = ils_bright_r, commaNight = ils_comma_night }
	}
}

-- LEFT screen = NAV1
ils_display_l = avionicsDevice {
	name = "ILS Freq Display L",
	id = "tu154b2/ils_display_l",
	size = {484, 130},
	screenClear = true,
	brightnessCallback = fullBrightness,
	components = {
		ils_freq_text { freqHz = nav1_freq_hz, powered = powered_1, bright = ils_bright_l, commaNight = ils_comma_night }
	}
}
