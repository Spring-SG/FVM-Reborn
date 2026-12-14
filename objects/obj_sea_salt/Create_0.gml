event_inherited();  // 继承父对象属性
plant_id = "sea_salt";
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_sea_salt;
if shape == 1{
	sprite_index = spr_sea_salt_1
}
else if shape == 2{
	sprite_index = spr_sea_salt_2
}

// ========== 特定属性默认值 ==========

attack_anim = 0;
idle_anim = 8
if shape >= 2{
	idle_anim = 9
}
flash_speed = 5
plant_type = "coffee"
invincible = true

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [];                      // 海盐粉不造成任何伤害
bomb_clear_ladder = false;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "";
bomb_require_idle = false;
bomb_drop_flame = false;
bomb_explode_sprites = [spr_sea_salt_explode, spr_sea_salt_explode_1, spr_sea_salt_explode_2];

// ========== 海盐粉专属参数（Destroy 里使用）==========
salt_freeze_range = 2;                // 解除冰冻 / 石化：5*5（行、列半径 2）
salt_slow_range = 1;                  // 解除减速 + 附加护盾：3*3（半径 1）
if shape >= 2{
	salt_slow_range = 2;              // 二转：减速与护盾范围也扩大至 5*5
}
