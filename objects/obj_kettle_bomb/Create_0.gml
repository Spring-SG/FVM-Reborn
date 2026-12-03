event_inherited();  // 继承父对象属性
plant_id = "kettle_bomb"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_kettle_bomb;
if shape == 1{
	sprite_index = spr_kettle_bomb_1
}
else if shape == 2{
	sprite_index = spr_kettle_bomb_2
}

// ========== 特定属性默认值 ==========

if global.level_file.level_time_feature == "daytime" && shape < 2{
	state = CARD_STATE.SLEEP
	if shape == 0{
		sprite_index = spr_kettle_bomb_sleep
	}
	else if shape == 1{
		sprite_index = spr_kettle_bomb_sleep_1
	}
}

attack_anim = 7;

anim_timer = 0
wake_timer = 0

idle_anim = 8
flash_speed = 5
plant_type = "normal"
can_mouse_list = ["can_mouse"]
if shape >= 2{
	invincible = true
}
if shape >= 1{
	atk*= 1.3
}

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [[350, 2]];              // 5*5：横向 350px、上下各 2 行
bomb_clear_ladder = true;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "";
bomb_require_idle = true;             // 白天睡觉时不引爆
bomb_drop_flame = false;
bomb_explode_sprites = [spr_kettle_bomb_explode, spr_kettle_bomb_explode_1, spr_kettle_bomb_explode_2];
