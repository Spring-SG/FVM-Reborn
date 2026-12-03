/// 辣椒粉：炸弹口径的范围伤害（2 形态 2 格宽 / 100px 横带，3 形态 200px 范围）
var _rects = [[2 * global.grid_cell_size_x, 0], [100, 1]];
if (shape >= 2) {
	_rects = [[200, 1]];
}

with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects)) {
		bomb_hit_enemy(other, other.atk, -1, false, false);
	}
}

// ===== 表现层 =====
global.audio.play(snd_coke_bomb_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}

var effect_inst2 = instance_create_depth(x, y, depth, obj_coke_bomb_explode)
effect_inst2.sprite_index = spr_chili_powder_explode
if shape < 2 {
	var effect_inst = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
	effect_inst.col = grid_col
	effect_inst.row = grid_row
	effect_inst.is_parent = true
	effect_inst.interval = 2

	var effect_inst1 = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
	effect_inst1.col = grid_col
	effect_inst1.row = grid_row
	effect_inst1.is_parent = true
	effect_inst1.interval = 2
	effect_inst1.type = 1
}
if enemy_encounted {
	for (var i = 0; i < 2; i++) {
		var inst = instance_create_depth(x, y - 60, depth - 1000, obj_flame);
		inst.value = flame_produce
	}
	if shape == 2 {
		for (var i = 0; i < 2; i++) {
			var inst2 = instance_create_depth(x, y - 60, depth - 1000, obj_flame);
			inst2.value = flame_produce
		}
	}
}

event_inherited()