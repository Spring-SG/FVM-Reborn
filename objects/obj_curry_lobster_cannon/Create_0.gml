// obj_small_furnace 的 Create 事件
//plant_id = "small_fire";  // 唯一标识符
event_inherited();  // 继承父对象属性
plant_id = "curry_lobster_cannon"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
if shape == 0{
	sprite_index = spr_curry_lobster_cannon
}
else if shape == 1{
	sprite_index = spr_curry_lobster_cannon_1
}
else if shape == 2{
	sprite_index = spr_curry_lobster_cannon_2
}
if card_equipped_attire_id(plant_id) != -1{
	var spr_list = get_attire_info(card_equipped_attire_id(plant_id)).spr
	sprite_index = spr_list[shape]
}
// ========== 特定属性默认值 ==========

attack_anim = 21;
idle_anim = 11
if card_equipped_attire_id(plant_id) == "lobster_athena"{
	idle_anim = 11
	attack_anim = 31
}
flash_speed = 5
plant_type = "normal"
is_slowdown = false
target_type = "track"
drown_timer = 0
