event_inherited();  // 继承父对象属性
plant_id = "ice_bucket_bomb"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_ice_bucket_bomb;
if shape == 1{
	sprite_index = spr_ice_bucket_bomb_1
}
else if shape == 2{
	sprite_index = spr_ice_bucket_bomb_2
}

// ========== 特定属性默认值 ==========

attack_anim = 7;
if global.level_file.level_time_feature == "daytime" && shape < 2{
	state = CARD_STATE.SLEEP
	if shape == 0{
		sprite_index = spr_ice_bucket_bomb_sleep
	}
	else if shape == 1{
		sprite_index = spr_ice_bucket_bomb_sleep_1
	}
	else{
		sprite_index = spr_ice_bucket_bomb_sleep_2
	}
}
else{
	invincible = true
}
idle_anim = 9
flash_speed = 6
plant_type = "normal"
anim_timer = 0
wake_timer = 0

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [];                      // 0/1 形态只做全屏冰冻，不按范围炸
if (shape == 2) {
	bomb_rects = [[250, 1]];
}
bomb_clear_ladder = false;
bomb_ash_sprite = spr_mouse_ice_death; // 冰冻碎屑
bomb_ignore_immune = true;   // 不看免疫灰烬
bomb_target_type = "";
bomb_require_idle = true;             // 白天睡觉时不引爆
bomb_drop_flame = false;
bomb_explode_sprites = [spr_ice_bucket_bomb_explode, spr_ice_bucket_bomb_explode_1, spr_ice_bucket_bomb_explode_2];
