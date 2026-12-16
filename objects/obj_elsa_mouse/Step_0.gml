if global.is_paused{
	exit
}

if flash_value > 0 {
	flash_value -= 10
}

// 首次出场：必定在 4 行 5 列（1 基）出场
// x-90 口径 → 列下标传 5 本体落在 1 基第 5 列，行下标 3 = 第 4 行
if !appear{
	var enemy_pos = get_world_position_from_grid(5,3)
	x = enemy_pos.x - 90
	y = enemy_pos.y + 30
	image_xscale = 1.8
	image_yscale = 1.8
	image_alpha = 1
	timer = 0
	state = BOSS_STATE.APPEAR
	appear = true
}

// 死亡处理
if (hp <= 0 && state != BOSS_STATE.DEATH) {
	global.save_data.player.gold += 1000
	timer = 0;
	state = BOSS_STATE.DEATH;
	target_plant = noone;  // 清除攻击目标
	with obj_battle{
		if boss_count <= 1 && current_wave >= total_wave - 1{
			timer_pause = true
		}
	}
}

switch state{
	case BOSS_STATE.IDLE:
		sprite_index = spr_elsa_mouse_idle
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod idle_anim_frames
		}
		else{
			image_index = floor(timer/5) mod idle_anim_frames + idle_anim_frames
		}
		// 技能2 两段之间只做短暂停顿
		var _idle_wait = wait_time
		if skill2_phase == 1{
			_idle_wait = 30
		}
		if timer >= _idle_wait{
			timer = 0
			state = BOSS_STATE.DISAPPEAR
		}
		break

	case BOSS_STATE.APPEAR:
		sprite_index = spr_elsa_mouse_appear
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod appear_anim_frames
		}
		else{
			image_index = floor(timer/5) mod appear_anim_frames + appear_anim_frames
		}
		if timer == appear_anim_frames * 5 - 1{
			timer = 0
			// 技能切换：按 skill_count 决定下一个技能
			if skill2_phase == 1{
				// 技能2 第二段：继续释放技能2，不推进循环
				state = BOSS_STATE.SKILL2
			}
			else if skill_count == 0{
				state = BOSS_STATE.SKILL1
				skill_count = 1
			}
			else if skill_count == 1{
				state = BOSS_STATE.SKILL2
				skill_count = 2
			}
			else{
				state = BOSS_STATE.SKILL3
				skill_count = 0
			}
			break
		}
		break

	case BOSS_STATE.SKILL1:
		sprite_index = spr_elsa_mouse_skill_1
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod skill1_anim_frames
		}
		else{
			image_index = floor(timer/5) mod skill1_anim_frames + skill1_anim_frames
		}

		if timer == skill1_cast_time{
			// 收集所有还有可摧毁卡片的格子
			var _s1_cells = []
			for (var _s1_c = 0; _s1_c < global.grid_cols; _s1_c++){
				for (var _s1_r = 0; _s1_r < global.grid_rows; _s1_r++){
					var _s1_list = ds_grid_get(global.grid_plants, _s1_c, _s1_r)
					var _s1_has_card = false
					for (var _s1_i = 0; _s1_i < ds_list_size(_s1_list); _s1_i++){
						var _s1_plant = ds_list_find_value(_s1_list, _s1_i)
						if (instance_exists(_s1_plant)
						&& _s1_plant.plant_id != "player"
						&& _s1_plant.plant_type != "coffee"
						&& !_s1_plant.invincible
						&& _s1_plant.plant_id != "cotton_candy"
						&& _s1_plant.plant_id != "soda_bubble"){
							_s1_has_card = true
							break
						}
					}
					if _s1_has_card{
						array_push(_s1_cells, {col: _s1_c, row: _s1_r})
					}
				}
			}
			var _s1_pick_count = min(skill1_destroy_count, array_length(_s1_cells))
			repeat (_s1_pick_count){
				var _s1_idx = irandom(array_length(_s1_cells) - 1)
				var _s1_cell = _s1_cells[_s1_idx]
				array_delete(_s1_cells, _s1_idx, 1)
				with (obj_card_parent){
					if grid_col == _s1_cell.col && grid_row == _s1_cell.row
					&& plant_id != "player" && plant_type != "coffee" && !invincible
					&& plant_id != "cotton_candy" && plant_id != "soda_bubble"{
						if hp >= max_hp{
							obj_task_manager.card_loss++
						}
						instance_destroy()
					}
				}
				var _s1_eff_pos = get_world_position_from_grid(_s1_cell.col, _s1_cell.row)
				instance_create_depth(_s1_eff_pos.x, _s1_eff_pos.y, -800, obj_elsa_mouse_skill_1_bullet)
			}
		}

		if timer >= skill1_anim_frames * 5 - 1{
			timer = 0
			state = BOSS_STATE.IDLE
		}
		break

	case BOSS_STATE.SKILL2:
		sprite_index = spr_elsa_mouse_skill_2
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod skill2_anim_frames
		}
		else{
			image_index = floor(timer/5) mod skill2_anim_frames + skill2_anim_frames
		}

		// 4 轮齐射：每轮向以自身为中心的三行各发射 1 发技能2子弹
		for (var _s2_v = 0; _s2_v < array_length(skill2_cast_times); _s2_v++){
			if timer == skill2_cast_times[_s2_v]{
				var _s2_center_row = clamp(grid_row, 0, global.grid_rows - 1)
				for (var _s2_dr = -1; _s2_dr <= 1; _s2_dr++){
					var _s2_target_row = _s2_center_row + _s2_dr
					if _s2_target_row < 0 || _s2_target_row >= global.grid_rows{
						continue
					}
					var _s2_row_y = get_world_position_from_grid(0, _s2_target_row).y
					var _s2_bullet = instance_create_depth(x - 70, _s2_row_y - 15, depth - 1, obj_elsa_mouse_skill_2_bullet)
					_s2_bullet.row = _s2_target_row
					_s2_bullet.damage = skill2_damage
					_s2_bullet.move_speed = skill2_bullet_speed
				}
			}
		}

		if timer >= skill2_anim_frames * 5 - 1{
			timer = 0
			if skill2_phase == 0{
				// 第一段结束：稍后再次移动到随机行第 10 列释放第二段
				skill2_phase = 1
			}
			else{
				// 第二段结束：恢复常规 1-2-3 循环
				skill2_phase = 0
			}
			state = BOSS_STATE.IDLE
		}
		break

	case BOSS_STATE.SKILL3:
		sprite_index = spr_elsa_mouse_skill_3
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod skill3_anim_frames
		}
		else{
			image_index = floor(timer/5) mod skill3_anim_frames + skill3_anim_frames
		}

		if timer == skill3_cast_time{
			var _s3_col_x = get_world_position_from_grid(skill3_bullet_col, 0).x
			// 本列第 1 行（0 基 0）：先向下移动到第 4 行，再向左上
			var _s3_top_y = get_world_position_from_grid(skill3_bullet_col, 0).y
			var _s3_top = instance_create_depth(_s3_col_x, _s3_top_y, -750, obj_elsa_mouse_skill_3_bullet)
			_s3_top.col_f = skill3_bullet_col
			_s3_top.row_f = 0
			_s3_top.target_row = skill3_row
			_s3_top.move_dir = -1
			// 本列第 7 行（0 基 grid_rows-1）：先向上移动到第 4 行，再向左下
			var _s3_bottom_row = global.grid_rows - 1
			var _s3_bottom_y = get_world_position_from_grid(skill3_bullet_col, _s3_bottom_row).y
			var _s3_bottom = instance_create_depth(_s3_col_x, _s3_bottom_y, -750, obj_elsa_mouse_skill_3_bullet)
			_s3_bottom.col_f = skill3_bullet_col
			_s3_bottom.row_f = _s3_bottom_row
			_s3_bottom.target_row = skill3_row
			_s3_bottom.move_dir = 1
		}

		if timer >= skill3_anim_frames * 5 - 1{
			timer = 0
			state = BOSS_STATE.IDLE
		}
		break

	case BOSS_STATE.DISAPPEAR:
		// 移动动画（10 正常 + 10 受伤）
		sprite_index = spr_elsa_mouse_move
		if hp > maxhp * hurt_rate{
			image_index = floor(timer/5) mod move_anim_frames
		}
		else{
			image_index = floor(timer/5) mod move_anim_frames + move_anim_frames
		}
		if timer == 1{
			var _mv_pos = {}
			if skill2_phase == 1{
				// 技能2 第二段：2-6 行随机行第 10 列
				_mv_pos = get_world_position_from_grid(skill2_col, irandom_range(skill2_row_min, skill2_row_max))
			}
			else if skill_count == 1{
				// 技能2 第一段：2-6 行随机行第 10 列
				_mv_pos = get_world_position_from_grid(skill2_col, irandom_range(skill2_row_min, skill2_row_max))
			}
			else if skill_count == 2{
				// 技能3：第 4 行第 8 列
				_mv_pos = get_world_position_from_grid(skill3_col, skill3_row)
			}
			else{
				// 技能1（已进行过技能循环）：第 4 行第 5 列
				_mv_pos = get_world_position_from_grid(5, 3)
			}
			// 与既有 BOSS 口径一致：x-90 后，传 N 本体实际落在 1 基第 N 列
			mv_target_x = _mv_pos.x - 90
			mv_target_y = _mv_pos.y + 30
			x_move_speed = (mv_target_x - x)/180
			y_move_speed = (mv_target_y - y)/180
		}
		if timer >= 1 && timer <= 180{
			x += x_move_speed
			y += y_move_speed
		}
		if timer == 180{
			x = mv_target_x
			y = mv_target_y
			timer = 0
			state = BOSS_STATE.APPEAR
		}
		break

	case BOSS_STATE.DEATH:
		sprite_index = spr_elsa_mouse_death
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