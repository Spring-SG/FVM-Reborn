if global.is_paused{
	exit
}

var grid_pos = get_grid_position_from_world(x,y)

// ---- 存活时把所在格子标成障碍格（参考 obj_barrier），死亡/退场时在 Destroy 里还原 ----
// 这段必须放在本次 Step 里所有 instance_destroy() 之前。instance_destroy() 之后本次 Step
// 仍会继续执行，若事后再写回 "obstacle"，Destroy 里刚还原好的地形就再也没人还原了，
// 该格子会永久变成障碍。
// 棺材在 appear 里会往下沉（y_speed=2，30 帧共 +60px，落点是格心下方 20px，仍是同一格），
// 所以等落地（state 不再是 appear）再占格。
if !grid_claimed && state != "appear"{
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
	image_index = 0
	image_alpha += 0.034
	y += y_speed
	if timer >= 6*5{
		timer = 0
		state = "anim"
	}
}
else if state == "anim"{
	image_index = floor(timer/5)
	if timer >= 24*5 - 1{
		instance_create_depth(x-30,y,-200,obj_mummy_mouse)
		timer = 0
		state = "idle"
	}
}
else if state == "idle"{
	if hp > hurt_rate * maxhp{
		image_index = 24
	}
	else{
		image_index = 25
	}
}
else if state == "death"{
	image_index = floor(timer/5) + 25
	if timer >= 8*5 - 1{
		timer = 40
		image_alpha -= 0.1
	}
}

if hp <= 0 && state != "death"{
	state = "death"
	timer = 0
}

if image_alpha <= 0 && hp <= 0{
	instance_destroy()
}


var zombie_grid = get_grid_position_from_world(x, y);

// 更新僵尸的网格位置和深度

var base_depth = -10 - (zombie_grid.row * 45) - (zombie_grid.col * 5);
depth = base_depth ; // 僵尸比植物稍微靠后一点（在护罩外侧和咖啡豆之间）

// 保持网格位置更新

grid_col = zombie_grid.col;
grid_row = zombie_grid.row;