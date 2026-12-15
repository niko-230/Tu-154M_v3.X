-- this is main TAWS script
size = {666, 513}

components = {
	
	taws_panel {},
	
	taws_logic {},
	
	taws_warn_logic {},
	
	taws_sound {},
	
	-- 2026-11-29: the TAWS screens are not used in either cockpit: nothing is drawn any more.
	-- The СРПБЗ logic, warnings and voices above keep working; welcome and test keep their logic.
	-- welcome screen
	scr_welcome {
		position = {0, 0, size[1], size[2]},
		visible = false,
		
	},
	
	-- top map screen
	-- scr_map_top {
		-- position = {0, 0, size[1], size[2]},
		
	-- },
	
	-- scr_map_top {
		-- position = {0, size[2], size[1], size[2]},
		
	-- },
	
	-- side map (2026-11-29: switched off, only drew the screens)
	-- scr_map_side {
		-- position = {0, 770, size[1], size[2]},
		-- capt = 0,
		-- max_m = globalPropertyf("tu154b2/custom/taws/max_r"),
		-- min_m = globalPropertyf("tu154b2/custom/taws/min_r"),
		-- max_m_1000 = globalPropertyf("tu154b2/custom/taws/max_r_1000"),
		-- min_m_1000 = globalPropertyf("tu154b2/custom/taws/min_r_1000"),
		-- kont_dist_mode = globalPropertyi("sim/custom/kontur/dist_mode_r"),
	-- },
	
		-- side map
	-- scr_map_side {
		-- position = {0, 0, size[1], size[2]},
		-- capt = 1,
	-- },
	
	-- clock
	-- scr_clock {
		-- position = {0, 0, size[1], size[2]},
	
	-- },	

	-- test
	scr_test {
		position = {0, 0, size[1], size[2]},
		visible = false,
		
	},
	
	--game
	-- scr_game {
		-- position = {0, 0, size[1], size[2]},
	-- },
	
	-- on screen and voice messages
	-- taws_msg{
		-- position = {0, 0, size[1], size[2]},
	-- },	
	-- ssos{}, -- B donor's new SSOS model left out: this aircraft keeps its own SSOS logic in T154.zmisc3
	
}