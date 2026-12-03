// obj_small_furnace 的 Create 事件
//plant_id = "small_fire";  // 唯一标识符
event_inherited();  // 继承父对象属性
plant_id = "delicacy_firework"; 
// 设置对象类型和精灵

event_user(0)
sprite_index = spr_delicacy_firework
if shape == 1{
	sprite_index = spr_delicacy_firework_1
}
else if shape == 2{
	sprite_index = spr_delicacy_firework_2
}
// ========== 特定属性默认值 ==========
attack_anim = 2;
idle_anim = 10
flash_speed = 5
plant_type = "normal"
is_slowdown = false
invincible = true
can_mouse_list = ["can_mouse"]

// ========== 炸弹通用参数（obj_bomb_card_parent）==========
bomb_rects = [[200, 1]];
if (shape >= 2) {
	bomb_rects = [[320, 2]];
}
bomb_clear_ladder = false;
bomb_ash_sprite = -1;
bomb_ignore_immune = false;
bomb_target_type = "";
bomb_require_idle = false;
bomb_drop_flame = true;               // 命中掉火苗
bomb_explode_sprites = [spr_delicacy_firework_explode, spr_delicacy_firework_explode_1, spr_delicacy_firework_explode_2];
