/// 雪糕投手子弹 Destroy：大子弹命中/落地后结算单格溅射 + 冰冻减速
event_inherited();

if (!is_large) exit;

// 命中主目标时以主目标位置为爆炸中心；落空时以子弹自身位置为准
var _impact_x   = x;
var _impact_row = row;
if (instance_exists(hitted_enemy)) {
	_impact_x   = hitted_enemy.x;
	_impact_row = hitted_enemy.grid_row;
}
var _src = { x: _impact_x };

// 溅射伤害固定为单格；冰冻范围从一转为 3*3（炸弹口径矩形框判定）
var _splash_rects = [[1.5 * global.grid_cell_size_x, 0]];
var _freeze_rects = [[1.5 * global.grid_cell_size_x, 0]];
if (shape >= 1) {
	_freeze_rects = [[200, 1]];
}
var _freeze_frames = (shape >= 2) ? 3 * 60 : 2 * 60;
var _slow_frames   = 4 * 60;

with (obj_enemy_parent) {
	if (hp > 0 && can_hit(other.target_type, target_type)) {
		// 100% 溅射伤害（按原始攻击力计算），不含已被主子弹命中的目标
		if (id != other.hitted_enemy
			&& bomb_in_blast(_src, x, grid_row, _splash_rects, _impact_row)) {
			damage_amount = other.original_damage;
			damage_type   = other.damage_type;
			event_user(0);
		}
		// 冰冻 2 秒 / 3 秒（二转），减速 4 秒
		if (bomb_in_blast(_src, x, grid_row, _freeze_rects, _impact_row)) {
			frozen_timer = max(frozen_timer, _freeze_frames);
			ice_timer    = max(ice_timer, _slow_frames);
		}
	}
}