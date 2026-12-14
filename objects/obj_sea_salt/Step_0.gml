if global.is_paused{
	exit
}
// 放置后播放一段前摇动画，动画播完即引爆（真正的效果在 Destroy 里）
var current_flash_speed = flash_speed
if timer < current_flash_speed - 1 {
	timer++;
} else {
	if image_index < idle_anim image_index++;
	else instance_destroy()
	timer = 0;
}

// 攻击间隔：海盐粉拿它当免疫护盾的持续时间
var upgrade_data = get_plant_data_with_skill(plant_id, shape,current_level,skill);
if upgrade_data != undefined{
	cycle = upgrade_data[? "cycle"]
}

if hp <= 0{
	instance_destroy()
}
if flash_value > 0{
	flash_value -= 10
}

var grid_pos = get_grid_position_from_world(x,y)
grid_col = grid_pos.col
grid_row = grid_pos.row
depth = calculate_plant_depth(grid_col, grid_row, plant_type)
if instance_exists(banding_star_obj){
	banding_star_obj.depth = depth - 1
}
