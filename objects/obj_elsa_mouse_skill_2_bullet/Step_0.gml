if global.is_paused{
	exit
}

timer ++

// 动画：前 3 帧出手闪光，之后循环飞行帧
if timer < 9{
	image_index = floor(timer / 3)
}
else{
	image_index = 3 + (floor((timer - 9) / 3) mod 14)
}

// 向左飞行
x -= move_speed

// 命中本行当前格子的卡片：每格只结算一张（按啃食顺序），造成伤害后消失
var _b2_grid = get_grid_position_from_world(x, y)
var _b2_col = _b2_grid.col
if _b2_col >= 0 && _b2_col < global.grid_cols && row >= 0 && row < global.grid_rows{
	var _b2_target = noone
	var _b2_list = ds_grid_get(global.grid_plants, _b2_col, row)
	if ds_exists(_b2_list, ds_type_list){
		// 按 global.eat_order 优先级取一张可伤害的卡片（与老鼠啃食索敌口径一致）
		if variable_global_exists("eat_order"){
			for (var _b2_i = 0; _b2_i < ds_list_size(global.eat_order); _b2_i++){
				var _b2_tar_type = ds_list_find_value(global.eat_order, _b2_i)
				for (var _b2_j = 0; _b2_j < ds_list_size(_b2_list); _b2_j++){
					var _b2_card = ds_list_find_value(_b2_list, _b2_j)
					if (!instance_exists(_b2_card)) continue
					if (_b2_card.plant_id == "player" || _b2_card.plant_type == "coffee"
					|| _b2_card.plant_id == "cotton_candy" || _b2_card.plant_id == "soda_bubble"
					|| _b2_card.invincible){
						continue
					}
					if (_b2_card.plant_type == _b2_tar_type){
						_b2_target = _b2_card
					}
				}
				if _b2_target != noone{
					break
				}
			}
		}
		// 兜底：不在啃食顺序里的可伤害卡片也取一张
		if _b2_target == noone{
			for (var _b2_k = 0; _b2_k < ds_list_size(_b2_list); _b2_k++){
				var _b2_card2 = ds_list_find_value(_b2_list, _b2_k)
				if (!instance_exists(_b2_card2)) continue
				if (_b2_card2.plant_id == "player" || _b2_card2.plant_type == "coffee"
				|| _b2_card2.plant_id == "cotton_candy" || _b2_card2.plant_id == "soda_bubble"
				|| _b2_card2.invincible){
					continue
				}
				_b2_target = _b2_card2
			}
		}
	}
	if _b2_target != noone{
		_b2_target.hp -= damage
		with (_b2_target){
			event_user(2)
		}
		instance_destroy()
		exit
	}
}

// 飞行出地图左侧后消失
if x < global.grid_offset_x - 200{
	instance_destroy()
}