-- RSBN channel number, cockpit v1 (M donor RSBN channel panel window). 2026-12-12 (user)
-- Same digits as M: M's red LED digits (M cockpit_3d/generic/RSBN/reds-4.png, first row, unchanged)
-- in rsbn_reds.png (Custom Module), 4 digits with leading zeros (M gen_LED: DIGITS 4, DECIMALS 0),
-- ink 65% of the window height (user), centred. Nothing lit when the RSBN is off.
-- Unlit segments: a faint "8888" drawn from the same digit picture, exactly like the DME
-- display (dme_dist_text.lua): same level, same daylight fade.

defineProperty("channel", function() return 0 end)
defineProperty("powered", function() return false end)
defineProperty("green", false) -- 2026-12-28 (user): true = a window of M's green azimuth / distance indicator
defineProperty("no_signal", function() return false end)
defineProperty("bright", 1) -- green digits: brightness knob, 0..1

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

-- ===== M's green azimuth / distance indicator (2026-12-28, user) =====
-- M's own pictures and sizes: cockpit_3d/generic/RSBN/greens-4.png (digits), zero-1.png (four marks = no signal).
-- 3 digits, point, 1 digit; no leading zeros, as in M. The lean of the digits (M: 3 pixels, about 5 degrees) is in the 3D window.
local GREEN = "cockpit_3d/generic/RSBN/"
local G_K = 4                      -- screen pixels per M pixel (screen 84 x 30 M pixels)
local G_W = 66.33 / 79             -- M's digits are drawn 12.67 pixels narrower (acf CORNERS: left edge 0 / +3, right edge -12.67 / -9.67)
local G_LEFT = 11.9                -- left edge of the number on the screen, M pixels: full number centred in the window opening, 2026-12-28 (user); M: 4
local G_CELL, G_POINT = 18.75, 4
-- place of each digit in the picture: first column, width
local G_CUT = { [0] = {0, 17}, {30, 5}, {36, 18}, {57, 16}, {74, 18}, {93, 18}, {112, 18}, {133, 16}, {150, 18}, {169, 18} }
local greenDigit, greenPoint, greenZero
local function greenPictures() -- loaded when first shown
	local folder = sasl.getAircraftPath() .. "/" .. GREEN
	greenDigit = {}
	for d = 0, 9 do greenDigit[d] = loadImage(folder .. "greens-4.png", G_CUT[d][1], 170, G_CUT[d][2], 33) end
	greenPoint = loadImage(folder .. "greens-4.png", 187, 170, 4, 33)
	greenZero = {}
	for i = 0, 4 do greenZero[i] = loadImage(folder .. "zero-1.png", 0, 8 - i * 2, 75, 2) end -- 5 strips, top to bottom (SASL counts picture rows from the bottom)
end
local G_WHITE = {1, 1, 1, 1}

local function greenPart(img, u, w)
	drawTexture(img, (G_LEFT + u * G_W) * G_K, (15 - 14.5) * G_K, w * G_W * G_K, 33 * G_K, G_WHITE)
end

local function drawGreen()
	if not getv(powered) then return end
	local b = getv(bright) or 1
	if b <= 0 then return end
	G_WHITE[1], G_WHITE[2], G_WHITE[3] = b, b, b
	if not greenDigit then greenPictures() end
	if getv(no_signal) then
		-- M: 73 pixels wide, lean 2 pixels in 10 (more than the digits): the rest of the lean is made with 5 strips
		for i = 0, 4 do
			local up = 4 - 2 * i -- middle of the strip above the middle of the marks
			drawTexture(greenZero[i], (7.5 + up * 0.111) * G_K, (15 + up - 1) * G_K, 73 * G_K, 2 * G_K, G_WHITE)
		end
		return
	end
	local value = getv(channel) or 0
	if value ~= value or value < 0 then value = 0 elseif value > 999.9 then value = 999.9 end
	local s = string.format("%5.1f", value)
	for i = 1, 5 do
		local u = i <= 4 and (i - 1) * G_CELL or 3 * G_CELL + G_POINT
		local d = tonumber(s:sub(i, i))
		if i == 4 then greenPart(greenPoint, u, 4)
		elseif d then greenPart(greenDigit[d], u + G_CUT[d][1] - d * G_CELL, G_CUT[d][2]) end
	end
end

function draw()
	if get(green) then drawGreen() return end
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
