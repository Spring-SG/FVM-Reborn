event_inherited();  // 继承父对象属性
plant_id = "ice_cream_pult"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
if shape == 0{
	sprite_index = spr_ice_cream_pult
}
else if shape == 1{
	sprite_index = spr_ice_cream_pult_1
}
else if shape == 2{
	sprite_index = spr_ice_cream_pult_2
}

// ========== 特定属性默认值 ==========

attack_anim = 7;
idle_anim = 11
flash_speed = 5
plant_type = "normal"
is_slowdown = false
target_instance = noone
large_bullet_cooldown = 480
large_bullet_timer = 480
target_type = "throw"