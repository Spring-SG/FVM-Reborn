// 房间结束（没走到 Destroy）时同样要还原格子特性
if (grid_claimed && current_grid_type != ""
&& obstacle_col >= 0 && obstacle_col < global.grid_cols
&& obstacle_row >= 0 && obstacle_row < global.grid_rows){
	global.grid_terrains[obstacle_row][obstacle_col].type = current_grid_type
}