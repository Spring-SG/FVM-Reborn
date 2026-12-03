event_inherited();  // 继承父对象属性
plant_id = "skewer_bomb"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_skewer_bomb;

// ========== 特定属性默认值 ==========

attack_anim = 7;

idle_anim = 8
flash_speed = 6
plant_type = "normal"
invincible = false
feature_type = "normal"

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [[1.5 * global.grid_cell_size_x, 0]];   // 单格
bomb_clear_ladder = false;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "air";             // 只炸空军
bomb_require_idle = false;
bomb_drop_flame = false;
bomb_explode_sprites = [spr_skewer_bomb_effect];
