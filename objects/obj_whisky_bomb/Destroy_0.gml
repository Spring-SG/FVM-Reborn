/// 威士忌炸弹：一列范围爆炸（3 形态加宽到 3 列）
// ===== 通用：范围内斩杀 / 伤害 + 清梯子 =====
event_inherited();

// ===== 表现层 =====
global.audio.play(snd_bottle_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}

// 爆炸特效：本体一列，3 形态左右各加一列
var effect_inst = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
effect_inst.col = grid_col
effect_inst.row = grid_row
effect_inst.is_parent = true
effect_inst.type = 1
if shape >= 2 {
	if grid_col < global.grid_cols - 1 {
		var effect_inst1 = instance_create_depth(x - 15 + global.grid_cell_size_x, y + 15, depth, obj_wine_bottle_bomb_explode)
		effect_inst1.col = grid_col
		effect_inst1.row = grid_row
		effect_inst1.is_parent = true
		effect_inst1.type = 1
	}
	if grid_col > 0 {
		var effect_inst2 = instance_create_depth(x - 15 - global.grid_cell_size_x, y + 15, depth, obj_wine_bottle_bomb_explode)
		effect_inst2.col = grid_col
		effect_inst2.row = grid_row
		effect_inst2.is_parent = true
		effect_inst2.type = 1
	}
}