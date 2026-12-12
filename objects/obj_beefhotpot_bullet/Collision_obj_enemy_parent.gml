if global.is_paused{
	exit
}
if attack_timer mod 12 == 1{
	if other.hp > 0 and row == other.grid_row and can_hit(target_type,other.target_type) and
	((shape <= 1 && other.x - x <= 4.5*global.grid_cell_size_x) or (shape >= 1 && other.x - x <= 5.5*global.grid_cell_size_x)){
		with(other){
			// BOSS 只吃伤害，不参与灰烬斩杀（同炸弹卡 bomb_hit_enemy 口径）
			if is_boss || hp > other.damage{
				global.audio.play(snd_fire_hit,0,0)
				damage_amount = other.damage
				damage_type = other.damage_type
				event_user(0)
			}
			else{
				if special_ash{
					var inst = instance_create_depth(x,y-20,depth,obj_mouse_ash_death)
					inst.special_ash = true
					inst.sprite_index = sprite_index
					inst.image_index = image_index
				}
				else{
					instance_create_depth(x,y-20,depth,obj_mouse_ash_death)
				}
				instance_destroy()
			}
		}
	}
}