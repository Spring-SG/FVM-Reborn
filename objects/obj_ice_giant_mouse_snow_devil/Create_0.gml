// ===== 冰巨人鼠的雪卷风（逻辑参考 obj_desert_tornado）=====
// 以下参数由 obj_ice_giant_mouse 创建后覆盖
col = 8
row = 3
x_speed = -1
y_speed = 0
// 加强版（技能2第二次）：卷走卡片时在被摧毁的卡片格子上生成冰路障
enhanced = false

sprite_index = spr_ice_giant_mouse_snow_devil
image_speed = 0
image_index = 0
image_alpha = 0
image_xscale = 1.8
image_yscale = 1.8

anim_timer = 0
anim_delay = 5

fade_in_speed = 0.04
fade_out_speed = 0.04

// 状态：appear(淡入中) / move(移动并摧毁卡片) / vanish(出图后淡出)
state = "appear"

grid_col_f = 0
grid_row_f = 0
grid_init = false

depth = -750

// 每张卡片的连续接触帧数（第 3 帧起才会摧毁，逻辑同沙漠龙卷风）
contact_frames = {}
wind_contact_delay = 3
// 已经生成过冰路障的格子，避免同格重复生成
barrier_cells = {}

/// 摧毁「当前所在格的这一行」卡片（只摧毁本行，不会摧毁上面一行）
destroy_cards_in_grid = function(){
	var _col = floor(grid_col_f)
	var _row = floor(grid_row_f)
	if _col < 0 || _col >= global.grid_cols{
		return
	}
	if _row < 0 || _row >= global.grid_rows{
		return
	}
	var _hit = {}
	with obj_card_parent{
		if grid_col == _col && grid_row == _row
		&& plant_id != "player" && plant_type != "coffee" && !invincible
		&& plant_id != "cotton_candy" && plant_id != "soda_bubble"
		&& !desert_wind_protect{
			var _key = string(id)
			_hit[$ _key] = true
			if !variable_struct_exists(other.contact_frames, _key){
				other.contact_frames[$ _key] = 0
			}
			var _frames = other.contact_frames[$ _key] + 1
			other.contact_frames[$ _key] = _frames

			if _frames >= other.wind_contact_delay{
				// 加强版：被卷走的卡片格子上生成持续 30 秒的冰路障
				if other.enhanced{
					var _cell_key = string(grid_col) + "_" + string(grid_row)
					if !variable_struct_exists(other.barrier_cells, _cell_key){
						other.barrier_cells[$ _cell_key] = true
						var _barrier_pos = get_world_position_from_grid(grid_col, grid_row)
						instance_create_depth(_barrier_pos.x, _barrier_pos.y + 38, -20, obj_ice_giant_mouse_ice_barrier)
					}
				}
				// 被卷走的卡片留一个上飘的残影（同沙漠龙卷风）
				var _eff = instance_create_depth(x, y, depth, obj_drop_death_effect)
				_eff.sprite_index = sprite_index
				_eff.image_index = image_index
				_eff.x_move = other.x_speed * 3
				_eff.y_move = -3
				if hp >= max_hp{
					obj_task_manager.card_loss++
				}
				variable_struct_remove(other.contact_frames, _key)
				instance_destroy()
			}
		}
	}

	// 本帧已不再接触的卡片，接触计数清零
	var _keys = variable_struct_get_names(contact_frames)
	for(var k = 0 ; k < array_length(_keys) ; k++){
		if !variable_struct_exists(_hit, _keys[k]){
			variable_struct_remove(contact_frames, _keys[k])
		}
	}
}