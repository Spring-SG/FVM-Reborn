/// 水瓶座精灵：横向、纵向各自结算一次伤害
/// （同一行 3 格内一次，100px 竖带一次，4 形态竖带覆盖整列；十字中心的目标会吃两次）
var _segments = [
	[[3 * global.grid_cell_size_x, 0]],
	[[100, 2]]
];
if (shape >= 3) {
	_segments[1] = [[100, global.grid_rows]];
}

with (obj_enemy_parent) {
	for (var _s = 0; _s < array_length(_segments); _s++) {
		if (bomb_in_blast(other, x, grid_row, _segments[_s])) {
			// 第一段就把目标打没了的话，不再补第二段
			if (!bomb_hit_enemy(other, other.atk, -1, false, false)) {
				break;
			}
		}
	}
}

// ===== 表现层 =====
global.audio.play(snd_bottle_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}

var effect_inst = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
effect_inst.col = grid_col
effect_inst.row = grid_row
effect_inst.is_parent = true
effect_inst.interval = 3

var effect_inst1 = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
effect_inst1.col = grid_col
effect_inst1.row = grid_row
effect_inst1.is_parent = true
effect_inst1.type = 1
if shape < 3 {
	effect_inst1.interval = 3
}

event_inherited()