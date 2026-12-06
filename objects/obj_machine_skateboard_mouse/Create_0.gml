 // Inherit the parent event
event_inherited();
hp = 450
maxhp = 450
move_speed = 0.9
move_anim = 12
attack_anim = 14
death_anim = 15
skipped = false

block_list = ["chocolate_bread","pineapple_explosive_bread"]

// ===== 翻越参数（obj_skip_mouse_parent）=====
jump_skip_sprite = spr_machine_skateboard_mouse;   // 弃板后用的贴图

// ===== 翻越参数（子对象可在自己的 Create 里覆盖）=====
skipped = false;             // 是否已经弃板（弃板后不再翻越，改成慢速步行）
jump_active = false;         // ACTING 状态是否是本父物体发起的翻越
jump_speed = 1.8;            // 翻越时每帧前进的像素
