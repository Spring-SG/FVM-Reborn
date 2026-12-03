/// @function cell_has_block_card(_col, _row, _block_list)
/// @desc 检查某个格子里是否还有"阻挡翻越"的卡片。
///       翻越类老鼠不能只看自己锁定的那一张目标卡：一格可能叠着多张卡
///       （例如套了瓜皮护罩的巧克力面包），只要格子里还有一张在 _block_list 里，
///       就应该阻止翻越。
/// @param {Real} _col 网格列
/// @param {Real} _row 网格行
/// @param {Array} _block_list 阻挡翻越的 plant_id 列表
/// @returns {Bool}
function cell_has_block_card(_col, _row, _block_list)
{
	if (!variable_global_exists("grid_plants")) {
		return false;
	}
	if (!ds_exists(global.grid_plants, ds_type_grid)) {
		return false;
	}
	if (_col < 0 || _col >= global.grid_cols || _row < 0 || _row >= global.grid_rows) {
		return false;
	}
	if (!is_array(_block_list)) {
		return false;
	}

	var _list = ds_grid_get(global.grid_plants, _col, _row);
	if (!ds_exists(_list, ds_type_list)) {
		return false;
	}

	for (var _i = 0; _i < ds_list_size(_list); _i++) {
		var _card = ds_list_find_value(_list, _i);
		if (!instance_exists(_card)) {
			continue;
		}
		if (!variable_instance_exists(_card, "plant_id")) {
			continue;
		}
		if (array_get_index(_block_list, _card.plant_id) != -1) {
			return true;
		}
	}
	return false;
}