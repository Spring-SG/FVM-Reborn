if global.is_paused{
	exit
}

if flash_value > 0 {
	flash_value -= 10
}

// 初始入场：随机行第 9 列（get_world_position_from_grid 后再 -90，传 9 本体实际落在 1 基第 9 列）
if !appear{
	var enemy_row = clamp(irandom_range(0, global.grid_rows - 1), 0, global.grid_rows - 1)
	var enemy_pos = get_world_position_from_grid(9, enemy_row)
	x = enemy_pos.x - 90
	y = enemy_pos.y + 30
	image_xscale = 1.8
	image_alpha = 1
	timer = 0
	state = BOSS_STATE.APPEAR
	appear = true
	target_type = "normal"
}

// 死亡处理
if (hp <= 0 && state != BOSS_STATE.DEATH) {
	global.save_data.player.gold += 3000
	timer = 0;
	state = BOSS_STATE.DEATH;
	target_plant = noone;  // 清除攻击目标
	with obj_battle{
		if boss_count <= 1 && current_wave >= total_wave - 1{
			timer_pause = true
		}
	}
}

// 移动（DISAPPEAR）时为地下目标，其余状态为普通目标
target_type = "normal"

switch state{
	case BOSS_STATE.IDLE:
		sprite_index = idle_spr
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod 10
		}
		else{
			image_index = floor(timer/5) mod 10 + 10
		}
		if timer >= wait_time{
			timer = 0
			if skill_count == 2{
				// 技能2结束后不移动：等待时间结束直接使用下一个技能（技能3）
				state = BOSS_STATE.SKILL3
			}
			else{
				state = BOSS_STATE.DISAPPEAR
			}
		}
		break
		
	case BOSS_STATE.APPEAR:
		// 出现动画播完后进行技能切换（入场直接使用技能1；移动到位后按 skill_count 选择技能）
		sprite_index = spr_olaf_mouse_appear
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod 10
		}
		else{
			image_index = floor(timer/5) mod 10 + 10
		}
		if timer >= 10 * 5 - 1{
			timer = 0
			if skill_count == 0{
				state = BOSS_STATE.SKILL1
			}
			else if skill_count == 1{
				state = BOSS_STATE.SKILL2
			}
			else{
				state = BOSS_STATE.SKILL3
			}
		}
		break
		
	case BOSS_STATE.SKILL1:
		sprite_index = spr_olaf_mouse_skill_1
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod 21
		}
		else{
			image_index = floor(timer/5) mod 21 + 21
		}
		
		// 冲刺瞬间（第 6 帧）：摧毁本行最右侧 4 列的卡片
		if timer == 6 * 5{
			var _s1_dash_row = clamp(grid_row, 0, global.grid_rows - 1)
			var _s1_first_col = max(0, global.grid_cols - 4)
			for (var _s1_c = _s1_first_col; _s1_c < global.grid_cols; _s1_c++){
				var _s1_target_col = _s1_c
				with obj_card_parent{
					if grid_row == _s1_dash_row && grid_col == _s1_target_col
					&& plant_id != "player" && plant_type != "coffee" && plant_type != "lilypad"
					&& !invincible && plant_id != "cotton_candy"{
						if hp >= max_hp{
							obj_task_manager.card_loss++;
						}
						instance_destroy();
					}
				}
			}
		}
		
		// 跳跃落地（第 16 帧）：摧毁本行最左侧的卡片
		if timer == 16 * 5{
			var _s1_jump_row = clamp(grid_row, 0, global.grid_rows - 1)
			with obj_card_parent{
				if grid_row == _s1_jump_row && grid_col == 0
				&& plant_id != "player" && plant_type != "coffee" && plant_type != "lilypad"
				&& !invincible && plant_id != "cotton_candy"{
					if hp >= max_hp{
						obj_task_manager.card_loss++;
					}
					instance_destroy();
				}
			}
		}
		
		if timer >= 21 * 5 - 1{
			// 位移已在动画里：播完后瞬移到目标格（本行最左侧），贴图水平翻转
			var _s1_end_row = clamp(grid_row, 0, global.grid_rows - 1)
			var _s1_end_pos = get_world_position_from_grid(1, _s1_end_row)
			x = _s1_end_pos.x - 90
			y = _s1_end_pos.y + 30
			image_xscale = -1.8
			timer = 0
			skill_count = 1
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.SKILL2:
		sprite_index = spr_olaf_mouse_skill_2
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod 16
		}
		else{
			image_index = floor(timer/5) mod 16 + 16
		}
		
		// 冰环爆发（第 10 帧）：以自身为中心 3*3 范围内全体卡片冰冻 30 秒、减速 60 秒
		if timer == 10 * 5{
			var _s2_col = clamp(grid_col, 0, global.grid_cols - 1)
			var _s2_row = clamp(grid_row, 0, global.grid_rows - 1)
			with obj_card_parent{
				if abs(grid_col - _s2_col) <= 1 && abs(grid_row - _s2_row) <= 1
				&& plant_id != "player" && plant_type != "coffee" && !invincible && plant_id != "cotton_candy"{
					// 已有更长的同类状态时只延长不缩短
					if frozen_timer < 30 * 60{
						frozen_timer = 30 * 60
					}
					if ice_timer < 60 * 60{
						ice_timer = 60 * 60
					}
				}
			}
		}
		
		if timer >= 16 * 5 - 1{
			timer = 0
			skill_count = 2
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.SKILL3:
		sprite_index = spr_olaf_mouse_skill_3
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod 19
		}
		else{
			image_index = floor(timer/5) mod 19 + 19
		}
		
		// 冰晶冲刺（第 6 帧）：摧毁本行最左侧 5 列的卡片
		if timer == 6 * 5{
			var _s3_dash_row = clamp(grid_row, 0, global.grid_rows - 1)
			var _s3_last_col = min(4, global.grid_cols - 1)
			for (var _s3_c = 0; _s3_c <= _s3_last_col; _s3_c++){
				var _s3_target_col = _s3_c
				with obj_card_parent{
					if grid_row == _s3_dash_row && grid_col == _s3_target_col
					&& plant_id != "player" && plant_type != "coffee" && plant_type != "lilypad"
					&& !invincible && plant_id != "cotton_candy"{
						if hp >= max_hp{
							obj_task_manager.card_loss++;
						}
						instance_destroy();
					}
				}
			}
		}
		
		if timer >= 19 * 5 - 1{
			// 位移已在动画里：播完后瞬移到目标格（本行最左侧），贴图水平翻转
			var _s3_end_row = clamp(grid_row, 0, global.grid_rows - 1)
			var _s3_end_pos = get_world_position_from_grid(1, _s3_end_row)
			x = _s3_end_pos.x - 90
			y = _s3_end_pos.y + 30
			image_xscale = -1.8
			timer = 0
			skill_count = 0
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.DISAPPEAR:
		target_type = "underground"
		
		// 移动前先播放 disappear 动画，随后边播 move 动画边飞向目标格
		if timer <= 14 * 5 - 1{
			sprite_index = spr_olaf_mouse_disappear
			if hp > maxhp * hurt_rate{
				image_index = floor(timer/5) mod 14
			}
			else{
				image_index = floor(timer/5) mod 14 + 14
			}
		}
		else{
			sprite_index = spr_olaf_mouse_move
			if hp > maxhp * hurt_rate{
				image_index = floor(timer/5) mod 6
			}
			else{
				image_index = floor(timer/5) mod 6 + 6
			}
		}
		
		if timer == 14 * 5 - 1{
			var _move_row = clamp(irandom_range(0, global.grid_rows - 1), 0, global.grid_rows - 1)
			if skill_count == 1{
				// 技能2：随机行第 5 列
				t_pos = get_world_position_from_grid(5, _move_row)
			}
			else{
				// 技能1：随机行第 9 列
				t_pos = get_world_position_from_grid(9, _move_row)
			}
			x_move = (t_pos.x - 90 - x) / 120
			y_move_speed = (t_pos.y + 30 - y) / 120
		}
		if timer > 14 * 5 - 1 && timer < 120 + 14 * 5 - 1{
			x += x_move
			y += y_move_speed
		}
		if timer == 120 + 14 * 5 - 1{
			x = t_pos.x - 90
			y = t_pos.y + 30
			// 如果贴图处于水平翻转状态，则翻转回来
			if image_xscale < 0{
				image_xscale = 1.8
			}
			timer = 0
			state = BOSS_STATE.APPEAR
			break
		}
		break
		
	case BOSS_STATE.DEATH:
		sprite_index = spr_olaf_mouse_death
		image_index = floor(timer/5) mod image_number
		if timer >= image_number * 5{
			image_alpha -= 0.1
			image_index = image_number - 1
		}
		break
}


timer ++

// 透明度处理
if (image_alpha <= 0 && state == BOSS_STATE.DEATH) {
	instance_destroy();
}

var zombie_grid = get_grid_position_from_world(x, y);

// 更新僵尸的网格位置和深度
var base_depth = -10 - (zombie_grid.row * 45) - (zombie_grid.col * 5);
depth = base_depth - 4.5; // 僵尸比植物稍微靠后一点（在护罩外侧和咖啡豆之间）

// 保持网格位置更新
grid_col = zombie_grid.col;
grid_row = zombie_grid.row;