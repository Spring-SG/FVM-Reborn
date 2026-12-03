/// 酒瓶炸弹：一行范围爆炸（3 形态是"一行 + 一列"的十字）
// ===== 通用：范围内斩杀 / 伤害 + 清梯子 =====
event_inherited();

// ===== 表现层 =====
global.audio.play(snd_bottle_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}

var effect_inst = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
effect_inst.col = grid_col
effect_inst.row = grid_row
effect_inst.is_parent = true
if shape >= 2 {
	var effect_inst1 = instance_create_depth(x - 15, y + 15, depth, obj_wine_bottle_bomb_explode)
	effect_inst1.col = grid_col
	effect_inst1.row = grid_row
	effect_inst1.is_parent = true
	effect_inst1.type = 1
}