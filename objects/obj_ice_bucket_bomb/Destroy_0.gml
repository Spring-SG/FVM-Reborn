/// 冰桶炸弹：全屏冰冻并伤害（本卡片独有），2 形态额外有一段范围斩杀
var _armed = (state == CARD_STATE.IDLE);

if (_armed) {
	// ===== 全屏冰冻 + 伤害 =====
	with (obj_enemy_parent) {
		if mouse_id == "ice_residue" {
			if shape == "fire" && state == BOSS_STATE.SKILL2 {
				timer = 0
				state = BOSS_STATE.STUN
			}
		}
		if mouse_id == "ice_residue_ball" {
			if shape == "fire" {
				hp -= maxhp
			}
		}
		hp -= other.atk
		if frozen_timer < other.cycle {
			frozen_timer = other.cycle
		}
		if other.shape >= 1 {
			if ice_timer < 1500 {
				ice_timer = 1500
			}
			if other.shape == 1 {
				ice_sprite = spr_mouse_frozen_1
			}
			else {
				ice_sprite = spr_mouse_frozen_2
			}
		}
		else {
			if ice_timer < 1200 {
				ice_timer = 1200
			}
			ice_sprite = spr_mouse_frozen
		}
		// 2 形态：范围内的再补一段冰冻时长（伤害/斩杀交给父物体）
		if other.shape == 2 && bomb_in_blast(other, x, grid_row) {
			ice_timer += 1500
		}
	}
}

// ===== 通用：范围内斩杀 / 伤害（bomb_require_idle 与上面同一条件）=====
event_inherited();

// ===== 表现层 =====
if (_armed) {
	global.audio.play(snd_mouse_frozen, 0, false);
	if global.screen_flash {
		screen_flash(merge_color(c_blue, c_white, 0.5), 20)
	}
	bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);
}