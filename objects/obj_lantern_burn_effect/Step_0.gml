if global.is_paused{
	exit
}
grid_pos = get_grid_position_from_world(x,y)
if timer < max_time timer++
else can_destroy = true
if timer mod 3 == 0 && not can_destroy{
	if timer <= 20{
		image_alpha += 0.05
	}
	else{
		image_alpha = 1
	}
	image_index = floor(timer/5) mod 6
	with obj_enemy_parent{
		if (grid_col == other.grid_pos.col && grid_row == other.grid_pos.row && can_hit(other.target_type,target_type)){
			// BOSS 只吃伤害，不参与灰烬斩杀（同炸弹卡 bomb_hit_enemy 口径）
			if is_boss || hp > other.damage{
				hp -= other.damage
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
if can_destroy{
	image_index = floor(timer/5) mod 6
	image_alpha -= 0.05
	timer ++
	if timer >= max_time + 20{
		instance_destroy()
	}
}