if global.is_paused{
	exit
}

if flash_value > 0 {
	flash_value -= 10
}

// 初始入场：从地图右侧（第 10 列，随机行）出现
if !appear{
	var enemy_row = irandom_range(0, global.grid_rows - 1)
	var enemy_pos = get_world_position_from_grid(10, enemy_row)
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
	global.save_data.player.gold += 3000
	timer = 0;
	state = BOSS_STATE.DEATH;
	target_plant = noone;
	with obj_battle{
		if boss_count <= 1 && current_wave >= total_wave - 1{
			timer_pause = true
		}
	}
}

switch state{
	case BOSS_STATE.IDLE:
		sprite_index = spr_ice_giant_mouse_idle
		if hp > maxhp * hurt_rate{
			image_index = floor(timer / 5) mod 10
		}
		else{
			image_index = floor(timer / 5) mod 10 + 10
		}
		var _idle_wait = wait_time
		if skill2_phase == 1{
			// 技能2两段之间只做很短的停顿
			_idle_wait = 30
		}
		if timer >= _idle_wait{
			timer = 0
			state = BOSS_STATE.DISAPPEAR
		}
		break
		
	case BOSS_STATE.APPEAR:
		sprite_index = spr_ice_giant_mouse_idle
		if hp > maxhp * hurt_rate{
			image_index = floor(timer / 5) mod 10
		}
		else{
			image_index = floor(timer / 5) mod 10 + 10
		}
		if timer >= 10 * 5 - 1{
			timer = 0
			if skill2_phase == 1{
				// 技能2第二次落点：再次释放加强版技能2（不推进技能循环计数）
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
		sprite_index = spr_ice_giant_mouse_skill_1
		if hp > maxhp * hurt_rate{
			image_index = floor(timer / 5) mod 21
		}
		else{
			image_index = floor(timer / 5) mod 21 + 21
		}
		
		// 砸地瞬间（第 10 帧）：随机摧毁 5 个格子上的卡片，并在这些格子上生成冰刺障碍物
		if timer == 10 * 5{
			var _s1_cells = []
			for (var _s1_c = 0; _s1_c < global.grid_cols; _s1_c++){
				for (var _s1_r = 0; _s1_r < global.grid_rows; _s1_r++){
					var _s1_list = ds_grid_get(global.grid_plants, _s1_c, _s1_r);
					var _s1_has_card = false;
					for (var _s1_i = 0; _s1_i < ds_list_size(_s1_list); _s1_i++){
						var _s1_plant = ds_list_find_value(_s1_list, _s1_i);
						if (instance_exists(_s1_plant)
						&& _s1_plant.plant_id != "player"
						&& _s1_plant.plant_type != "coffee"
						&& !_s1_plant.invincible
						&& _s1_plant.plant_id != "cotton_candy"
						&& _s1_plant.plant_id != "soda_bubble"){
							_s1_has_card = true;
							break;
						}
					}
					if _s1_has_card{
						array_push(_s1_cells, {col: _s1_c, row: _s1_r});
					}
				}
			}
			var _s1_pick_count = min(5, array_length(_s1_cells));
			repeat (_s1_pick_count){
				var _s1_idx = irandom(array_length(_s1_cells) - 1);
				var _s1_cell = _s1_cells[_s1_idx];
				array_delete(_s1_cells, _s1_idx, 1);
				// 摧毁该格所有可摧毁卡片
				with (obj_card_parent){
					if grid_col == _s1_cell.col && grid_row == _s1_cell.row
					&& plant_id != "player" && plant_type != "coffee" && !invincible
					&& plant_id != "cotton_candy" && plant_id != "soda_bubble"{
						if hp >= max_hp{
							obj_task_manager.card_loss++;
						}
						instance_destroy();
					}
				}
				// 在对应格子上生成冰刺障碍物（贴图原点底部对齐格子底边）
				var _s1_spike_pos = get_world_position_from_grid(_s1_cell.col, _s1_cell.row);
				instance_create_depth(_s1_spike_pos.x, _s1_spike_pos.y + 30, -100, obj_ice_giant_mouse_ice_spike);
			}
		}
		
		if timer >= 21 * 5 - 1{
			timer = 0
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.SKILL2:
		sprite_index = spr_ice_giant_mouse_skill_2
		if hp > maxhp * hurt_rate{
			image_index = floor(timer / 5) mod 18
		}
		else{
			image_index = floor(timer / 5) mod 18 + 18
		}
		
		// 施法瞬间（第 8 帧）：在身前一列的上面一行、下面一行各生成一个向左移动的雪卷风
		if timer == 8 * 5{
			var _s2_grid = get_grid_position_from_world(x, y);
			var _s2_front_col = _s2_grid.col - 1;
			if _s2_front_col >= 0 && _s2_front_col < global.grid_cols{
				var _s2_enhanced = (skill2_phase == 1);
				for (var _s2_dr = -1; _s2_dr <= 1; _s2_dr += 2){
					var _s2_row = _s2_grid.row + _s2_dr;
					if _s2_row >= 0 && _s2_row < global.grid_rows{
						var _s2_devil = instance_create_depth(0, 0, -750, obj_ice_giant_mouse_snow_devil);
						_s2_devil.col = _s2_front_col;
						_s2_devil.row = _s2_row;
						_s2_devil.x_speed = -1;
						_s2_devil.y_speed = 0;
						_s2_devil.enhanced = _s2_enhanced;
					}
				}
			}
		}
		
		if timer >= 18 * 5 - 1{
			timer = 0
			if skill2_phase == 0{
				// 第一段结束：稍后再次移动到随机行第 7 列释放加强版
				skill2_phase = 1;
			}
			else{
				// 第二段结束：恢复常规 1-2-3 循环
				skill2_phase = 0;
			}
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.SKILL3:
		sprite_index = spr_ice_giant_mouse_skill_3
		if hp > maxhp * hurt_rate{
			image_index = floor(timer / 5) mod 18
		}
		else{
			image_index = floor(timer / 5) mod 18 + 18
		}
		
		// 爆发瞬间（第 10 帧）：摧毁以身前一格为中心 3*3 范围内的所有卡片，被摧毁过卡片的格子生成冰路障
		if timer == 10 * 5{
			var _s3_grid = get_grid_position_from_world(x, y);
			var _s3_center_col = _s3_grid.col - 1;
			var _s3_center_row = _s3_grid.row;
			for (var _s3_dc = -1; _s3_dc <= 1; _s3_dc++){
				for (var _s3_dr3 = -1; _s3_dr3 <= 1; _s3_dr3++){
					var _s3_col = _s3_center_col + _s3_dc;
					var _s3_row = _s3_center_row + _s3_dr3;
					if _s3_col < 0 || _s3_col >= global.grid_cols || _s3_row < 0 || _s3_row >= global.grid_rows{
						continue;
					}
					skill_hit_flag = false;
					with (obj_card_parent){
						if grid_col == _s3_col && grid_row == _s3_row
						&& plant_id != "player" && plant_type != "coffee" && !invincible
						&& plant_id != "cotton_candy" && plant_id != "soda_bubble"{
							other.skill_hit_flag = true;
							if hp >= max_hp{
								obj_task_manager.card_loss++;
							}
							instance_destroy();
						}
					}
					if skill_hit_flag{
						var _s3_barrier_pos = get_world_position_from_grid(_s3_col, _s3_row);
						instance_create_depth(_s3_barrier_pos.x, _s3_barrier_pos.y + 38, -100, obj_ice_giant_mouse_ice_barrier);
					}
				}
			}
		}
		
		if timer >= 18 * 5 - 1{
			timer = 0
			state = BOSS_STATE.IDLE
		}
		break
		
	case BOSS_STATE.DISAPPEAR:
		// 移动使用跳跃动画：13 帧为一轮（13*5 帧完成一次完整跳跃，比模板的 180 帧更短）
		sprite_index = spr_ice_giant_mouse_move
		if hp > maxhp * hurt_rate{
			image_index = min(12, floor(timer / 5))
		}
		else{
			image_index = min(12, floor(timer / 5)) + 13
		}
		
		if timer == 1{
			var _mv_col = 9;
			var _mv_row = irandom_range(0, global.grid_rows - 1);
			if skill2_phase == 1{
				// 技能2第二次移动：2-6 行随机行第 7 列
				_mv_col = 7;
				_mv_row = irandom_range(1, global.grid_rows - 2);
			}
			else if skill_count == 1{
				// 技能2首次移动：2-6 行随机行第 7 列
				_mv_col = 7;
				_mv_row = irandom_range(1, global.grid_rows - 2);
			}
			else if skill_count == 2{
				// 技能3：2-6 行随机行第 5 列
				_mv_col = 5;
				_mv_row = irandom_range(1, global.grid_rows - 2);
			}
			// 其余为技能1：随机行第 9 列
			var _mv_pos = get_world_position_from_grid(_mv_col, _mv_row);
			// 与既有 BOSS 口径一致：x - 90 后，传入 N 本体实际落在 1 基第 N 列
			jump_start_x = x;
			jump_start_y = y;
			jump_target_x = _mv_pos.x - 90;
			jump_target_y = _mv_pos.y + 30;
		}
		
		if timer >= 1 && timer <= jump_duration{
			var _jump_t = timer / jump_duration;
			x = lerp(jump_start_x, jump_target_x, _jump_t);
			// 抛物线：线性插值叠加一个向上的正弦弧
			y = lerp(jump_start_y, jump_target_y, _jump_t) - sin(_jump_t * pi) * jump_height;
		}
		
		if timer == jump_duration{
			x = jump_target_x;
			y = jump_target_y;
			timer = 0;
			state = BOSS_STATE.APPEAR;
		}
		break
		
	case BOSS_STATE.DEATH:
		sprite_index = spr_ice_giant_mouse_death
		image_index = min(7, floor(timer / 5))
		if timer >= 8 * 5{
			image_alpha -= 0.1
			image_index = 7
		}
		break
}


timer ++

// 透明度处理
if (image_alpha <= 0 && state == BOSS_STATE.DEATH) {
	instance_destroy();
}

var zombie_grid = get_grid_position_from_world(x, y);

// 更新网格位置和深度
var base_depth = -10 - (zombie_grid.row * 45) - (zombie_grid.col * 5);
depth = base_depth - 4.5;

grid_col = zombie_grid.col;
grid_row = zombie_grid.row;