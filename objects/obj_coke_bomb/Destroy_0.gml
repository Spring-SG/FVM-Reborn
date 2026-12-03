/// 可乐炸弹：3*4 范围爆炸
/// 燃烧可乐弹额外在炸点铺一片燃烧地块（本形态独有）

// ===== 燃烧可乐弹：铺燃烧地块 =====
if (shape == 2) {
	var start_pos_x = x + 13 - global.grid_cell_size_x
	var start_pos_y = y - 32 - global.grid_cell_size_y
	for (var i = 0; i < 3; i++) {
		for (var j = 0; j < 3; j++) {
			var grid_pos = get_grid_position_from_world(start_pos_x + j * global.grid_cell_size_x, start_pos_y + i * global.grid_cell_size_y)
			if grid_pos.row >= 0 && grid_pos.row < global.grid_rows && grid_pos.col >= 0 && grid_pos.col < global.grid_cols {
				var inst = instance_create_depth(start_pos_x + j * global.grid_cell_size_x, start_pos_y + i * global.grid_cell_size_y, depth, obj_burn_effect)
				inst.damage = round(atk / 120)
				inst.max_time = 180
			}
		}
	}
}

// ===== 通用：范围内斩杀 / 伤害 + 清梯子 =====
event_inherited();

// ===== 表现层 =====
global.audio.play(snd_coke_bomb_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}
bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);