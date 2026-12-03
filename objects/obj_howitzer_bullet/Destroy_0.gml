/// 榴弹炮子弹：炸弹口径的范围伤害（200px、落点行上下各 1 行）
/// 与其它炸弹不同：不看免疫灰烬，只要血比伤害多就只掉血
var _rects = [[200, 1]];
var _ice_gem = (get_gem_index("ice_gem") != -1);
var _ice_value = 0;
if (_ice_gem) {
	_ice_value = get_gem_info("ice_gem").ice_time[get_gem_level("ice_gem")] * 60;
}

with (obj_enemy_parent) {
	if (bomb_in_blast(other, x, grid_row, _rects, other.row)) {
		// 活下来的目标才挂冰冻
		if (_ice_gem && hp > other.damage && ice_timer < _ice_value) {
			ice_timer = _ice_value;
		}
		bomb_hit_enemy(other, other.damage, -1, true, false);
	}
}

// ===== 表现层 =====
global.audio.play(snd_bullet_explode, 0, false);
instance_create_depth(x, y, depth, obj_coke_bomb_explode);

if get_gem_index("transform_gem") != -1 {
	var f_value = get_gem_info("transform_gem").value[get_gem_level("transform_gem")]
	var f_inst = instance_create_depth(x, y, -2000, obj_flame)
	f_inst.value = f_value
}
ds_list_destroy(brazier_list)