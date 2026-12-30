-- this is main TAWS script
size = {666, 513}

components = {
	
	taws_panel {},
	
	taws_logic {},
	
	taws_warn_logic {},
	
	taws_sound {},
	
	-- 2026-11-29: the TAWS screens are not used in either cockpit: only the side view, for the Kontur.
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
	
	-- side view of cockpit v1's Kontur (2026-12-27: back; drawn only on the Kontur's TAWS page ПРОФ)
	scr_map_side {
		position = {0, 774, size[1], size[2]},
		capt = 0,
		max_m = globalPropertyf("tu154b2/custom/taws/max_r"),
		min_m = globalPropertyf("tu154b2/custom/taws/min_r"),
		max_m_1000 = globalPropertyf("tu154b2/custom/taws/max_r_1000"),
		min_m_1000 = globalPropertyf("tu154b2/custom/taws/min_r_1000"),
	},
	scr_map_side {
		position = {0, 0, size[1], size[2]},
		capt = 1,
	},
	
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