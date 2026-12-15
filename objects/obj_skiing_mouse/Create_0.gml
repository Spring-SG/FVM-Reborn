 // Inherit the parent event
event_inherited();
hp = 500
maxhp = 500
move_speed = 0.9
move_anim = 9
attack_anim = 10
death_anim = 12
skipped = false

block_list = ["chocolate_bread","pineapple_explosive_bread"]

// ===== 翻越参数（obj_skip_mouse_parent）=====
jump_skip_sprite = spr_skiing_mouse;   // 弃板后用的贴图
// spr_skiing_mouse 共 40 帧：移动 10*2 + 攻击 4*2 + 死亡 12
skip_move_anim = 10;
skip_attack_anim = 4;
skip_death_anim = 12;