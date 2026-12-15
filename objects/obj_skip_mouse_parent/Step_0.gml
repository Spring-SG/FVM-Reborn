/// 翻越鼠父物体 Step（obj_skip_mouse_parent）
/// 1) 弃板 / 濒死时换成另一套动画帧
/// 2) 父对象 obj_enemy_parent 的完整 Step（索敌 / 啃咬 / 死亡 / 上梯）
/// 3) 用 ACTING 状态翻越"挡不住它"的卡片，而不是像旧写法那样直接改 ATTACK 硬冲

// ===== 弃板后（或濒死）换动画帧 =====
if (skipped || hp <= 0) {
	sprite_index = jump_skip_sprite;
	move_anim = skip_move_anim;
	attack_anim = skip_attack_anim;
	death_anim = skip_death_anim;
	move_speed = 0.3;
}

event_inherited();

if (global.is_paused || is_frozen || is_scare || is_stun) {
	exit;
}

// ===== 进入翻越：父对象刚把状态切到 ATTACK 的这个瞬间再判一次 =====
if (!skipped && state == ENEMY_STATE.ATTACK) {
	// 搜索目标格子里的【全体】卡片，而不是只看锁定的那一张：
	// 一格可能叠着多张卡（如套了瓜皮护罩的巧克力面包），只要还有一张阻挡卡就不翻。
	var _blocked = true;
	if (instance_exists(target_plant)) {
		_blocked = cell_has_block_card(target_plant.grid_col, target_plant.grid_row, block_list);
	}
	if (!_blocked) {
		state = ENEMY_STATE.ACTING;
		jump_active = true;
		timer = 0;
		attack_timer = 0;
		target_plant = noone;
	}
}

// ===== 翻越中：贴着攻击段动画冲过这一格 =====
if (jump_active) {
	if (state != ENEMY_STATE.ACTING) {
		// 被别的逻辑挪出了 ACTING，放弃这次翻越
		jump_active = false;
	}
	else {
		var _frame = floor(timer / flash_speed) mod attack_anim;
		if (hp / maxhp > hurt_rate) {
			image_index = _frame + move_anim * 2;
		}
		else {
			image_index = _frame + move_anim * 2 + attack_anim;
		}
		// 减速时动画帧数翻倍，速度同步减半，保证翻越距离不随减速变长
		x -= jump_speed * (is_slowdown ? 0.5 : 1);

		if (timer >= attack_anim * flash_speed) {
			// 动画走完 = 已经跨过去，弃板变步行
			skipped = true;
			jump_active = false;
			move_speed = 0.3;
			attack_timer = 0;
			timer = 0;
			state = ENEMY_STATE.NORMAL;
		}
	}
}