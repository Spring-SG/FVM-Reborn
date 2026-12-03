/// @function bomb_create_explode_fx(_obj, _sprites, _off_x, _off_y)
/// @desc 生成炸弹爆炸特效：按 shape 从 _sprites 里取贴图（形态超出数组长度时取最后一个）。
/// @param {Object} _obj 特效对象
/// @param {Array} _sprites 各形态对应的爆炸贴图（-1 = 保持对象默认贴图）
/// @param {Real} _off_x 相对炸弹的 x 偏移（可省）
/// @param {Real} _off_y 相对炸弹的 y 偏移（可省）
/// @returns {Id.Instance}
function bomb_create_explode_fx(_obj, _sprites, _off_x = 0, _off_y = 0)
{
	var _inst = instance_create_depth(x + _off_x, y + _off_y, depth, _obj);
	var _count = array_length(_sprites);
	if (_count > 0) {
		var _idx = clamp(shape, 0, _count - 1);
		if (_sprites[_idx] != -1) {
			_inst.sprite_index = _sprites[_idx];
		}
	}
	return _inst;
}