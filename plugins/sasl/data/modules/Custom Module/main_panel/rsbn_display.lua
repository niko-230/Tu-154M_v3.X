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
