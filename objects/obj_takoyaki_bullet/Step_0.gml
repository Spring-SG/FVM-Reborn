if global.is_paused{
	exit
}
timer++;

// 目标统一取自战斗索敌表：本帧全场只遍历了一次敌人（obj_battle_targeting）
var _air  = tg_air_target();
var _left = noone;
if (variable_global_exists("tg_track_id") && instance_exists(global.tg_track_id)) {
	_left = global.tg_track_id;
}

// 子弹追踪逻辑
if (instance_exists(target_enemy) && target_enemy.hp > 0 && can_hit(target_type,target_enemy.target_type)) {
	// 目标存在且存活，继续追踪
	var target_x = target_enemy.x;
	var target_y = target_enemy.y-75;

	// 计算朝向目标的方向
	var dir = point_direction(x, y, target_x, target_y);
	x += lengthdir_x(move_speed, dir);
	y += lengthdir_y(move_speed, dir);

	// 换目标：有空中敌人就交给它，否则换到比当前目标更靠左的
	if (_air != noone) {
		target_enemy = _air;
	} else if (_left != noone && _left.x < target_enemy.x) {
		target_enemy = _left;
	}

} else {
	// 目标不存在或已死亡，直接换成表里的最优目标
	if (_air != noone) {
		target_enemy = _air;
	} else if (_left != noone) {
		target_enemy = _left;
	} else {
		// 没有敌人，按原方向继续飞行
		var dir = point_direction(xstart, ystart, x, y);
		x += lengthdir_x(move_speed, dir);
		y += lengthdir_y(move_speed, dir);
	}
}

image_angle =- timer * 6

if x > 2200 or y > 1200 or x < -200 or y < -200{

	instance_destroy()
}
