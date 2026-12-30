-- RSBN channel number screen (cockpit v1, M donor RSBN channel panel window), 2026-12-12 (user).
-- Own SASL avionicsDevice, bound to the 3D window quad in tu154_cockpit.obj via
-- ATTR_cockpit_device tu154b2/rsbn_display. Drawn as M's gen_LED RSBN_CHAN:
-- shown when RSBN power is on and the left 36 V bus is live, full brightness (M: rheostat 13 = 1).

rsbn_ch_ten_dr = globalPropertyi("tu154b2/custom/buttons/ovhd/rsbn_ch_ten")
rsbn_ch_one_dr = globalPropertyi("tu154b2/custom/buttons/ovhd/rsbn_ch_one")
rsbn_on_dr = globalPropertyi("tu154b2/custom/switchers/ovhd/rsbn_on")
rsbn_bus36_dr = globalPropertyf("tu154b2/custom/elec/bus36_volt_left")

local function rsbnPowered()
	return get(rsbn_on_dr) == 1 and get(rsbn_bus36_dr) > 1
end

local function rsbnChannel()
	return get(rsbn_ch_ten_dr) * 10 + get(rsbn_ch_one_dr)
end

rsbn_display = avionicsDevice {
	name = "RSBN Channel Display",
	id = "tu154b2/rsbn_display",
	size = {352, 130},          -- window quad 44.2 x 16.4 mm (2.7:1)
	screenClear = true,
	brightnessCallback = function() return 1 end,
	components = {
		rsbn_ch_text { channel = rsbnChannel, powered = rsbnPowered }
	}
}

-- 2026-12-28 (user): M donor green RSBN indicator, azimuth (top window) and distance (bottom window).
-- Cockpit v1 only, center panel, only with "Kontur + KLN" on the tablet. M: tu154.acf, GROUP RSBN.
-- Shown while the RSBN is switched on and has power; brightness = its own knob (rheostat 18, as in M).
local green_v1 = globalPropertyi("tu154b2/custom/b2/kontur_on")
local green_kontur = globalPropertyi("tu154m/custom/mfd/kontur")
local green_cc = globalPropertyf("tu154b2/custom/radio/rsbn_cc")
local green_distance = globalPropertyf("tu154b2/custom/rsbn/distance")
local green_azimuth = globalPropertyf("tu154b2/custom/rsbn/azimuth")
local green_test_azimuth = globalPropertyi("tu154b2/custom/buttons/ovhd/rsbn_control_azimuth")
local green_test_distance = globalPropertyi("tu154b2/custom/buttons/ovhd/rsbn_control_distance")
local green_knob = globalProperty("sim/cockpit2/switches/instrument_brightness_ratio[18]") -- YARK knob; one place of an array: globalProperty, not globalPropertyf
local green_time = globalPropertyf("sim/time/total_running_time_sec")

local function greenAzimuth()
	local a = get(green_azimuth)
	return a < 0 and a + 360 or a
end
local function greenDistance() return get(green_distance) end

-- "no signal" exactly as M (xtlua T154.rsbn, rsbn_reset): azimuth and distance not changed for 20 seconds,
-- or channel 0 without the test buttons; it ends when one of the two numbers changes
local no_signal, change_time, was_distance, was_azimuth, done_at = false, 0, 0, 0, -1
local function greenNoSignal()
	local now = get(green_time)
	if now == done_at then return no_signal end -- once per frame for both windows
	done_at = now
	local channel, distance, azimuth = rsbnChannel(), greenDistance(), greenAzimuth()
	if change_time < 1 and not no_signal and channel > 0 then
		change_time, was_distance, was_azimuth = now, distance, azimuth
	end
	if now - change_time > 20 then
		if was_distance == distance and was_azimuth == azimuth then no_signal = true end
		change_time = 0
	end
	if no_signal and channel > 0 and (was_distance ~= distance or was_azimuth ~= azimuth) then no_signal = false end
	if channel == 0 then
		no_signal = get(green_test_azimuth) < 1 and get(green_test_distance) < 1
	end
	return no_signal
end

local function greenPowered()
	return get(green_v1) == 1 and get(green_kontur) == 1 and get(rsbn_on_dr) == 1 and get(green_cc) > 0.01
end

-- the knob dims the drawn digits; 2026-12-28 (user): fully down = very dim but visible (M: dark)
local function greenBright()
	local b = tonumber(get(green_knob)) or 1
	b = b < 0 and 0 or b > 1 and 1 or b
	return 0.15 + 0.85 * b
end

local function greenScreen(name, id, value)
	return avionicsDevice {
		name = name,
		id = id,
		size = {336, 120},
		screenClear = true,
		brightnessCallback = function() return 1 end,
		components = {
			rsbn_ch_text { green = true, channel = value, powered = greenPowered, no_signal = greenNoSignal, bright = greenBright }
		}
	}
end
rsbn_azimuth_display = greenScreen("RSBN Azimuth Display", "tu154b2/rsbn_azimuth_display", greenAzimuth)
rsbn_distance_display = greenScreen("RSBN Distance Display", "tu154b2/rsbn_distance_display", greenDistance)
