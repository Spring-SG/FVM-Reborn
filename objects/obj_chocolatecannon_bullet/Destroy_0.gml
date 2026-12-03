/// 巧克力炮子弹：炸弹口径的范围伤害（200px、目标行上下各 1 行）
var _rects = [[200, 1]];
with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects, other.target_row)) {
		bomb_hit_enemy(other, other.damage, -1, false, false);
	}
}