// 退场时还原格子特性（参考 obj_barrier 的 Destroy）
// 用占地时记下的格子还原，不按当前坐标重算，避免实例位移过后还原到错的格子
if (grid_claimed && current_grid_type != ""
&& obstacle_col >= 0 && obstacle_col < global.grid_cols
&& obstacle_row >= 0 && obstacle_row < global.grid_rows){
	global.grid_terrains[obstacle_row][obstacle_col].type = current_grid_type
}

with obj_flame{
	is_capture = false
	speed = 0
}