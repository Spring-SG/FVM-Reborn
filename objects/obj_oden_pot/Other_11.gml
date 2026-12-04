if shape < 2{
	var inst = instance_create_depth(x+50,y-75,depth-500,obj_coffeepot_bullet)
	global.audio.play(snd_coffee_pot_attack,0,0)
	inst.damage = atk
	inst.move_speed = 0
	inst.shape = shape
	inst.row = grid_row
	inst.start_col = grid_col
	inst.sprite_index = spr_odenpot_bullet
	if shape == 1{
		inst.sprite_index = spr_odenpot_bullet_1
	}
	
	var inst2 = instance_create_depth(x,y-95,depth-500,obj_odenpot_bullet_vertical)
	global.audio.play(snd_coffee_pot_attack,0,0)
	inst2.damage = atk
	inst2.move_speed = 0
	inst2.shape = shape
	inst2.row = grid_row
	inst2.start_col = grid_col
	inst2.sprite_index = spr_odenpot_bullet
	inst2.image_angle = 90
	if shape == 1{
		inst2.sprite_index = spr_odenpot_bullet_1
	}
	
	var inst3 = instance_create_depth(x,y-45,depth-500,obj_odenpot_bullet_vertical)
	global.audio.play(snd_coffee_pot_attack,0,0)
	inst3.damage = atk
	inst3.move_speed = 0
	inst3.shape = shape
	inst3.row = grid_row
	inst3.start_col = grid_col
	inst3.sprite_index = spr_odenpot_bullet
	inst3.image_angle = -90
	if shape == 1{
		inst3.sprite_index = spr_odenpot_bullet_1
	}
}
else{
	// shape2：范围伤害在这里直接结算，子弹只负责播动画（不再走逐帧精确碰撞遮罩）
	// 范围：所有行中本体左右 100 像素内的敌人，或本行左右 10 格内的敌人
	var _px_range = 100
	var _cell_range = 10 * global.grid_cell_size_x
	with(obj_enemy_parent){
		if (hp > 0 && can_hit(other.target_type,target_type) && ((abs(x - other.x) <= _px_range) || (grid_row == other.grid_row && abs(x - other.x) <= _cell_range))){
			global.audio.play(hit_sound,0,0)
			damage_amount = other.atk
			damage_type = "pierce"
			event_user(0)
		}
	}
	
	var inst4 = instance_create_depth(x,y-45,depth-500,obj_odenpot_bullet_vertical)
	global.audio.play(snd_coffee_pot_attack,0,0)
	inst4.damage = atk
	inst4.move_speed = 0
	inst4.shape = shape
	inst4.row = grid_row
	inst4.start_col = grid_col
	inst4.sprite_index = spr_odenpot_bullet_2
}