if global.is_paused{
	exit
}

var grid_pos = get_grid_position_from_world(x, y)

// ---- 存活时把所在格子标成障碍格（逻辑参考 obj_barrier），退场时在 Destroy 里还原 ----
// 占格代码必须写在本次 Step 所有 instance_destroy() 之前
if !grid_claimed{
	if grid_pos.col >= 0 && grid_pos.col < global.grid_cols && grid_pos.row >= 0 && grid_pos.row < global.grid_rows{
		if global.grid_terrains[grid_pos.row][grid_pos.col].type != "obstacle"{
			current_grid_type = global.grid_terrains[grid_pos.row][grid_pos.col].type
			global.grid_terrains[grid_pos.row][grid_pos.col].type = "obstacle"
		}
		obstacle_col = grid_pos.col
		obstacle_row = grid_pos.row
		grid_claimed = true
	}
}

// 更新网格位置和深度
var base_depth = -10 - (grid_pos.row * 45) - (grid_pos.col * 5);
depth = base_depth;
grid_col = grid_pos.col;
grid_row = grid_pos.row;

if flash_value > 0{
	flash_value -= 10
}

timer ++

if state == "appear"{
	// 冰刺冒出：帧 0-6
	image_index = min(6, floor(timer / 5))
	if timer >= 7 * 5 - 1{
		timer = 0
		state = "anim"
		// 冰刺成形时摧毁本格卡片（同 obj_barrier）
		with obj_card_parent{
			if grid_col == other.grid_col && grid_row == other.grid_row
			&& plant_id != "player" && plant_type != "coffee"
			&& !invincible && plant_id != "cotton_candy" && plant_id != "soda_bubble"{
				if hp >= max_hp{
					obj_task_manager.card_loss++;
				}
				instance_destroy();
			}
		}
	}
}
else if state == "anim"{
	// 冰刺驻留：帧 7-11 循环
	image_index = 7 + (floor(timer / 5) mod 5)
	clear_timer ++
	// 30 秒后自杀
	if clear_timer >= 30 * 60{
		hp = 0
	}
}
else if state == "death"{
	// 冰刺碎裂：帧 12-17
	image_index = 12 + min(5, floor(timer / 5))
	if timer >= 6 * 5{
		instance_destroy();
	}
}

if hp <= 0 && state != "death"{
	state = "death"
	timer = 0
}