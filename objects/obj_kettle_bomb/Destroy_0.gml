/// 开水壶炸弹：5*5 范围爆炸（白天睡觉，没被引爆就不造成伤害）
var _armed = (state == CARD_STATE.IDLE);
if (_armed) {
	audio_stop_sound(snd_kettle_bomb_explode)
	if global.screen_flash {
		screen_flash(c_purple, 20)
	}
}

// ===== 通用：范围内斩杀 / 伤害 + 清梯子（bomb_require_idle 与上面同一条件）=====
event_inherited();

// ===== 表现层 =====
if (_armed) {
	global.audio.play(snd_coke_bomb_explode, 0, false);
	if global.screen_shake {
		Camera_Shock(5, 20)
	}
	bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);
	if (shape >= 2) {
		var inst = instance_create_depth(x, y, 0, obj_kettle_slowdown_effect)
		inst.grid_row = grid_row
	}
}