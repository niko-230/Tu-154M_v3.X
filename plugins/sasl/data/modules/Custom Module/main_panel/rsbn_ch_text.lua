-- RSBN channel number, cockpit v1 (M donor RSBN channel panel window). 2026-12-12 (user)
-- Same digits as M: M's red LED digits (M cockpit_3d/generic/RSBN/reds-4.png, first row, unchanged)
-- in rsbn_reds.png (Custom Module), 4 digits with leading zeros (M gen_LED: DIGITS 4, DECIMALS 0),
-- ink 65% of the window height (user), centred. Nothing lit when the RSBN is off.
-- Unlit segments: a faint "8888" drawn from the same digit picture, exactly like the DME
-- display (dme_dist_text.lua): same level, same daylight fade.

defineProperty("channel", function() return 0 end)
defineProperty("powered", function() return false end)

local SCREEN_W, SCREEN_H = 352, 130

-- M red digits: one cell = 32 x 49 px; a full digit's ink is 36 px tall, centred at (15, 22.5) from the cell's bottom-left
local CELL_W, CELL_H = 32, 49
local INK_H, INK_CX, INK_CY = 36, 15, 22.5
local digitImg = {}
for d = 0, 9 do digitImg[d] = loadImage("rsbn_reds.png", d * CELL_W, 0, CELL_W, CELL_H) end

-- digit size picked by user: ink height 65% of the window height; 4 cells side by side
-- at the digit picture's own spacing (M gen_LED), the whole field centred in the window
local DIGITS = 4
local SCALE = 130 * 0.65 / INK_H
local DRAW_W, DRAW_H = CELL_W * SCALE, CELL_H * SCALE
local FIELD_X = (352 - DIGITS * DRAW_W) / 2
local CENTRES = {}
for i = 1, DIGITS do CENTRES[i] = FIELD_X + (i - 1) * DRAW_W + INK_CX * SCALE end
local CENTRE_Y = 65
-- 2026-12-12 (user, segment picker): RSBN unlit brightness 27%, unlit colour 15, lit brightness 100%, lit colour 88, inner glow 49. Applied as colour multipliers on the digit picture
-- (fitted to the picker's look; no new picture).
local WHITE = {1.0, 1.348, 0.0, 1}   -- your picked lit colour, at full strength (red channel at 100%) so it stays readable in daylight
local UNLIT_TINT = {0.202, 1.0, 0.0}   -- picker colour, raised to the old ghosts' strength: darker disappears in X-Plane's lit layer

-- unlit segments: same values as dme_dist_text.lua
local UNLIT_LEVEL = 0.20
local UNLIT_NIGHT = 0.0
local FADE_DARK_SUN, FADE_DAY_SUN = -6.0, 10.0
local UNLIT_POWERED_NIGHT = 0.41
local sun_pitch = globalPropertyf("sim/graphics/scenery/sun_pitch_degrees")
local UNLIT_COLOR = {0, 0, 0, 1}

local function getv(p)
	local v = get(p)
	if type(v) == "function" then v = v() end
	return v
end

local function drawDigit(i, d, color)
	drawTexture(digitImg[d], CENTRES[i] - INK_CX * SCALE, CENTRE_Y - INK_CY * SCALE, DRAW_W, DRAW_H, color)
end

function draw()
	local isPowered = getv(powered)
	local t = (get(sun_pitch) - FADE_DARK_SUN) / (FADE_DAY_SUN - FADE_DARK_SUN)
	if t <= 0 then t = 0 elseif t >= 1 then t = 1 end
	t = t * t * (3 - 2 * t)
	local light = UNLIT_NIGHT + (1 - UNLIT_NIGHT) * t
	if isPowered and UNLIT_POWERED_NIGHT > light then light = UNLIT_POWERED_NIGHT end
	local k = math.max(UNLIT_TINT[1], UNLIT_TINT[2]) * light
	if k > 0.02 then
		UNLIT_COLOR[1], UNLIT_COLOR[2], UNLIT_COLOR[3] = UNLIT_TINT[1] * light, UNLIT_TINT[2] * light, UNLIT_TINT[3] * light
		for i = 1, DIGITS do drawDigit(i, 8, UNLIT_COLOR) end
	end
	if not isPowered then return end
	local ch = math.floor((getv(channel) or 0) + 0.5)
	if ch < 0 then ch = 0 end
	local s = string.format("%0" .. DIGITS .. "d", ch)
	s = s:sub(-DIGITS)
	for i = 1, DIGITS do drawDigit(i, tonumber(s:sub(i, i)), WHITE) end
end
