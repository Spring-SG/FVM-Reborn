if global.is_paused{
	exit
}

var zombie_grid = get_grid_position_from_world(x,y)

if flash_value > 0{
	flash_value -= 10
}

timer++

if state == "anim"{
	// 前 7 帧滚动动画
	image_index = floor(timer/5) mod 7
	// 向左滚动，到达第 6 列（下标 5）后停住不再前进
	var _stop_x = get_world_position_from_grid(5,zombie_grid.row).x
	if x > _stop_x{
		x -= move_speed
		if x < _stop_x{
			x = _stop_x
		}
		if x <= _stop_x{
			state = "idle"
			timer = 0
		}
	}
	else{
		state = "idle"
		timer = 0
	}
}
else if state == "idle"{
	// 静止待机动画：第 8-19 帧普通、第 20-31 帧受损
	if hp > hurt_rate * maxhp{
		image_index = 7 + (floor(timer/5) mod 12)
	}
	else{
		image_index = 19 + (floor(timer/5) mod 12)
	}
}
else if state == "death"{
	var _frame = 31 + floor(timer/5)
	if _frame > 40{
		_frame = 40
	}
	image_index = _frame
	if timer >= 10*5 - 2{
		timer = 55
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

// 碾压碰到的全部卡片（非无敌、非玩家、非咖啡类）
with (obj_card_parent) {
	var dx = x - other.x;
	if (grid_row == zombie_grid.row && dx <= 0 && dx > -other.attack_range
		&& !invincible && plant_id != "player" && plant_type != "coffee") {
		if hp >= max_hp{
			obj_task_manager.card_loss++
		}
		instance_destroy()
	}
}

// 更新僵尸的网格位置和深度
var base_depth = -10 - (zombie_grid.row * 45) - (zombie_grid.col * 5);
depth = base_depth;

grid_col = zombie_grid.col;
grid_row = zombie_grid.row;