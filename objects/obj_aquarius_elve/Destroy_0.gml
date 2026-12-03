/// 水瓶座精灵：炸弹口径的范围伤害（3 格直线 + 100px 竖带，4 形态竖带覆盖整列）
var _rects = [[3 * global.grid_cell_size_x, 0], [100, 2]];
if (shape >= 3) {
	_rects = [[3 * global.grid_cell_size_x, 0], [100, global.grid_rows]];
}

with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects)) {
		bomb_hit_enemy(other, other.atk, -1, false, false);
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