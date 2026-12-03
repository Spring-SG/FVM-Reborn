/// 菠萝爆炸面包的爆炸：炸弹口径的范围伤害（2 形态 200px/3 行，3 形态 320px/5 行）
var _rects = [[200, 1]];
if (shape >= 2) {
	_rects = [[320, 2]];
}

with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects)) {
		bomb_hit_enemy(other, 900, -1, false, false);
	}
}

// ===== 表现层 =====
global.audio.play(snd_coke_bomb_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}
instance_create_depth(x, y, depth, obj_coke_bomb_explode);