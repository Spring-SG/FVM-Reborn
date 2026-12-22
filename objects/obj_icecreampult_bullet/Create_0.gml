/// 雪糕投手子弹：抛物线飞行；普通弹单体伤害，大子弹命中/落地后溅射 + 冰冻减速
event_inherited();

cvspeed  = 0;
cgravity = 0;

target_enemy = noone;
hitted_enemy = noone;
hit_enemy    = false;
splashed     = false;
shape        = 0;
is_large     = false;

damage_type  = "throw";
target_type  = "throw";
image_angle  = 45;

bullet_uses_atk_bonus = true;

bullet_update = function() {
	x += move_speed;
	y -= cvspeed;
	cvspeed -= cgravity;
	image_angle -= 2;
};

bullet_out_of_bounds = function() {
	return (x > 2200 || y > 1200 || x < -200 || y < -200);
};

bullet_can_hit_enemy = function(_enemy) {
	return (!hit_enemy)
		&& (_enemy.hp > 0)
		&& (row == _enemy.grid_row)
		&& can_hit(target_type, _enemy.target_type);
};

// 命中音效：普通雪糕只播敌人自身的 hit_sound；大子弹沿用父类（着火时播火焰命中音）
bullet_play_hit_sound = function(_enemy) {
	if (is_large && burnt >= burnt_fire_level) {
		global.audio.play(snd_fire_hit, 0, 0);
	} else {
		global.audio.play(_enemy.hit_sound, 0, 0);
	}
};

// 命中即销毁；普通雪糕不生成特效，大子弹才炸开（范围结算在 Destroy 里做）
bullet_on_hit_enemy = function(_enemy) {
	hit_enemy    = true;
	hitted_enemy = _enemy.id;
	if (is_large) {
		bullet_create_effect(obj_iceeggboilerpult_bullet_effect);
	}
	instance_destroy();
};