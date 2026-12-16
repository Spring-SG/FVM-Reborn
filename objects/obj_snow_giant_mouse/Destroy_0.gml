// 被秒杀类卡片击杀等绕过 Step 死亡流程的情况：兜底摧毁本格卡片并召唤墓碑
if !grave_spawned{
	grave_spawned = true
	var _grid = get_grid_position_from_world(x, y)
	var _g_col = _grid.col
	var _g_row = _grid.row
	if !death_cards_cleared{
		death_cards_cleared = true
		with (obj_card_parent) {
			if grid_col == _g_col && grid_row == _g_row
				&& !invincible && plant_id != "player" && plant_type != "coffee" {
				if hp >= max_hp {
					obj_task_manager.card_loss++
				}
				instance_destroy()
			}
		}
	}
	var _grave_pos = get_world_position_from_grid(_g_col, _g_row)
	instance_create_depth(_grave_pos.x, _grave_pos.y + 38, depth - 1, obj_snow_giant_mouse_grave)
}