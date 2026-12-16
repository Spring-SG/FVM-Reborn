if global.is_paused{
	exit
}

var grid_pos = get_grid_position_from_world(x,y)

// ---- 存活时把所在格子标成障碍格（参考 obj_barrier），死亡/退场时在 Destroy 里还原 ----
// 这段必须放在本次 Step 里所有 instance_destroy() 之前，且墓碑不会位移，直接占格。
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

if flash_value > 0{
	flash_value -= 10
}

timer++

if state == "appear"{
	image_index = floor(timer/5)
	if timer >= 6*5 - 1{
		timer = 0
		state = "anim"
	}
}
else if state == "anim"{
	image_index = 6 + (floor(timer/5) mod 12)
	clear_timer ++
	if clear_timer >= 60*60{
		hp = 0
	}
}
else if state == "death"{
	image_alpha -= 0.1
}

if hp <= 0 && state != "death"{
	state = "death"
	timer = 0
}

if image_alpha <= 0 && hp <= 0{
	instance_destroy()
}

var zombie_grid = get_grid_position_from_world(x, y)

// 更新网格位置和深度
var base_depth = -10 - (zombie_grid.row * 45) - (zombie_grid.col * 5);
depth = base_depth;

grid_col = zombie_grid.col;
grid_row = zombie_grid.row;