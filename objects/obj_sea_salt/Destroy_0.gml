/// 海盐粉：不造成伤害，解除范围内卡片的冰冻 / 减速 / 石化，并附加一段免疫护盾

var _freeze_range = salt_freeze_range;                  // 5*5
var _slow_range = salt_slow_range;                      // 解除减速 + 附加护盾：3*3；二转为 5*5
var _shield = max(0, cycle);                            // 护盾持续 cycle 帧

with (obj_card_parent) {
	// 跳过自己与玩家角色
	if (id == other.id || plant_id == "player") continue;

	var _row_gap = abs(grid_row - other.grid_row);
	var _col_gap = abs(grid_col - other.grid_col);

	if (_row_gap <= _freeze_range && _col_gap <= _freeze_range) {
		// 解除冰冻；被美杜莎石化的卡片一并解除石像
		frozen_timer = 0;
		is_frozen = false;
		if (is_medusa_statue || medusa_statue_timer > 0) {
			is_medusa_statue = false;
			medusa_statue_timer = 0;
			medusa_statue_anim = 0;
		}
	}
	if (_row_gap <= _slow_range && _col_gap <= _slow_range) {
		// 解除减速
		ice_timer = 0;
		is_slowdown = false;
		// 护盾：持续期间免疫冰冻 / 减速 / 石化（obj_card_parent 的 Step 里生效）
		sea_salt_shield_timer = max(sea_salt_shield_timer, _shield);
	}
}

// 父物体：bomb_rects 为空，不会伤到任何敌人
event_inherited();

// ===== 表现层 =====
//global.audio.play(snd_coke_bomb_explode, 0, false);
bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);
