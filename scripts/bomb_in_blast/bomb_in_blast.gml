/// @function bomb_in_blast(_src, _pos_x, _pos_row, _rects, _anchor_row)
/// @desc 炸弹矩形爆炸范围判定（沿用美食烟花的写法：横向按像素、纵向按行差）。
///       _rects 是矩形列表，每项 [横向半径(px), 行半径]，命中任意一个矩形即算在范围内。
/// @param {Id.Instance} _src 炸弹 / 子弹 / 爆炸效果等来源实例
/// @param {Real} _pos_x 目标 x
/// @param {Real} _pos_row 目标所在行
/// @param {Array} _rects 矩形列表；省略时取 _src.bomb_rects
/// @param {Real} _anchor_row 判定基准行；省略时取 _src.grid_row
/// @returns {Bool}
function bomb_in_blast(_src, _pos_x, _pos_row, _rects = undefined, _anchor_row = undefined)
{
	var _list = _rects;
	if (_list == undefined) {
		if (!variable_instance_exists(_src, "bomb_rects")) {
			return false;
		}
		_list = _src.bomb_rects;
	}

	var _row = _anchor_row;
	if (_row == undefined) {
		_row = _src.grid_row;
	}

	for (var _i = 0; _i < array_length(_list); _i++) {
		if (abs(_pos_x - _src.x) < _list[_i][0]
			&& abs(_pos_row - _row) <= _list[_i][1]) {
			return true;
		}
	}
	return false;
}