/// 激光宝石的一段激光：命中同一行且未被打过的敌人
if (ds_list_find_index(hitted_enemy, other.id) == -1 && row == other.grid_row) {
	with (other) {
		bomb_hit_enemy(other, 900, -1, false, false);
	}
	ds_list_add(hitted_enemy, other.id)
}