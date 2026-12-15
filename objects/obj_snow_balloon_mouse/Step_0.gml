// Inherit the parent event
if global.is_paused{
	exit
}

if (hp <= 0) {
	sprite_index = spr_snow_balloon_mouse_land
	if state != ENEMY_STATE.DEAD{
	    timer = 0;
	    state = ENEMY_STATE.DEAD;
	}
    target_plant = noone;  // 清除攻击目标
}
event_inherited();

// 飞到第 7 列（下标 6）时扔出一次冰冻子弹，随后切换到 act 精灵，此后不再投掷
if !thrown && state == ENEMY_STATE.APPEAR && hp > 0 && grid_col <= 6{
	state = ENEMY_STATE.DIG
	timer = 0
	anim_timer = 0
	sprite_index = spr_snow_balloon_mouse_throw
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

if hp > 0 && state != ENEMY_STATE.DEAD{
	if state == ENEMY_STATE.APPEAR{
		anim_timer++
		x -= current_move_speed * move_speed_modify
		image_index = floor(anim_timer/flash_speed) mod 6
		if hp <= (maxhp-helmet_hp) || x <= global.grid_offset_x + 150{
			state = ENEMY_STATE.ACTING
			sprite_index = spr_snow_balloon_mouse_drop
			anim_timer = 0
		}
	}
	if state == ENEMY_STATE.ACTING{
		target_type = "normal"
		anim_timer++
		image_index = floor(anim_timer/flash_speed) mod 9
		// 与飞行路障鼠一致：下降过程中逐帧落回地面（减速时下落也减半）
		y += 1
		if is_slowdown{
			y -= 0.5
		}
		if anim_timer >= flash_speed * 9 - 1{
			state = ENEMY_STATE.NORMAL
			sprite_index = spr_snow_balloon_mouse_land
			move_speed = 0.3
			anim_timer = 0
			helmet_hp = 0
		}
	}
	if state == ENEMY_STATE.DIG{
		anim_timer++
		image_index = floor(anim_timer/flash_speed) mod 8
		if anim_timer == flash_speed * 5{
			var bullet_inst = instance_create_depth(x-20,y-100,-800,obj_snow_balloon_mouse_bullet)
			bullet_inst.target_col = grid_col
			bullet_inst.target_row = grid_row
		}
		if anim_timer >= flash_speed * 8 - 1{
			thrown = true
			state = ENEMY_STATE.APPEAR
			sprite_index = spr_snow_balloon_mouse_act
			anim_timer = 0
		}
	}
}