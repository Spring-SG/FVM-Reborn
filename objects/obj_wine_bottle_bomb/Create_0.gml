event_inherited();  // 继承父对象属性
plant_id = "wine_bottle_bomb"; 
// 设置对象类型和精灵
obj_type = object_index;
current_level = 1
event_user(0)
sprite_index = spr_wine_bottle_bomb;
if shape == 1{
	sprite_index = spr_wine_bottle_bomb_1
}
else if shape == 2{
	sprite_index = spr_wine_bottle_bomb_2
}

// ========== 特定属性默认值 ==========

attack_anim = 7;

can_mouse_list = ["can_mouse"]

idle_anim = 9
flash_speed = 5
plant_type = "normal"
invincible = true
if shape >= 1{
	atk*= 1.3
}

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
var _full_row = global.grid_cell_size_x * global.grid_cols * 2;   // 一整行
bomb_rects = [[_full_row, 0]];
if (shape >= 2) {
	bomb_rects = [[_full_row, 0], [100, global.grid_rows]];        // 一行 + 一列
}
bomb_clear_ladder = true;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "";
bomb_require_idle = false;
bomb_drop_flame = false;
