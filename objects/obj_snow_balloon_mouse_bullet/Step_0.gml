if global.is_paused{
	exit
}
timer++
var target_pos = get_world_position_from_grid(target_col,target_row)
y += 5
if y >= target_pos.y{
	with obj_card_parent{
		if (abs(grid_col - other.target_col) <= 1 && abs(grid_row - other.target_row) <= 1)
			&& plant_id != "player" && plant_type != "coffee" && !invincible && plant_id != "cotton_candy"{
			if frozen_timer < 30 * 60{
				frozen_timer = 30 * 60
			}
			if ice_timer < 60 * 60{
				ice_timer = 60 * 60
			}
		}
	}
	var effect = instance_create_depth(x,y-25,-200,obj_coke_bomb_explode)
	effect.sprite_index = spr_snow_balloon_mouse_bullet_effect
	instance_destroy()
}