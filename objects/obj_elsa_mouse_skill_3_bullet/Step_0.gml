if global.is_paused{
	exit
}

// 逻辑位置 → 世界坐标：贴图原点在底部中央，底边对齐所在格底部（同雪卷风/旋风口径）
x = global.grid_offset_x + (col_f + 0.5) * global.grid_cell_size_x
y = global.grid_offset_y + (row_f + 0.9) * global.grid_cell_size_y

// 6 帧循环旋转动画
timer ++
anim_timer ++
if anim_timer >= anim_delay{
	anim_timer = 0
	image_index = (image_index + 1) mod sprite_get_number(sprite_index)
}

if state == "appear"{
	image_alpha += 0.1
	if image_alpha >= 1{
		image_alpha = 1
		state = "move"
	}
}
else if state == "move"{
	if move_phase == 0{
		var _b3_row_dir = sign(target_row - row_f)
		if _b3_row_dir == 0{
			_b3_row_dir = 1
		}
		row_f += _b3_row_dir * vertical_speed
		if (target_row - row_f) * _b3_row_dir <= 0{
			row_f = target_row
			move_phase = 1
		}
	}
	else{
		col_f -= diag_col_speed
		row_f += move_dir * diag_row_speed
	}

	// 摧毁当前经过格子上的全部卡片
	var _b3_gc = floor(col_f)
	var _b3_gr = floor(row_f)
	if _b3_gc >= 0 && _b3_gc < global.grid_cols && _b3_gr >= 0 && _b3_gr < global.grid_rows{
		with (obj_card_parent){
			if grid_col == _b3_gc && grid_row == _b3_gr
			&& plant_id != "player" && plant_type != "coffee" && !invincible
			&& plant_id != "cotton_candy" && plant_id != "soda_bubble"{
				if hp >= max_hp{
					obj_task_manager.card_loss++
				}
				instance_destroy()
			}
		}
	}

	// 移出地图后进入淡出
	if _b3_gc < 0 || _b3_gc >= global.grid_cols || _b3_gr < 0 || _b3_gr >= global.grid_rows{
		state = "disappear"
	}
}
else if state == "disappear"{
	image_alpha -= 0.05
	if image_alpha <= 0{
		instance_destroy()
	}
}