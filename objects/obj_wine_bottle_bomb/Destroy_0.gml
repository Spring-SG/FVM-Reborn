/// 酒瓶炸弹：一行范围爆炸（3 形态是"一行 + 一列"的十字）
/// 冰形态克制：命中冰渣（ice_residue）冰形态时打断它的二技能，同形态的冰渣球直接清空生命
// ===== 冰渣克制（须在通用结算前，先打断技能再吃伤害）=====
with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row)) {
		if (mouse_id == "ice_residue") {
			if (shape == "ice" && state == BOSS_STATE.SKILL2) {
				timer = 0;
				state = BOSS_STATE.STUN;
			}
		}
		else if (mouse_id == "ice_residue_ball") {
			if (shape == "ice") {
				hp -= maxhp;
			}
		}
	}
}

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