// obj_skip_mouse_parent 的 Create 事件
/// 翻越鼠父物体：滑板鼠 / 橘子滑板鼠 / 机器滑板鼠 / 滑沙鼠 / 小丑鱼鼠 共用
event_inherited();

// ===== 翻越参数（子对象可在自己的 Create 里覆盖）=====
skipped = false;             // 是否已经弃板（弃板后不再翻越，改成慢速步行）
jump_active = false;         // ACTING 状态是否是本父物体发起的翻越
jump_speed = 1.8;            // 翻越时每帧前进的像素
jump_skip_sprite = sprite_index;   // 弃板后用的贴图
skip_move_anim = 14;         // 弃板后移动动画帧数（子对象按贴图布局覆盖）
skip_attack_anim = 4;        // 弃板后攻击动画帧数
skip_death_anim = 14;        // 弃板后死亡动画帧数