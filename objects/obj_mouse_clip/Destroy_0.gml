/// 老鼠夹：炸弹口径的范围伤害（0/1 形态 1.5 格单行，2 形态 200px 三行）
if (state != CARD_STATE.IDLE) {
	var _rects = [[1.5 * global.grid_cell_size_x, 0]];
	if (shape == 2) {
		_rects = [[200, 1]];
	}

	with (obj_enemy_parent) {
		// 0 形态的夹子夹不到空军
		if (!(other.shape == 0 && target_type == "air")
			&& bomb_in_blast(other, x, grid_row, _rects)) {
			bomb_hit_enemy(other, other.atk, -1, false, false);
		}
	}

	// ===== 表现层 =====
	global.audio.play(snd_mouse_clip_explode, 0, false);
	bomb_create_explode_fx(obj_mouse_clip_explode, [spr_mouse_clip_explode, spr_mouse_clip_explode_1, spr_mouse_clip_explode_2]);
}
event_inherited()