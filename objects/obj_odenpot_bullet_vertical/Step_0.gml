if global.is_paused{
	image_speed = 0
	exit
}
else{
	image_speed = 1
}
attack_timer ++
//x += move_speed
// shape2 的伤害已由 obj_oden_pot 的用户事件 1 直接结算，这里跳过碰撞判定，只播动画
if attack_timer == 2 && shape < 2{
	with obj_enemy_parent{
		if place_meeting(x,y,other){

			if hp > 0 and ((other.shape < 2 && abs(other.row - grid_row)<=4)||(other.shape >= 2 && (grid_row == other.row || abs(x-other.x)<=150)))  and can_hit(other.target_type,target_type){
				global.audio.play(hit_sound,0,0)
				damage_amount = other.damage
				damage_type = other.damage_type
				event_user(0)
					
			}
			
		}
	}
}
if shape>=2{
	sprite_index = spr_odenpot_bullet_2
}
if x > 2200 or y > 1200 or x < 0 or y < 0{
	instance_destroy()
}