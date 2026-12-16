// Inherit the parent event
if global.is_paused{
	exit
}

// 死亡：摧毁自身所在格的卡片（非无敌、非玩家、非咖啡类）；墓碑等死亡动画播到碎裂后再召唤
if hp <= 0 && state != ENEMY_STATE.DEAD{
	if !death_cards_cleared{
		death_cards_cleared = true
		with (obj_card_parent) {
			if grid_col == other.grid_col && grid_row == other.grid_row
				&& !invincible && plant_id != "player" && plant_type != "coffee" {
				if hp >= max_hp {
					obj_task_manager.card_loss++
				}
				instance_destroy()
			}
		}
	}
	state = ENEMY_STATE.DEAD
	timer = 0
	target_plant = noone
}

event_inherited();

// 死亡动画共 22 帧：第 18 帧起尸体已碎裂成冰渣，此时再让墓碑出现，避免尸体遮挡墓碑动画
if state == ENEMY_STATE.DEAD && hp <= 0 && !grave_spawned && floor(timer / flash_speed) >= 18{
	grave_spawned = true
	var _grave_pos = get_world_position_from_grid(grid_col, grid_row)
	instance_create_depth(_grave_pos.x, _grave_pos.y + 38, depth - 1, obj_snow_giant_mouse_grave)
}

if is_frozen || is_stun || scare_timer > 0{
	exit
}

if state == ENEMY_STATE.ATTACK{
	state = ENEMY_STATE.ACTING
	timer = 0
}

var current_move_speed = 0
if is_slowdown{
	flash_speed = 12
	current_move_speed = move_speed / 2
}
else{
	flash_speed = 6
	current_move_speed = move_speed
}

if state == ENEMY_STATE.ACTING{
	if (hp/maxhp  > hurt_rate) {
		image_index = (floor(timer / flash_speed) mod attack_anim + move_anim * 2);
	} else {
		image_index = (floor(timer / flash_speed) mod attack_anim + move_anim * 2 + attack_anim);
	}
	if timer == 10 * flash_speed{
		if instance_exists(target_plant){
			with target_plant{
				if !invincible{
					hp -= 900
					event_user(2)
				}
			}
		}
	}
	if timer >= attack_anim * flash_speed -1{
		state = ENEMY_STATE.NORMAL
		timer = 0
	}
}