event_inherited();  // 继承父对象属性
plant_id = "coke_bomb"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_coke_bomb;
if shape == 1{
	sprite_index = spr_coke_bomb_1
}
else if shape == 2{
	sprite_index = spr_coke_bomb_2
}

// ========== 特定属性默认值 ==========

attack_anim = 7;

can_mouse_list = ["can_mouse"]

idle_anim = 11
flash_speed = 5
plant_type = "normal"
invincible = true
if shape >= 1{
	atk*= 1.3
}

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [[250, 1]];              // 3*4：横向 250px、上下各 1 行
bomb_clear_ladder = true;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "";
bomb_require_idle = false;
bomb_drop_flame = false;
bomb_explode_sprites = [spr_coke_bomb_explode, spr_coke_bomb_explode_1, spr_coke_bomb_explode_2];
