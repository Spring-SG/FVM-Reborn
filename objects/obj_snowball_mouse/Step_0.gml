if global.is_paused{
	exit
}

if hp <= 0 && state != ENEMY_STATE.DEAD{
	state = ENEMY_STATE.DEAD
	timer = 0
	sprite_index = spr_snowball_mouse
}

// Inherit the parent event
event_inherited();

if is_frozen || is_stun || is_scare{
	exit
}

// 固定在第 10 列（下标 9）出场，立即播放 act 动画并扔出一个雪球
if state == ENEMY_STATE.APPEAR{
	var target_pos = get_world_position_from_grid(9,grid_row)
	if x != target_pos.x+10{
		x = target_pos.x+10
	}
	if hp <= 0{
		timer = 0
		sprite_index = spr_snowball_mouse
		state = ENEMY_STATE.DEAD
	}
	anim_timer++
	image_index = floor(anim_timer/flash_speed) mod 7
	if !thrown && anim_timer == flash_speed * 4 - 1{
		thrown = true
		instance_create_depth(x-80, y, -200, obj_snowball_mouse_ball)
	}
	if anim_timer >= flash_speed * 7 - 1{
		timer = 0
		state = ENEMY_STATE.NORMAL
		sprite_index = spr_snowball_mouse
	}
}