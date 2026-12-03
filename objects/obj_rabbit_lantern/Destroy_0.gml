/// 玉兔灯笼：炸弹口径的范围伤害（200px、上下各 1 行）
if (explode_timer <= 0) {
	var _rects = [[200, 1]];
	with (obj_enemy_parent) {
		if (bomb_in_blast(other, x, grid_row, _rects)) {
			bomb_hit_enemy(other, other.atk, -1, false, false);
		}
	}

	// ===== 3*3 灯笼灼烧地块 =====
	var start_pos_x = x - global.grid_cell_size_x
	var start_pos_y = y - global.grid_cell_size_y
	for (var i = 0; i < 3; i++) {
		for (var j = 0; j < 3; j++) {
			var grid_pos = get_grid_position_from_world(start_pos_x + j * global.grid_cell_size_x, start_pos_y + i * global.grid_cell_size_y)
			if grid_pos.row >= 0 && grid_pos.row < global.grid_rows && grid_pos.col >= 0 && grid_pos.col <= global.grid_cols {
				var inst = instance_create_depth(start_pos_x + j * global.grid_cell_size_x, start_pos_y + i * global.grid_cell_size_y, depth, obj_lantern_burn_effect)
				inst.damage = 25
				inst.max_time = 180
				if shape >= 1 {
					inst.max_time = 300
				}
			}
		}
	}

	// ===== 表现层 =====
	global.audio.play(snd_coke_bomb_explode, 0, false);
	if global.screen_shake {
		Camera_Shock(5, 20)
	}
	bomb_create_explode_fx(obj_coke_bomb_explode, [spr_rabbit_lantern_explode, spr_rabbit_lantern_explode_1, spr_rabbit_lantern_explode_2]);
}
event_inherited()