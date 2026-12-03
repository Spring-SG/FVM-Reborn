/// 雷电长棍面包：一条竖带（长棍所在行 ~ 面包所在行、横向 100px）上的炸弹口径伤害
with (obj_enemy_parent) {
	if (abs(x - other.x) <= 100
		&& grid_row >= other.grid_row && grid_row <= other.banding_bread.grid_row) {
		bomb_hit_enemy(other, other.atk, -1, false, false);
	}
}

// 雷柱表现
for (var i = 0; i < banding_bread.grid_row - grid_row; i++) {
	instance_create_depth(x, y + global.grid_cell_size_y * (i - 0.5), -800, obj_lightning_baguette_thunder)
}