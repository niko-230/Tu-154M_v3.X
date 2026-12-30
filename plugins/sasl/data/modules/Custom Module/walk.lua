-- Walking through the plane and around it, and moving the view to a crew seat.
-- 2026-12-24: moved here from xtlua (T154.zwalk, both parts), same values and behaviour
-- (the old content of this file, a separate WalkAround add-on, was not used by the plane).
-- Switched on with "Walking" in the ground service panel or on the tablet.

defineProperty("frame_time", globalPropertyf("tu154b2/custom/time/frame_time")) -- 0 in pause

local CAMERA = "tu154m/custom/t154_camera/"
local enable_walk = globalPropertyf(CAMERA .. "enable_walk") -- 1 = walking is allowed
local walk = globalPropertyf(CAMERA .. "walk")               -- 1 = walking now
local walk_spd = globalPropertyf(CAMERA .. "walk_spd")       -- 1 = a walking key is held
local in_plane = globalPropertyf(CAMERA .. "in_plane")       -- 1 = in the plane or on its stairs, 0 = on the ground

local head_x = globalPropertyf("sim/graphics/view/pilots_head_x")
local head_y = globalPropertyf("sim/graphics/view/pilots_head_y")
local head_z = globalPropertyf("sim/graphics/view/pilots_head_z")
local head_psi = globalPropertyf("sim/graphics/view/pilots_head_psi")
local head_the = globalPropertyf("sim/graphics/view/pilots_head_the")
local external_view = globalPropertyi("sim/graphics/view/view_is_external")
local startup_running = globalPropertyi("sim/operation/prefs/startup_running")
local flight_time = globalPropertyf("sim/time/total_flight_time_sec")
local oil_qty_cap = globalPropertyf("tu154m/custom/gauges/eng/oil_qty_cap")

local OFFSET_Z = 1.62 -- the numbers for z below were measured before the plane's centre was moved by this much

---------------------------------------------------------------------------------------------------
-- crew seats: a click on a seat moves the view there
---------------------------------------------------------------------------------------------------
local OTHER = "tu154m/custom/other/"
local left_seat_pos, right_seat_pos = globalPropertyf(OTHER .. "left_seat_pos"), globalPropertyf(OTHER .. "right_seat_pos")
local left_seat_move, right_seat_move = globalPropertyf(OTHER .. "left_seat_move"), globalPropertyf(OTHER .. "right_seat_move")
local eng_seat_move, navi_seat_move, radio_seat_move = globalPropertyf(OTHER .. "eng_seat_move"), globalPropertyf(OTHER .. "navi_seat_move"), globalPropertyf(OTHER .. "radio_seat_move")

-- in this order: the last one clicked wins
local seats = {
	{ button = globalPropertyf(CAMERA .. "kvs_pos"), y = 0.426766, psi = 1, the = 0.000004, place = function()
		if get(left_seat_move) > 0 then return -0.564752, -20.544615 end
		return -0.486062, -20.838146 + 0.242563 * get(left_seat_pos)
	end },
	{ button = globalPropertyf(CAMERA .. "2p_pos"), y = 0.426766, psi = 1, the = 0.000004, place = function()
		if get(right_seat_move) > 0 then return 0.519656, -20.624556 end
		return 0.506074, -20.838146 + 0.242563 * get(right_seat_pos)
	end },
	{ button = globalPropertyf(CAMERA .. "shtur_pos"), y = 0.426766, psi = 1, the = 0.000004, place = function()
		return 0.012037, -20.309763 + 0.242563 * get(navi_seat_move)
	end },
	{ button = globalPropertyf(CAMERA .. "rad_pos"), y = 0.487224, psi = 40, the = -1.166672, place = function()
		return -0.983106 + 0.242563 * get(radio_seat_move), -19.899605
	end },
	{ button = globalPropertyf(CAMERA .. "eng_pos"), y = 0.403167, psi = 90, the = -3.666672, place = function()
		return 0.333085 - 0.5 * get(eng_seat_move), -19.620485
	end },
}
local seat = nil -- the seat the view is moving to
local just_loaded = true

local function move_to_seat(passed)
	-- loaded cold and dark: start outside, next to the front door
	if just_loaded and get(startup_running) < 1 and get(flight_time) > 1 then
		just_loaded = false
		set(head_x, -6.661125)
		set(head_y, 0.87)
		set(head_z, -17.455349 - OFFSET_Z)
		set(head_psi, 90)
		set(in_plane, 0)
		set(walk, 1)
	end

	for _, s in ipairs(seats) do
		if get(s.button) > 0 then
			seat = s
			set(walk, 0)
		end
	end
	if not seat then return end

	local x, z = seat.place()
	local left = 0 -- how far it still is
	local function glide(property, target, weight)
		local now = get(property)
		left = left + math.abs((target - now) * weight)
		set(property, now + (target - now) * passed * 5)
	end
	glide(head_x, x, 1)
	glide(head_y, seat.y, 1)
	glide(head_z, z - OFFSET_Z, 1)
	glide(head_psi, seat.psi, 0.1)
	glide(head_the, seat.the, 0.1)
	if left < 0.4 then seat = nil end
end

---------------------------------------------------------------------------------------------------
-- walking
---------------------------------------------------------------------------------------------------
local STANDING, SEATED, GROUND = 0.87, 0.44045, -2.286266 -- height of the eyes
local OUTSIDE_DOOR = -2.2 -- x of the door sill

-- stairs and ladders, the first one that is there counts:
-- out = value when it stands at the door, slope = how steep, bottom = x of its lower end, up = x where one can step on it
local GND = "tu154m/custom/t154gnd/"
local doors = {
	{ from = -18.3, to = -17, z1 = -17.8, z2 = -17.3, side1 = -17.7, side2 = -17.4, door = globalPropertyf("tu154b2/custom/anim/pax_door_1"),
		ladders = {
			{ is = globalPropertyf("tu154b2/custom/anim/ladder_1"), out = 0, slope = 0.4, bottom = -10.13, up = { -10.13, -8.4 } },
			{ is = globalPropertyf(GND .. "ladd1"), out = 0, slope = 0.8, bottom = -7.13, up = { -7.13, -6.4 } },
			{ is = globalPropertyf(GND .. "stremya1"), out = 20, slope = 3, bottom = -3.13, up = { -3.13, -2.4 } },
		} },
	{ from = -7, to = -6.3, z1 = -7, z2 = -6.3, side1 = -6.75, side2 = -6.5, door = globalPropertyf("tu154b2/custom/anim/pax_door_2"),
		ladders = {
			{ is = globalPropertyf("tu154b2/custom/anim/ladder_2"), out = 0, slope = 0.4, bottom = -10.13, up = { -10.13, -8.4 } },
			{ is = globalPropertyf(GND .. "ladd2"), out = 0, slope = 0.8, bottom = -7.13, up = { -7.13, -6.4 } },
			{ is = globalPropertyf(GND .. "stremya2"), out = 20, slope = 3, bottom = -3.13, up = { -3.13, -2.4 }, side1 = -6.7 },
			-- 2026-12-24: was compared with 0 (= away), so one could not walk down the automatic ladder
			{ is = globalPropertyf(GND .. "autoladd"), out = 20, slope = 1.3, bottom = -5, up = { -4.8, -4.5 } },
		} },
}
local function ladder_at(d)
	for _, l in ipairs(d.ladders) do
		if get(l.is) == l.out then return l end
	end
end

local walk_counter = 0
local height = 0 -- where the eyes should be

local function start_walking(passed)
	local y, z, psi = get(head_y), get(head_z), get(head_psi)
	local backwards = psi > 150 and psi < 210
	local walking = get(walk) > 0
	if not walking and (z > -19.1 or z > -19.176 and backwards) or y > 0.81 and backwards then
		walk_counter = walk_counter + 2 * passed
	else
		walk_counter = 0
	end
	if walking then return end

	z = z + OFFSET_Z
	if z > -19.1 and walk_counter > 1 or y > 0.81 and walk_counter > 3 or z > -19.496889 and backwards and walk_counter > 1 then
		if get(walk_spd) > 0 then set(walk, 1) end
		set(in_plane, math.abs(get(head_x)) < 1.78 and 1 or 0)
	end
end

local function on_the_ground()
	local x, z = get(head_x), get(head_z) + OFFSET_Z
	if get(oil_qty_cap) > 0 and x > -1.75 and x < -0.9 and z > 11.5 and z < 12.406537 then
		height = -1.63866 -- at the oil hatch
	elseif math.abs(x) < 1 and z > -25 and z < 12 then
		height = -2.5 -- under the fuselage
	else
		height = GROUND
	end
	-- at the lower end of any stairs or ladder: go up
	for _, d in ipairs(doors) do
		if z > d.z1 and z < d.z2 then
			for _, l in ipairs(d.ladders) do
				if get(l.is) == l.out and x > l.up[1] and x < l.up[2] then set(in_plane, 1) end
			end
		end
	end
end

local function inside_the_plane()
	local x, z = get(head_x), get(head_z) + OFFSET_Z
	-- doors: between the handrails of the stairs, or not through the door at all
	for _, d in ipairs(doors) do
		if z > d.from and z < d.to then
			local l = get(d.door) == 1 and ladder_at(d)
			if l then
				if x < OUTSIDE_DOOR then
					if z > d.side2 then z = d.side2 elseif z < d.side1 then z = l.side1 or d.side1 end
					set(head_z, z - OFFSET_Z)
				end
			elseif x < -0.88 then
				x = -0.88
				set(head_x, x)
			end
			break
		end
	end

	local on_stairs
	if x < OUTSIDE_DOOR then
		for _, d in ipairs(doors) do
			if z > d.z1 and z < d.z2 then on_stairs = d break end
		end
	end
	if math.abs(x) > 0.45 and (z > -16.849638 and z < -8.625565 or z > -5.699145 and z < 7.215559) then
		height = SEATED -- between the seats
		set(walk_spd, 0)
	elseif on_stairs then
		local l = ladder_at(on_stairs)
		if l then
			height = STANDING - math.abs(x - OUTSIDE_DOOR) * l.slope
			if height <= GROUND then
				height = GROUND
				if x < l.bottom then set(in_plane, 0) end
			end
		end
	else
		height = STANDING
	end
	if z < -20.2 then set(head_z, -20.2 - OFFSET_Z) end
end

local function walking(passed)
	if get(external_view) > 0 then set(walk, 0) end
	start_walking(passed)
	if get(walk) ~= 1 then return end

	if get(in_plane) == 0 then on_the_ground() end
	if get(in_plane) == 1 then inside_the_plane() end

	local y = get(head_y)
	if math.abs(height - y) > 0.01 then
		set(head_y, y + (height - y) * passed * 11)
	else
		set(head_y, height)
	end
end

-- runs after the flight model, when X-Plane has already moved the view for this frame
if sasl.registerFlightLoop and sasl.scheduleFlightLoop then
	local AFTER_FLIGHT_MODEL = 1
	sasl.scheduleFlightLoop(sasl.registerFlightLoop(AFTER_FLIGHT_MODEL, function()
		if get(enable_walk) > 0 then
			local passed = get(frame_time)
			move_to_seat(passed)
			walking(passed)
		end
		return -1 -- every frame
	end), -1)
end

---------------------------------------------------------------------------------------------------
-- keys. The handlers only listen: X-Plane still does its own part (return 1)
---------------------------------------------------------------------------------------------------
-- a view key ends the walking; if it started again while the key was held, the view is chosen once more
local function view_key(name)
	local command = sasl.findCommand("sim/view/" .. name)
	if not command then return end
	sasl.registerCommandHandler(command, 0, function(phase)
		if phase == SASL_COMMAND_BEGIN then
			set(walk, 0)
			set(in_plane, 1)
		elseif phase == SASL_COMMAND_END and get(enable_walk) > 0 and get(walk) > 0 then
			sasl.commandOnce(command)
		end
		return 1
	end)
end
for i = 0, 19 do view_key("quick_look_" .. i) end
view_key("3d_cockpit")
view_key("track_weapon")

for _, name in ipairs({ "forward_fast", "backward_fast", "left_fast", "right_fast" }) do
	local command = sasl.findCommand("sim/general/" .. name)
	if command then
		sasl.registerCommandHandler(command, 0, function(phase)
			if get(enable_walk) > 0 then set(walk_spd, phase == SASL_COMMAND_END and 0 or 1) end
			return 1
		end)
	end
end
