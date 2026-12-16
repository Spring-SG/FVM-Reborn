if global.is_paused{
	exit
}

var grid_pos = get_grid_position_from_world(x, y)

// ---- 存活时把所在格子标成障碍格（参考 obj_barrier），消失时在 Destroy 里还原 ----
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

// 深度
if obstacle_col >= 0 && obstacle_row >= 0{
	depth = -10 - (obstacle_row * 45) - (obstacle_col * 5);
}

timer ++
if timer >= lifetime{
	instance_destroy();
}