/// 麻辣串炸弹：只炸单格范围内的空军
// ===== 通用：范围内斩杀 / 伤害（bomb_target_type = "air" 只命中空军）=====
event_inherited();

// ===== 表现层 =====
global.audio.play(snd_mouse_clip_explode, 0, false);
bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);