/// 美食烟花：3*4 范围爆炸，命中老鼠产生火苗（火苗由 bomb_drop_flame 生成）
// ===== 通用：范围内斩杀 / 伤害 =====
event_inherited();

// ===== 表现层 =====
global.audio.play(snd_coke_bomb_explode, 0, false);
if global.screen_shake {
	Camera_Shock(5, 20)
}
bomb_create_explode_fx(obj_coke_bomb_explode, bomb_explode_sprites);