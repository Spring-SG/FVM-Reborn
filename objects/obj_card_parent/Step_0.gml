// obj_plant_parent 的 Step 事件
if global.is_paused{
	exit
}
// ===== 海盐粉护盾：持续期间免疫冰冻 / 减速 / 石化 =====
if sea_salt_shield_timer > 0 {
	sea_salt_shield_timer--
	ice_timer = 0
	frozen_timer = 0
	if is_medusa_statue || medusa_statue_timer > 0 {
		is_medusa_statue = false
		medusa_statue_timer = 0
		medusa_statue_anim = 0
	}
}
if ice_timer > 0{
	ice_timer--
	is_slowdown = true
}
else{
	is_slowdown = false
}
if frozen_timer > 0{
	frozen_timer--
	is_frozen = true
}
else{
	is_frozen = false
}
// 美杜莎石化：计时结束后恢复原样
if medusa_statue_timer > 0{
	medusa_statue_timer--
	if medusa_statue_timer <= 0{
		is_medusa_statue = false
	}
}
if is_medusa_statue{
	medusa_statue_anim ++
}
if hp <= 0{
	instance_destroy()
}

if flash_value >0{
	
	flash_value -= 10
	
}
if awake_buff_timer > 0{
	awake_buff_timer--
	if state == CARD_STATE.SLEEP{
		if awake_anim > 0{
			state = CARD_STATE.AWAKE
		}
		else{
			state = CARD_STATE.IDLE
		}
	}
}
if state == CARD_STATE.SLEEP && !instance_exists(banding_sleep_obj) && awake_anim == 0{
	banding_sleep_obj = instance_create_depth(x-15,y-20,depth-1,obj_sleep_effect)
	banding_sleep_obj.banding_card_obj = id
}
if instance_exists(banding_sleep_obj){
	banding_sleep_obj.x = x-15
	banding_sleep_obj.y = y-20
	banding_sleep_obj.depth = depth-1
}
if state != CARD_STATE.SLEEP && instance_exists(banding_sleep_obj){
	instance_destroy(banding_sleep_obj)
}

// 计算深度值
//var depth_value = -((y + depth_offset) * 10 + x);
//depth = depth_value - depth_group * 100;



var grid_pos = get_grid_position_from_world(x,y)

if !(variable_instance_exists(id, "platform_grid_lock") && platform_grid_lock) {
    grid_col = clamp(grid_pos.col,0,global.grid_cols-1)
    grid_row = clamp(grid_pos.row,0,global.grid_rows-1)
}

depth = calculate_plant_depth(grid_pos.col, grid_pos.row, plant_type)
if instance_exists(banding_star_obj){
banding_star_obj.depth = depth - 1
}

var water_define_pos_y = clamp(grid_col,0,global.grid_cols - 1)
var water_define_pos_x = clamp(grid_row,0,global.grid_rows - 1)

if !instance_exists(banding_water_obj) && global.grid_terrains[water_define_pos_x][water_define_pos_y].type == "water" {
	if plant_type == "lilypad" || (feature_type == "water" && plant_type == "normal"){
		banding_water_obj = instance_create_depth(x,y,depth+5,obj_in_water_effect)
		banding_water_obj.banding_card_obj = id
	}
}
if instance_exists(banding_water_obj) && global.grid_terrains[water_define_pos_x][water_define_pos_y].type != "water"{
	instance_destroy(banding_water_obj)
}

if is_frozen{
	exit
}
// 冷却时间：减速时攻击间隔翻倍
if is_slowdown {
    cycle = origin_cycle * 2;
}
else{
	cycle = origin_cycle
}
// 动画控制：子对象把 card_anim_override 置 true 后可自行接管动画
// （酒杯灯：成长段动画；土司面包：按血量切换受损外形）
if !card_anim_override {
	// 动画计时器
	var current_flash_speed = flash_speed
	if is_slowdown{
		current_flash_speed *= 2
	}
	if timer < current_flash_speed - 1 {
		timer++;
	} else {
		switch (state) {
			case CARD_STATE.IDLE:
				if image_index < idle_anim image_index++;
				else image_index = 0;
				break;

			case CARD_STATE.ATTACK:
				if (image_index >= (idle_anim+1) && image_index <= (idle_anim) + attack_anim) image_index++;
				else image_index = (idle_anim+1);
				break;
		}
		timer = 0;
	}
}
