/// 轰炸宝石的爆炸：炸弹口径的范围伤害（200px、上下各 1 行）+ 清梯子
var _rects = [[200, 1]];

with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects)) {
		bomb_hit_enemy(other, 900, -1, false, false);
	}
}

// ===== 炸弹同时清除范围内的梯子 =====
with (obj_ladder) {
	if (host_plant != noone && instance_exists(host_plant)
		&& bomb_in_blast(other, host_plant.x, host_plant.grid_row, _rects)) {
		instance_destroy();
	}
}

// ===== 表现层 =====
global.audio.play(snd_coke_bomb_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}
var effect_inst = instance_create_depth(x, y, depth, obj_coke_bomb_explode)
effect_inst.sprite_index = spr_bomb_gem_explode