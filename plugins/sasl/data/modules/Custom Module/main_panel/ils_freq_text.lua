-- Draws one ILS/NAV frequency readout, e.g. "108,45" (xxx,xx like the real Kurs-MP).
-- 2026-12-01: the screen shows no decimal point any more -- like the DME screens, the
-- real unit has a white comma painted on the glass: a 3D mesh in cockpit_front_panel_RUS.obj
-- (v2) / cockpit_front_panel_kontur_RUS.obj (v1), right after the DME comma. Here only the
-- digits and the red glow leaking past the painted comma's edges are drawn.
--
-- (until 2026-12-12) Font: digital7_space.fnt (Digital-7 Italic, wide-spaced bitmap version of the
-- M donor's digital7_it.fnt), already in Custom Module/. No extra files.
-- It is a fixed-width bitmap font: every digit, "-" and blank takes the same
-- step, and the "." tucks into the gap like a real 7-segment decimal point,
-- so the digits never move when the frequency changes.
-- Bitmap text has no size argument, so it is enlarged with a scale transform.
--
-- Optional faint unlit segments ("888.888") behind the digits, shown even when
-- unpowered. Lit digits are blank when unpowered, like the real unit.

defineProperty("freqHz", 0)
defineProperty("powered", true)
defineProperty("commaNight", 0)  -- night factor dataref for the painted comma (ils_display.lua)
defineProperty("bright", 1)    -- brightness knob 0..1 (ils_display.lua), same as the DME

-- 2026-12-12 (user): digits are the DME's red МСРП clock digits (red_digit_strip.png, already in
-- Custom Module, one row of 11 cells of 92 x 112 px), drawn in DIGIT_COLOR so the bright inner glow
-- of the segments is toned down (user's choice "1"). Same size and slots as the old font digits,
-- so the painted comma still sits in its gap.
local CELL_W, CELL_H = 92, 112
local digitImg = {}
for d = 0, 9 do digitImg[tostring(d)] = loadImage("red_digit_strip.png", d * CELL_W, 0, CELL_W, CELL_H) end
-- ink of a full "8" inside a cell (px from the cell's left / from its top): x 6..77, y 11..102
local CELL_INK_CX = (6 + 78) / 2
local CELL_INK_BOTTOM = CELL_H - 103   -- from the cell's bottom
local CELL_INK_H = 92

-- ===== Tuning (screen is 242 x 65 px, same shape as the cockpit surface) =====
-- (values picked in the Kurs-MP comma picker, 2026-12-01)
local FONT_SIZE = 73.5     -- 62 = the font's native size; bigger stretches it (softer)
local CENTER_X = 120.5     -- horizontal centre of the 5 digits "XXX,XX"
local CENTER_Y = 33.0      -- vertical centre of the digits
local DIGIT_GAP = -6.0     -- font px added to the normal 44 px step between digits (- = tighter)
local COMMA_GAP = 5.5      -- extra font px between digit 3 and digit 4 (where the comma sits)
local DIGIT_COLOR = {0.99, 0.24, 0.09, 1}
local BRIGHT_MIN = 0.50        -- lit-digit brightness at the knob's lowest stop (50% of full, same as DME)
local LIT_COLOR = {0.99, 0.24, 0.09, 1}   -- LIT_TINT x knob, set every frame
-- 2026-12-12 (user, segment picker): NAV unlit brightness 29%, unlit colour 13, lit brightness 90%, lit colour 62.
-- Applied as colour multipliers on the digit picture (fitted to the picker's look; no new picture).
local LIT_TINT = {1.0, 0.609, 0.676}   -- your picked lit colour, at full strength (red channel at 100%) so it stays readable in daylight
local UNLIT_TINT = {0.194, 0.328, 0.465}   -- picker colour, raised to the old ghosts' strength: darker disappears in X-Plane's lit layer
local UNLIT_SEGMENTS = true    -- faint "888 88" behind the digits
local UNLIT_LEVEL = 0.20       -- brightness of the unlit segments (0.22 = 22%).
                               -- Much lower disappears in X-Plane's lit layer.
-- ==========================================

-- The device is drawn with 2x the dots (484 x 130, set in ils_display.lua), the
-- same method that made the VHF2 screen sharp. Settings above are in
-- "242 x 65 screen" units and are converted to device dots here.
local RES = 2

-- digital7_space.fnt metrics (native pixels): every character steps 44 and its ink runs
-- from -1 to 26 inside that step; digits are 37 px tall.
-- Each digit is drawn on its own at a fixed pen position (so DIGIT_GAP works and nothing
-- ever moves): digits 1-3 at 0, STEP, 2*STEP; digits 4-5 at PEN2, PEN2 + STEP.
local STEP = 44 + DIGIT_GAP
local PEN2 = 3 * STEP + COMMA_GAP
local PENS = {0, STEP, 2 * STEP, PEN2, PEN2 + STEP}
local INK_CENTER = (-1 + PEN2 + STEP + 26) / 2   -- middle of the 5 digits' ink
local GLYPH_H = 37

local SCALE = FONT_SIZE / 62 * RES     -- native font pixels -> device dots
local FIELD_X = CENTER_X * RES - INK_CENTER * SCALE
-- drawBitmapText's origin sits at the bottom of the digits, so drop it by half
-- a digit height to put the digits' middle on CENTER_Y
local FIELD_Y = CENTER_Y * RES - GLYPH_H * SCALE / 2

-- one digit cell, scaled so its ink is as tall as the old font digits, ink centred on the old slot
local CELL_SCALE = GLYPH_H * SCALE / CELL_INK_H
local SQUEEZE_X = 0.90   -- 2026-12-12 (user): digits squeezed sideways to 90% of their width (less round)
local DRAW_W, DRAW_H = CELL_W * CELL_SCALE * SQUEEZE_X, CELL_H * CELL_SCALE
-- 2026-12-12 (user, NAV layout picker): digit width 90%, space between digits 29 px,
-- space around the comma 45 px, whole field centred on the screen (device dots, 484 wide).
-- The painted comma meshes in cockpit_front_panel_RUS.obj / cockpit_front_panel_kontur_RUS.obj
-- were moved to the new gap centre (NAV_COMMA_CENTRE) at the same time.
local NAV_GAP, NAV_COMMA_GAP = 29, 45
local INK_W = 72 * CELL_SCALE * SQUEEZE_X                 -- width of a full "8"
local FIELD_W = 5 * INK_W + 3 * NAV_GAP + NAV_COMMA_GAP
local FIELD_L = 484 / 2 - FIELD_W / 2
local DIGIT_CENTRE = {}
DIGIT_CENTRE[1] = FIELD_L + INK_W / 2
DIGIT_CENTRE[2] = DIGIT_CENTRE[1] + INK_W + NAV_GAP
DIGIT_CENTRE[3] = DIGIT_CENTRE[2] + INK_W + NAV_GAP
local NAV_COMMA_CENTRE = DIGIT_CENTRE[3] + INK_W / 2 + NAV_COMMA_GAP / 2
DIGIT_CENTRE[4] = NAV_COMMA_CENTRE + NAV_COMMA_GAP / 2 + INK_W / 2
DIGIT_CENTRE[5] = DIGIT_CENTRE[4] + INK_W + NAV_GAP
local function drawDigit(i, ch, color)
	local img = digitImg[ch]
	if not img then return end
	local cx = DIGIT_CENTRE[i]                          -- middle of the digit's ink (layout above)
	drawTexture(img, cx - CELL_INK_CX * CELL_SCALE * SQUEEZE_X, FIELD_Y - CELL_INK_BOTTOM * CELL_SCALE, DRAW_W, DRAW_H, color)
end

-- ===== Dark-cockpit fade for the unlit segments =====
-- The screen is drawn on X-Plane's light-emitting layer, so anything drawn there
-- glows at the same strength day and night. Real unlit segments only reflect
-- light, so their level here follows the sun: full UNLIT_LEVEL in daylight,
-- fading to UNLIT_NIGHT x UNLIT_LEVEL at night (0 = completely dark).
-- Same sun-angle dataref vhf2_display.lua already uses for its day/night dimming.
local UNLIT_NIGHT = 0.0        -- unlit level left at night (0.0 = gone, 1.0 = no fade)
local FADE_DARK_SUN = -6.0     -- sun pitch (deg) where it is fully dark (end of civil dusk)
local FADE_DAY_SUN = 10.0      -- sun pitch (deg) where the full daytime level is reached
local UNLIT_POWERED_NIGHT = 0.5  -- while the device is ON, ghosts never fade below this x their
                                 -- daytime level, so they stay faintly visible at night.
                                 -- At night the whole screen also runs at only 20% (NIGHT_BRIGHTNESS in
                                 -- the _display.lua file), so 0.5 here ends up very dim.
                                 -- 0.0 = hidden at night even when ON, 1.0 = full daytime level.
-- ====================================================
local sun_pitch_unlit = globalPropertyf("sim/graphics/scenery/sun_pitch_degrees")

-- 0..1 daylight factor with a soft S-curve so the fade has no visible "step"
local function unlitDaylight()
	local t = (get(sun_pitch_unlit) - FADE_DARK_SUN) / (FADE_DAY_SUN - FADE_DARK_SUN)
	if t <= 0 then t = 0 elseif t >= 1 then t = 1 end
	t = t * t * (3 - 2 * t)
	return UNLIT_NIGHT + (1 - UNLIT_NIGHT) * t
end


-- unlit colour = DIGIT_COLOR x UNLIT_LEVEL x (daylight, or the ON-at-night level), fully opaque
-- (one table reused every frame, so no new memory per frame)
local UNLIT_COLOR = {0, 0, 0, 1}
local UNLIT_MIN_VISIBLE = 0.02   -- below this, skip drawing the ghosts at all

local function updateUnlitColor(isPowered)
	-- daylight; while the device is ON, never below UNLIT_POWERED_NIGHT
	-- (cockpit lights do not change the ghosts)
	local light = unlitDaylight()
	if isPowered and UNLIT_POWERED_NIGHT > light then light = UNLIT_POWERED_NIGHT end
	UNLIT_COLOR[1] = UNLIT_TINT[1] * light   -- picker values (UNLIT_TINT), x daylight
	UNLIT_COLOR[2] = UNLIT_TINT[2] * light
	UNLIT_COLOR[3] = UNLIT_TINT[3] * light
	return math.max(UNLIT_TINT[1], UNLIT_TINT[2], UNLIT_TINT[3]) * light
end


-- ===== Backlit rim around the painted comma (same method as dme_dist_text.lua) =====
-- While the screen is on, its red light leaks past the painted comma's edges: drawn here,
-- on the screen BEHIND the 3D comma, as a soft red band around its outline only.
-- Filled under the paint exactly like dme_dist_text.lua, so the brightest band sits right
-- at the paint's edge.
local RIM_WIDTH = 3.3    -- how far the glow reaches past the comma's edge (screen px)
local RIM_LEVEL = 0.10   -- glow strength right at the edge (0..1), fades outward
local RIM_STEPS = 4      -- soft fade made of this many bands
-- comma shape/position: must match the 3D comma mesh (same numbers it was built from)
local COMMA_SIZE = 4.90  -- radius of the round head (screen px)
local COMMA_TAIL = 8.00  -- tail length below the head (screen px)
local COMMA_BOLD = 1.30  -- tail boldness (1 = thin tail)
local COMMA_X = 0.0      -- shift right(+)/left(-) from the middle of the gap
local COMMA_Y = 8.7      -- height of the head's centre above the digits' bottom line

local COMMA_CX = NAV_COMMA_CENTRE + COMMA_X * RES   -- centre of the gap (was 286.05 dots before 2026-12-12)
local COMMA_CY = FIELD_Y + COMMA_Y * RES

local function commaOutline(r, t, w)
	local function q(p0, c, p1, s)
		return (1-s)*(1-s)*p0[1] + 2*(1-s)*s*c[1] + s*s*p1[1],
		       (1-s)*(1-s)*p0[2] + 2*(1-s)*s*c[2] + s*s*p1[2]
	end
	local pts = {}
	local a1 = math.rad(math.min(290, 250 + (w - 1) * 40))
	for i = 0, 28 do local a = a1 * i / 28; pts[#pts+1] = {r * math.cos(a), r * math.sin(a)} end
	local tip = {-0.75*r, -(r + t)}
	local inS = pts[#pts]
	for i = 1, 8 do local x, y = q(inS, {(0.05 - (w - 1)*0.6)*r, -1.15*r}, tip, i/8); pts[#pts+1] = {x, y} end
	for i = 1, 11 do local x, y = q(tip, {1.05*r, -(r + 0.35*t)}, {r, 0}, i/12); pts[#pts+1] = {x, y} end
	return pts
end

local function triangulate(p)
	local idx = {}
	local area = 0
	for i = 1, #p do local a, b = p[i], p[i % #p + 1]; area = area + a[1]*b[2] - b[1]*a[2] end
	if area > 0 then for i = 1, #p do idx[i] = i end else for i = 1, #p do idx[i] = #p + 1 - i end end
	local function cross(a, b, c) return (b[1]-a[1])*(c[2]-a[2]) - (b[2]-a[2])*(c[1]-a[1]) end
	local tris, guard = {}, 0
	while #idx > 3 and guard < 2000 do
		guard = guard + 1
		for k = 1, #idx do
			local i0 = idx[(k - 2) % #idx + 1]; local i1 = idx[k]; local i2 = idx[k % #idx + 1]
			local a, b, c = p[i0], p[i1], p[i2]
			if cross(a, b, c) > 1e-9 then
				local ear = true
				for _, j in ipairs(idx) do
					if j ~= i0 and j ~= i1 and j ~= i2 then
						local q = p[j]
						if cross(a, b, q) >= 0 and cross(b, c, q) >= 0 and cross(c, a, q) >= 0 then ear = false; break end
					end
				end
				if ear then
					tris[#tris+1] = {a[1], a[2], b[1], b[2], c[1], c[2]}
					table.remove(idx, k)
					break
				end
			end
		end
	end
	local a, b, c = p[idx[1]], p[idx[2]], p[idx[3]]
	tris[#tris+1] = {a[1], a[2], b[1], b[2], c[1], c[2]}
	return tris
end

local RIM_PTS, RIM_TRIS = {}, {}
do
	local o = commaOutline(COMMA_SIZE * RES, COMMA_TAIL * RES, COMMA_BOLD)
	for i, v in ipairs(o) do RIM_PTS[i] = {COMMA_CX + v[1], COMMA_CY + v[2]} end
	RIM_TRIS = triangulate(RIM_PTS)
end

local function fillGrown(d, color)
	for _, t in ipairs(RIM_TRIS) do drawTriangle(t[1], t[2], t[3], t[4], t[5], t[6], color) end
	local n = #RIM_PTS
	for i = 1, n do
		local a, b = RIM_PTS[i], RIM_PTS[i % n + 1]
		local ex, ey = b[1] - a[1], b[2] - a[2]
		local l = math.sqrt(ex*ex + ey*ey)
		if l > 1e-6 then
			local nx, ny = -ey / l * d, ex / l * d
			drawTriangle(a[1]+nx, a[2]+ny, b[1]+nx, b[2]+ny, b[1]-nx, b[2]-ny, color)
			drawTriangle(a[1]+nx, a[2]+ny, b[1]-nx, b[2]-ny, a[1]-nx, a[2]-ny, color)
		end
		drawCircle(a[1], a[2], d, true, color)
	end
end

local RIM_BLACK = {0, 0, 0, 1}

-- ===== White comma in the dark =====
-- By day the white comma is the 3D paint on the glass. In the dark no cockpit light reaches it
-- (overhead, facing down), so here the screen draws it at the same spot and size, in the colour the DME comma has in the dark;
-- the paint mesh hides once COMMA_NIGHT passes 0.5 (ANIM_hide in the two panel objects).
-- Shown powered or not, like paint. Not changed by the ЯРК knob.
local COMMA_NIGHT_COLOR = {0.111, 0.107, 0.047}  -- night comma colour, matched to the DME comma's dark-olive paint
                                                 -- in the dark (screenshot: DME comma body ~RGB 38,31,19)
-- 2026-12-08: night comma and red glow only in (almost) full darkness (was from sun 2.0 deg, glow always):
-- they are hundreds of small drawing calls per frame, so this saves FPS. Same values in dme_dist_text.lua.
local COMMA_DAY_SUN = -4.0       -- sun pitch (deg): above this the paint shows, no screen comma, no glow
local COMMA_DARK_SUN = -6.0      -- sun pitch (deg): fully dark, full night comma and glow
local COMMA_WHITE = {0, 0, 0, 1}
local function commaNightFactor()
	local t = (get(sun_pitch_unlit) - COMMA_DARK_SUN) / (COMMA_DAY_SUN - COMMA_DARK_SUN)
	if t <= 0 then t = 0 elseif t >= 1 then t = 1 end
	t = t * t * (3 - 2 * t)
	return 1 - t
end
-- ===================================
local RIM_COLORS = {}
for s = 1, RIM_STEPS do RIM_COLORS[s] = {0, 0, 0, 1} end

local function drawRim(k)
	if RIM_LEVEL <= 0 or RIM_WIDTH <= 0 then return end
	local v = 0
	for s = RIM_STEPS, 1, -1 do
		local a = RIM_LEVEL * k * (RIM_STEPS - s + 1) / RIM_STEPS
		v = a + v * (1 - a)
		local c = RIM_COLORS[s]
		c[1] = DIGIT_COLOR[1] * v; c[2] = DIGIT_COLOR[2] * v; c[3] = DIGIT_COLOR[3] * v
		fillGrown(RIM_WIDTH * RES * s / RIM_STEPS, c)
	end
end
-- ==================================================

-- 2026-12-12 (user): the glow is drawn ONCE into a small picture (render target) the first
-- time it is needed; every frame after that it is one drawTexture call (was ~950 drawing
-- calls per comma per frame). Same shape and colours; brightness k scales the picture.
local RIM_PAD = RIM_WIDTH * RES + 2
local rimX0, rimY0, rimW, rimH
do
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, p in ipairs(RIM_PTS) do
		if p[1] < x0 then x0 = p[1] end
		if p[1] > x1 then x1 = p[1] end
		if p[2] < y0 then y0 = p[2] end
		if p[2] > y1 then y1 = p[2] end
	end
	rimX0 = math.floor(x0 - RIM_PAD); rimY0 = math.floor(y0 - RIM_PAD)
	rimW = math.ceil(x1 + RIM_PAD) - rimX0; rimH = math.ceil(y1 + RIM_PAD) - rimY0
end
local rimTex = nil
local RIM_TEX_COLOR = {1, 1, 1, 1}
-- made before the screen picture target is switched on (never one target inside another)
local function ensureRimTex()
	if rimTex or RIM_LEVEL <= 0 or RIM_WIDTH <= 0 then return end
	rimTex = sasl.gl.createRenderTarget(rimW, rimH)
	sasl.gl.setRenderTarget(rimTex, true)
	saveGraphicsContext()
	setTranslateTransform(-rimX0, -rimY0)
	drawRim(1)
	restoreGraphicsContext()
	sasl.gl.restoreRenderTarget()
end
local function drawRimTex(k)
	if RIM_LEVEL <= 0 or RIM_WIDTH <= 0 then return end
	ensureRimTex()
	RIM_TEX_COLOR[1] = k; RIM_TEX_COLOR[2] = k; RIM_TEX_COLOR[3] = k
	drawTexture(rimTex, rimX0, rimY0, rimW, rimH, RIM_TEX_COLOR)
end

local function formatFreq(hz)
	-- dataref is in 10 kHz units, e.g. 10845 = 108.45 MHz -> "10845" (5 digits, no point:
	-- the comma is painted on the glass)
	hz = math.floor(hz + 0.5)              -- guard against float noise like 10844.9999
	local mhz = math.floor(hz / 100)
	local khz_2digit = hz - mhz * 100
	-- %3d keeps the field exactly 5 characters even for an odd value like 0
	return string.format("%3d%02d", mhz, khz_2digit)
end

local function drawScreen(isPowered)
	drawRectangle(0, 0, size[1], size[2], 0, 0, 0, 1)  -- black background


	-- faint unlit segments first (always visible, powered or not)
	if UNLIT_SEGMENTS and updateUnlitColor(isPowered) > UNLIT_MIN_VISIBLE then
		for i = 1, 5 do drawDigit(i, "8", UNLIT_COLOR) end
	end

	-- white comma in the dark (paint hidden then), drawn powered or not
	local n = commaNightFactor()
	set(commaNight, n)

	-- no lit digits without power; only the unlit segments remain
	if isPowered then
		-- (the white night comma is drawn after this block, powered or not)
		-- brightness knob: scales the lit digits and the comma glow (same as the DME)
		local b = get(bright)
		if b == nil then b = 1 end
		if b < 0 then b = 0 elseif b > 1 then b = 1 end
		local k = BRIGHT_MIN + (1 - BRIGHT_MIN) * b
		LIT_COLOR[1] = LIT_TINT[1] * k   -- picker values (LIT_TINT) x knob
		LIT_COLOR[2] = LIT_TINT[2] * k
		LIT_COLOR[3] = LIT_TINT[3] * k

		-- red glow around the painted comma (behind the paint, before the digits)
		if n > 0.01 then drawRimTex(k * n) end

		local text = formatFreq(get(freqHz))
		for i = 1, 5 do
			local ch = text:sub(i, i)
			if ch ~= " " then drawDigit(i, ch, LIT_COLOR) end
		end
	end

	-- white comma in the dark, on top of the (black) comma area, same outline as the paint mesh
	-- (only while the paint is hidden: until then it would be drawn behind it, unseen)
	if n > 0.49 then
		COMMA_WHITE[1] = COMMA_NIGHT_COLOR[1] * n
		COMMA_WHITE[2] = COMMA_NIGHT_COLOR[2] * n
		COMMA_WHITE[3] = COMMA_NIGHT_COLOR[3] * n
		for _, tr in ipairs(RIM_TRIS) do drawTriangle(tr[1], tr[2], tr[3], tr[4], tr[5], tr[6], COMMA_WHITE) end
	end
end

-- ===== 2026-12-12 (user): screen picture kept between frames =====
-- The whole screen is drawn into its own picture only when something shown changes
-- (number, power, brightness knob, day/night level); every other frame it is 1 drawTexture.
local screenCache, lastKey = nil, nil
local CACHE_COLOR = {1, 1, 1, 1}
local function q(x) return math.floor((x or 0) * 500 + 0.5) end
local function showCached(key, isPowered)
	if screenCache and key == lastKey then
		drawTexture(screenCache, 0, 0, size[1], size[2], CACHE_COLOR)
		return
	end
	ensureRimTex()
	if not screenCache then screenCache = sasl.gl.createRenderTarget(size[1], size[2]) end
	sasl.gl.setRenderTarget(screenCache, true)
	drawScreen(isPowered)
	sasl.gl.restoreRenderTarget()
	lastKey = key
	drawTexture(screenCache, 0, 0, size[1], size[2], CACHE_COLOR)
end

function draw()
	local isPowered
	if type(get(powered)) == "function" then
		isPowered = get(powered)()
	else
		isPowered = get(powered)
	end
	local n = commaNightFactor()
	set(commaNight, n)   -- every frame: the painted comma meshes follow it
	local u = UNLIT_SEGMENTS and updateUnlitColor(isPowered) or 0
	local key
	if isPowered then
		key = string.format("P%s|%d|%d|%d", formatFreq(get(freqHz)), q(get(bright) or 1), q(n), q(u))
	else
		key = string.format("O|%d|%d", q(n), q(u))
	end
	showCached(key, isPowered)
end
