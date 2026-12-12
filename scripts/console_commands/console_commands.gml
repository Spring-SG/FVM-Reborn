/// ═══════════════════════════════════════════════════════════════════════════
/// 控制台指令（obj_console 的唯一入口）
///   console_run(_input) 解析一行输入 → 执行 → 返回「输出行数组」，由 obj_console 追加到日志。
///
/// 指令一览：
///   give <material_id> [amount]
///   unlock card <card_id> [level] [shape] [skill]
///   unlock weapon <weapon_id>
///   unlock gem <gem_id> [level]
///   complete_level <level_id>
///   edit card <card_id> [level|shape|skill|max_level|max_shape <值>] ...
///   summon card <card_id> [行] [列]    战斗内：在格子生成卡片（不能出地图）
///   summon enemy <enemy_id> [行] [列]  战斗内：在格子生成敌人（可出地图；BOSS 走 obj_battle 的 debug 逻辑）
///   debug
///   unlock_all
///   help / clear
///
/// 开关：global.console_enabled（config.ini → [settings] console_enabled，默认 true）
///       为 false 时 ~ 键不再响应，console_run 也直接拒绝执行。
/// ═══════════════════════════════════════════════════════════════════════════

#macro CONSOLE_SKILL_MAX     8    // 技能等级上限（卡片资料约定）
#macro CONSOLE_GEM_LEVEL_MAX 15   // 宝石等级上限

/// @function console_trim(_s)
/// @desc 去掉首尾空格 / 制表符
function console_trim(_s) {
	var _a = 1;
	var _l = string_length(_s);
	while (_a <= _l && (string_char_at(_s, _a) == " " || string_char_at(_s, _a) == "\t")) _a++;
	while (_l >= _a && (string_char_at(_s, _l) == " " || string_char_at(_s, _l) == "\t")) _l--;
	if (_l < _a) return "";
	return string_copy(_s, _a, _l - _a + 1);
}

/// @function console_tokenize(_s)
/// @desc 按空白切分参数（行内参数都很短，逐字符处理没有性能问题）
function console_tokenize(_s) {
	var _out = [];
	var _cur = "";
	var _len = string_length(_s);
	for (var i = 1; i <= _len; i++) {
		var _c = string_char_at(_s, i);
		if (_c == " " || _c == "\t") {
			if (_cur != "") { array_push(_out, _cur); _cur = ""; }
		} else {
			_cur += _c;
		}
	}
	if (_cur != "") array_push(_out, _cur);
	return _out;
}

/// @function console_arg(_array, _index)
/// @desc 取参数；越界返回 undefined。
///       ⚠️ 本运行时（2024.14）的 array_get 越界会直接抛 array_get :: Index out of range，
///       所以可选参数一律走这里。命令里的"少参数"是常态（unlock card <id> 不带等级等）。
function console_arg(_array, _index) {
	if (is_undefined(_array)) return undefined;
	if (_index < 0 || _index >= array_length(_array)) return undefined;
	return _array[_index];
}

/// @function console_to_int(_s, _def)
/// @desc 参数 → 整数；不是纯数字（可带前导负号）时返回 _def
function console_to_int(_s, _def) {
	if (is_undefined(_s)) return _def;
	var _len = string_length(_s);
	if (_len == 0) return _def;
	for (var i = 1; i <= _len; i++) {
		var _c = string_char_at(_s, i);
		var _is_digit = (_c >= "0" && _c <= "9");
		if (!_is_digit && !(_c == "-" && i == 1)) return _def;
	}
	return real(_s);
}

/// @function console_join_ids(_array, _limit)
/// @desc 把 id 数组拼成一行（超过 _limit 个就截断）
function console_join_ids(_array, _limit) {
	var _n = array_length(_array);
	var _s = "";
	for (var i = 0; i < min(_n, _limit); i++) {
		if (i > 0) _s += ", ";
		_s += string(_array[i]);
	}
	if (_n > _limit) _s += " …（共 " + string(_n) + " 个）";
	return _s;
}

/// @function console_ds_keys(_map, _limit)
/// @desc ds_map 的 key 列表 → 一行字符串
function console_ds_keys(_map, _limit) {
	if (is_undefined(_map)) return "";
	return console_join_ids(ds_map_keys_to_array(_map), _limit);
}

/// @function console_card_limits(_card_id)
/// @desc 从植物注册表读「卡片资料」里真实的等级 / 形态上限
/// @return {struct} {exists, name, max_level, max_shape}
function console_card_limits(_card_id) {
	var _res = { exists: false, name: "", max_level: 0, max_shape: 0 };
	if (!ds_map_exists(global.plant_registry, _card_id)) return _res;

	var _plant  = global.plant_registry[? _card_id];
	var _shapes = _plant[? "shapes"];
	var _skeys  = ds_map_keys_to_array(_shapes);

	for (var i = 0; i < array_length(_skeys); i++) {
		var _shape_id = real(_skeys[i]);
		if (_shape_id > _res.max_shape) _res.max_shape = _shape_id;

		var _shape = _shapes[? _skeys[i]];
		if (i == 0) _res.name = _shape[? "name"];

		// 该形态下所有 upgrade 的 level 最大值 = 这张卡能到的最高等级
		var _up    = _shape[? "upgrades"];
		var _ukeys = ds_map_keys_to_array(_up);
		for (var j = 0; j < array_length(_ukeys); j++) {
			var _lv = real(_ukeys[j]);
			if (_lv > _res.max_level) _res.max_level = _lv;
		}
	}

	_res.exists = true;
	return _res;
}

/// @function console_card_index(_card_id)
/// @desc 已解锁卡片在 save_data.unlocked_cards 里的下标；未解锁返回 -1
function console_card_index(_card_id) {
	for (var i = 0; i < array_length(global.save_data.unlocked_cards); i++) {
		if (global.save_data.unlocked_cards[i].id == _card_id) return i;
	}
	return -1;
}

/// @function console_usage()
function console_usage() {
	return [
		"give <material_id> <amount>            给予材料",
		"unlock card <card_id> [level] [shape] [skill]   解锁卡片（超出上限自动取上限，省略=满级）",
		"unlock weapon <weapon_id>              解锁武器",
		"unlock gem <gem_id> [level]            解锁宝石（上限 15，省略=该宝石数据上限）",
		"complete_level <level_id>              标记关卡已通关",
		"edit card <card_id> [level|shape|skill|max_level|max_shape <值>] ...   编辑卡片，不带参数显示当前数据",
		"summon card <card_id> [行] [列]        战斗内生成卡片（不填行列 = 鼠标所在格子，不能出地图）",
		"summon enemy <enemy_id> [行] [列]       战斗内生成敌人（不填 = 鼠标所在格子，可出地图；BOSS 走 debug 逻辑）",
		"debug                                  切换 global.debug",
		"unlock_all                             重置为测试版初始存档（unlock_all）",
		"clear                                  清空控制台输出",
		"任意 id 位置写 ? 可列出全部可用 ID；Tab 自动补全指令与 ID"
	];
}

// ═══════════════════════════════════════════════════════════════════════════
// Tab 自动补全
//   只看「光标所在的最后一段词」：算出它的候选集 → 唯一则直接补全并补一个空格，
//   多个则补到公共前缀，并把候选列进日志（重复按 Tab 不会重复刷同一份列表）。
// ═══════════════════════════════════════════════════════════════════════════

/// @function console_common_prefix(_array)
/// @desc 一组字符串的公共前缀
function console_common_prefix(_array) {
	var _n = array_length(_array);
	if (_n == 0) return "";
	var _p = string(_array[0]);
	for (var i = 1; i < _n; i++) {
		var _s = string(_array[i]);
		var _lim = min(string_length(_p), string_length(_s));
		var _k = 0;
		while (_k < _lim && string_char_at(_p, _k + 1) == string_char_at(_s, _k + 1)) _k++;
		_p = string_copy(_p, 1, _k);
		if (_p == "") break;
	}
	return _p;
}

/// @function console_complete_candidates(_tokens)
/// @desc 根据「已输入完整的词」推断下一段该补什么
/// @param {array} _tokens 补全位置之前的词（已 trim）
function console_complete_candidates(_tokens) {
	var _n = array_length(_tokens);
	if (_n == 0) {
		return ["help", "give", "unlock", "complete_level", "edit", "summon", "debug", "unlock_all", "clear"];
	}

	var _cmd = string_lower(_tokens[0]);

	if (_cmd == "give") {
		if (_n == 1) return ds_map_keys_to_array(global.material_pool);
		return [];
	}

	if (_cmd == "unlock") {
		if (_n == 1) return ["card", "weapon", "gem"];
		var _sub = string_lower(_tokens[1]);
		if (_n == 2) {
			if (_sub == "card")   return ds_map_keys_to_array(global.plant_registry);
			if (_sub == "weapon") return ds_map_keys_to_array(global.weapon_pool);
			if (_sub == "gem")    return ds_map_keys_to_array(global.gems_pool);
		}
		return [];
	}

	if (_cmd == "complete_level") {
		if (_n == 1) return global.level_id_list;
		return [];
	}

	if (_cmd == "edit") {
		if (_n == 1) return ["card"];
		if (_n == 2) {
			// 只补已解锁的卡：edit 只对已解锁的卡有效
			var _ids = [];
			for (var i = 0; i < array_length(global.save_data.unlocked_cards); i++) {
				array_push(_ids, global.save_data.unlocked_cards[i].id);
			}
			return _ids;
		}
		return ["level", "shape", "skill", "max_level", "max_shape"];
	}

	if (_cmd == "summon") {
		if (_n == 1) return ["card", "enemy"];
		if (_n == 2) {
			var _sub_summon = string_lower(_tokens[1]);
			if (_sub_summon == "card")  return ds_map_keys_to_array(global.plant_registry);
			if (_sub_summon == "enemy") return ds_map_keys_to_array(global.enemy_map);
		}
		return [];
	}

	return [];
}

/// @function console_complete(_input)
/// @desc 对一行输入做补全
/// @return {struct} {text: 补全后的整行, list: 候选列表（只有一个候选时为空数组）}
function console_complete(_input) {
	var _res = { text: _input, list: [] };

	// 最后一段词的起点（_i = 词前那个分隔符的位置；整行就是一个词时为 0）
	var _len = string_length(_input);
	var _i = _len;
	while (_i > 0) {
		var _c = string_char_at(_input, _i);
		if (_c == " " || _c == "\t") break;
		_i--;
	}
	var _head   = string_copy(_input, 1, _i);              // 含前导空格
	var _prefix = string_copy(_input, _i + 1, _len - _i);  // 待补全的半个词
	var _low    = string_lower(_prefix);

	// 前缀之前的完整词
	var _tokens = console_tokenize(console_trim(_head));
	var _all    = console_complete_candidates(_tokens);

	// 按前缀过滤（大小写不敏感），顺便排序，候选列表读起来稳定
	var _hits = [];
	for (var k = 0; k < array_length(_all); k++) {
		var _id = string(_all[k]);
		if (_low == "" || string_copy(string_lower(_id), 1, string_length(_low)) == _low) {
			array_push(_hits, _id);
		}
	}
	if (array_length(_hits) == 0) return _res;
	array_sort(_hits, true);   // 升序，第二个参数 true = 就地排序

	if (array_length(_hits) == 1) {
		_res.text = _head + _hits[0] + " ";
		return _res;
	}
	// 输入已经是某个候选的完整名字（如 unlock 与 unlock_all 同前缀）：
	// 按 shell 习惯补一个空格进入下一段，而不是停在原地列候选
	for (var e = 0; e < array_length(_hits); e++) {
		if (string_lower(_hits[e]) == _low) {
			_res.text = _head + _hits[e] + " ";
			return _res;
		}
	}

	var _cp = console_common_prefix(_hits);
	if (string_length(_cp) > string_length(_prefix)) {
		_res.text = _head + _cp;
	}
	_res.list = _hits;
	return _res;
}

// ── give ───────────────────────────────────────────────────────────────────
function console_cmd_give(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：give <material_id> <amount>");
		return;
	}
	if (_id == "?") {
		array_push(_out, "材料 ID：" + console_ds_keys(global.material_pool, 40));
		return;
	}
	if (!ds_map_exists(global.material_pool, _id)) {
		array_push(_out, "[错误] 未找到材料：" + _id + "（用 give ? 列出全部）");
		return;
	}
	var _amount = console_to_int(console_arg(_args, 1), 1);
	if (_amount <= 0) {
		array_push(_out, "[错误] 数量必须是正整数（也可以省略，默认 1）");
		return;
	}
	var _info = get_material_info(_id);
	var _name = (is_struct(_info) && struct_exists(_info, "name")) ? _info[$ "name"] : _id;
	add_material_amount(_id, _amount);
	array_push(_out, "已给予 " + string(_name) + " ×" + string(_amount) + "，当前持有 " + string(get_material_amount(_id)));
}

// ── unlock card ────────────────────────────────────────────────────────────
function console_cmd_unlock_card(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：unlock card <card_id> [level] [shape] [skill]（省略 = 满级 / 满转职 / 技能 8）");
		return;
	}
	if (_id == "?") {
		array_push(_out, "卡片 ID：" + console_ds_keys(global.plant_registry, 40));
		return;
	}
	var _lim = console_card_limits(_id);
	if (!_lim.exists) {
		array_push(_out, "[错误] 未找到卡片：" + _id + "（用 unlock card ? 列出全部）");
		return;
	}

	// 省略参数 = 直接给到卡片资料的上限（unlock_card 会把这几个值同时写成 max_*，
	// 省略时按 0 处理会把卡的等级上限冲成 0，日后再也升不上去）
	var _a1 = console_arg(_args, 1);
	var _a2 = console_arg(_args, 2);
	var _a3 = console_arg(_args, 3);
	var _lv = is_undefined(_a1) ? _lim.max_level : console_to_int(_a1, _lim.max_level);
	var _sh = is_undefined(_a2) ? _lim.max_shape : console_to_int(_a2, _lim.max_shape);
	var _sk = is_undefined(_a3) ? CONSOLE_SKILL_MAX : console_to_int(_a3, CONSOLE_SKILL_MAX);

	var _lv_c = clamp(_lv, 0, _lim.max_level);
	var _sh_c = clamp(_sh, 0, _lim.max_shape);
	var _sk_c = clamp(_sk, 0, CONSOLE_SKILL_MAX);

	unlock_card(_id, _lv_c, _sh_c, _sk_c);

	array_push(_out, "已解锁卡片 " + string(_lim.name) + "（" + _id + "）：level=" + string(_lv_c)
		+ " shape=" + string(_sh_c) + " skill=" + string(_sk_c));
	if (_lv != _lv_c || _sh != _sh_c || _sk != _sk_c) {
		array_push(_out, "  已按上限修正（level 上限 " + string(_lim.max_level)
			+ "，shape 上限 " + string(_lim.max_shape)
			+ "，skill 上限 " + string(CONSOLE_SKILL_MAX) + "）");
	}
}

// ── unlock weapon ──────────────────────────────────────────────────────────
function console_cmd_unlock_weapon(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：unlock weapon <weapon_id>");
		return;
	}
	if (_id == "?") {
		array_push(_out, "武器 ID：" + console_ds_keys(global.weapon_pool, 40));
		return;
	}
	if (!ds_map_exists(global.weapon_pool, _id)) {
		array_push(_out, "[错误] 未找到武器：" + _id + "（用 unlock weapon ? 列出全部）");
		return;
	}
	if (is_weapon_unlocked(_id)) {
		array_push(_out, "武器 " + _id + " 已经解锁过了");
		return;
	}
	unlock_weapon(_id);
	var _info = global.weapon_pool[? _id];
	var _name = struct_exists(_info, "name") ? _info[$ "name"] : _id;
	array_push(_out, "已解锁武器 " + string(_name) + "（" + _id + "）");
}

// ── unlock gem ─────────────────────────────────────────────────────────────
function console_cmd_unlock_gem(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：unlock gem <gem_id> [level]（省略 = 该宝石的数据上限，最高 15）");
		return;
	}
	if (_id == "?") {
		array_push(_out, "宝石 ID：" + console_ds_keys(global.gems_pool, 40));
		return;
	}
	if (!ds_map_exists(global.gems_pool, _id)) {
		array_push(_out, "[错误] 未找到宝石：" + _id + "（用 unlock gem ? 列出全部）");
		return;
	}

	var _info  = global.gems_pool[? _id];
	var _gcap  = struct_exists(_info, "max_level") ? min(CONSOLE_GEM_LEVEL_MAX, _info[$ "max_level"]) : CONSOLE_GEM_LEVEL_MAX;
	var _a1    = console_arg(_args, 1);
	var _lv    = is_undefined(_a1) ? _gcap : console_to_int(_a1, _gcap);
	var _lv_c  = clamp(_lv, 0, CONSOLE_GEM_LEVEL_MAX);

	unlock_gem(_id);
	edit_gem_level(_id, _lv_c);
	edit_gem_max_level(_id, _lv_c);
	save_file(global.save_slot);

	var _name = struct_exists(_info, "name") ? _info[$ "name"] : _id;
	array_push(_out, "已解锁宝石 " + string(_name) + "（" + _id + "）：level=" + string(_lv_c));
	if (_lv != _lv_c) {
		array_push(_out, "  等级已按上限修正（宝石上限 " + string(CONSOLE_GEM_LEVEL_MAX) + "）");
	}
	// 宝石对象运行时会再按 gem_info.max_level 夹一次，这里提醒一下差值
	if (struct_exists(_info, "max_level") && _lv_c > _info[$ "max_level"]) {
		array_push(_out, "  注意：该宝石的数据上限是 " + string(_info[$ "max_level"]) + "，实际生效等级会被夹到该值");
	}
}

// ── complete_level ─────────────────────────────────────────────────────────
function console_cmd_complete_level(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：complete_level <level_id>");
		return;
	}
	if (_id == "?") {
		array_push(_out, "关卡 ID：" + console_join_ids(global.level_id_list, 40));
		return;
	}
	if (array_get_index(global.level_id_list, _id) == -1) {
		array_push(_out, "[错误] 未找到关卡：" + _id + "（用 complete_level ? 列出全部）");
		return;
	}
	if (is_level_completed(_id)) {
		array_push(_out, "关卡 " + _id + " 已经标记为通关了");
		return;
	}
	complete_level(_id);
	array_push(_out, "已标记通关：" + _id);
}

// ── edit card ──────────────────────────────────────────────────────────────
/// @function console_cmd_edit_card(_args, _out)
/// @desc 不带参数 = 打印当前数据；带参数按 level/shape/skill/max_level/max_shape 逐项改
///       取值同样受卡片资料上限约束；支持 "level 5" 与 "level=5" 两种写法。
function console_cmd_edit_card(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：edit card <card_id> [level|shape|skill|max_level|max_shape <值>] ...");
		return;
	}
	var _idx = console_card_index(_id);
	if (_idx == -1) {
		array_push(_out, "[错误] 卡片 " + _id + " 未解锁（先用 unlock card " + _id + " 解锁）");
		return;
	}

	var _lim  = console_card_limits(_id);
	var _card = global.save_data.unlocked_cards[_idx];
	var _name = _lim.exists ? string(_lim.name) : _id;

	// 不带参数：打印当前数据
	if (array_length(_args) < 2) {
		array_push(_out, "卡片 " + _name + "（" + _id + "）当前数据：");
		array_push(_out, "  level=" + string(_card.level) + "/" + string(_card.max_level)
			+ "  shape=" + string(_card.shape) + "/" + string(_card.max_shape)
			+ "  skill=" + string(_card.skill));
		if (_lim.exists) {
			array_push(_out, "  卡片资料上限：level " + string(_lim.max_level)
				+ "  shape " + string(_lim.max_shape)
				+ "  skill " + string(CONSOLE_SKILL_MAX));
		}
		return;
	}

	// 带参数：逐项编辑
	var _changed = 0;
	var _i = 1;
	while (_i < array_length(_args)) {
		var _token = _args[_i];
		var _key   = "";
		var _value = "";
		var _eq    = string_pos("=", _token);
		if (_eq > 0) {
			_key   = string_lower(string_copy(_token, 1, _eq - 1));
			_value = string_delete(_token, 1, _eq);
			_i += 1;
		} else {
			_key = string_lower(_token);
			if (_i + 1 >= array_length(_args)) {
				array_push(_out, "[错误] 参数 " + _key + " 缺少数值");
				break;
			}
			_value = _args[_i + 1];
			_i += 2;
		}

		var _num = console_to_int(_value, undefined);
		if (is_undefined(_num)) {
			array_push(_out, "[错误] " + _key + " 的值不是整数：" + string(_value));
			continue;
		}

		var _cap   = 0;
		var _valid = true;
		switch (_key) {
			case "level":     _cap = _lim.exists ? _lim.max_level : 999;  break;
			case "max_level": _cap = _lim.exists ? _lim.max_level : 999;  break;
			case "shape":     _cap = _lim.exists ? _lim.max_shape : 999;  break;
			case "max_shape": _cap = _lim.exists ? _lim.max_shape : 999;  break;
			case "skill":     _cap = CONSOLE_SKILL_MAX;                   break;
			default:          _valid = false;                             break;
		}
		if (!_valid) {
			array_push(_out, "[错误] 不认识的字段：" + _key + "（可选 level / shape / skill / max_level / max_shape）");
			continue;
		}

		var _clamped = clamp(_num, 0, _cap);
		switch (_key) {
			case "level":     _card.level     = _clamped; break;
			case "max_level": _card.max_level = _clamped; break;
			case "shape":     _card.shape     = _clamped; break;
			case "max_shape": _card.max_shape = _clamped; break;
			case "skill":     _card.skill     = _clamped; break;
		}
		_changed += 1;
		if (_clamped != _num) {
			array_push(_out, "  " + _key + "：" + string(_num) + " 超出上限，已改为 " + string(_clamped));
		} else {
			array_push(_out, "  " + _key + " = " + string(_clamped));
		}
	}

	if (_changed > 0) {
		save_file(global.save_slot);
		array_push(_out, "已保存卡片 " + _name + "（" + _id + "）：level=" + string(_card.level)
			+ " shape=" + string(_card.shape) + " skill=" + string(_card.skill)
			+ " max_level=" + string(_card.max_level) + " max_shape=" + string(_card.max_shape));
	}
}

// ── debug ──────────────────────────────────────────────────────────────────
function console_cmd_debug(_out) {
	global.debug = !global.debug;
	array_push(_out, "global.debug = " + string(global.debug));
}

// ── unlock_all ─────────────────────────────────────────────────────────────
/// @function console_cmd_unlock_all(_out)
/// @desc 执行 scripts/test_save 里的 unlock_all()。
///       该函数现在是脚本里的全局函数，obj_game_init 只是曾经在启动流程里调过它，
///       所以这里直接调即可，不需要实例、也不依赖任何对象存活。
function console_cmd_unlock_all(_out) {
	unlock_all();
	array_push(_out, "已执行 unlock_all()（测试版初始存档，会覆盖卡牌养成进度）");
}

// ── summon（战斗内调试生成）────────────────────────────────────────────────
/// @function console_battle_ready(_out)
/// @desc summon 类指令的公共前置检查：必须已经在战斗中（网格 / 地形都已建好）。
///       在菜单 / 地图房间敲 summon 会走到这里，直接给一句人话而不是崩在 ds_grid_get 上。
/// @return {bool}
function console_battle_ready(_out) {
	if (!instance_exists(obj_battle)
		|| !variable_global_exists("grid_plants") || !ds_exists(global.grid_plants, ds_type_grid)
		|| !variable_global_exists("grid_terrains") || !is_array(global.grid_terrains)) {
		array_push(_out, "[错误] 该指令只能在战斗中使用（当前房间没有战斗网格）");
		return false;
	}
	return true;
}

/// @function console_summon_cell(_row_s, _col_s, _out)
/// @desc 解析 summon 的行列参数（用户按 1 基输入：第 1 行 = 网格第 0 行）
///       两个都给 → 用给定的行列；都不给 → 取鼠标所在格子；只给一个 → 报错。
/// @return {struct} {ok, col, row, from_mouse}
function console_summon_cell(_row_s, _col_s, _out) {
	var _res = { ok: false, col: 0, row: 0, from_mouse: false };

	if (is_undefined(_row_s) && is_undefined(_col_s)) {
		var _mouse_grid = get_grid_position_from_world(mouse_x, mouse_y);
		_res.col = _mouse_grid.col;
		_res.row = _mouse_grid.row;
		_res.from_mouse = true;
		_res.ok = true;
		return _res;
	}
	if (is_undefined(_row_s) || is_undefined(_col_s)) {
		array_push(_out, "[错误] 行与列要同时给出（或都不给，默认取鼠标所在格子）");
		return _res;
	}

	var _row = console_to_int(_row_s, undefined);
	var _col = console_to_int(_col_s, undefined);
	if (is_undefined(_row) || is_undefined(_col)) {
		array_push(_out, "[错误] 行 / 列必须是整数：" + string(_row_s) + " " + string(_col_s));
		return _res;
	}

	_res.row = _row - 1;
	_res.col = _col - 1;
	_res.ok = true;
	return _res;
}

/// @function console_in_grid(col, row)
/// @desc 0 基格子是否落在地图内
function console_in_grid(col, row) {
	return (col >= 0 && col < global.grid_cols && row >= 0 && row < global.grid_rows);
}

/// @function console_cmd_summon_card(_args, _out)
/// @desc summon card <card_id> [行] [列]
///       走和手动种植完全相同的创建流程：instance_create_depth → calculate_plant_depth
///       → card_created → 回写 depth（少一步深度就会压在别的卡后面）。
///       只拦「出地图」，地形 / 同格重叠不拦（调试用）。
function console_cmd_summon_card(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：summon card <card_id> [行] [列]（不填行列 = 鼠标所在格子，行列从 1 开始）");
		return;
	}
	if (_id == "?") {
		array_push(_out, "卡片 ID：" + console_ds_keys(global.plant_registry, 40));
		return;
	}
	if (!console_battle_ready(_out)) return;

	if (!ds_map_exists(global.plant_registry, _id)) {
		array_push(_out, "[错误] 未找到卡片：" + _id + "（用 summon card ? 列出全部）");
		return;
	}
	// 卡片对象只在 slots_init 的 register_card 里登记，plant_registry 里没有 obj
	var _card_data = deck_get_card_data(_id, 0);
	if (_card_data == noone) {
		array_push(_out, "[错误] 卡片 " + _id + " 在 slots_init 里没有登记对象，无法生成");
		return;
	}

	var _cell = console_summon_cell(console_arg(_args, 1), console_arg(_args, 2), _out);
	if (!_cell.ok) return;

	if (!console_in_grid(_cell.col, _cell.row)) {
		array_push(_out, "[错误] 目标格子在地图外（行 1.." + string(global.grid_rows)
			+ "，列 1.." + string(global.grid_cols) + "）；卡片不能生成在地图外");
		if (_cell.from_mouse) {
			array_push(_out, "  鼠标当前不在战斗网格上（mouse "
				+ string(round(mouse_x)) + ", " + string(round(mouse_y)) + "）");
		}
		return;
	}

	var _world = get_world_position_from_grid(_cell.col, _cell.row);
	var _inst  = instance_create_depth(_world.x, _world.y, 0, _card_data[? "obj"]);
	var _depth = calculate_plant_depth(_cell.col, _cell.row, _inst.plant_type);
	card_created(_inst, _cell.col, _cell.row);
	_inst.depth = _depth;

	// 和手动种植一致的落点特效（地面 / 水面）
	var _terrain = global.grid_terrains[_cell.row][_cell.col].type;
	if (_terrain == "normal") {
		instance_create_depth(_world.x, _world.y, -2, obj_place_effect);
		global.audio.play(snd_place1, 0, 0);
	} else if (_terrain == "water") {
		var _fx = instance_create_depth(_world.x, _world.y + 20, -2500, obj_place_effect);
		_fx.sprite_index = spr_enter_water_effect;
		global.audio.play(snd_enter_water, 0, 0);
	}

	var _lim  = console_card_limits(_id);
	var _name = _lim.exists ? string(_lim.name) : _id;
	array_push(_out, "已在第 " + string(_cell.row + 1) + " 行第 " + string(_cell.col + 1) + " 列生成 "
		+ _name + "（" + _id + "）" + (_cell.from_mouse ? "，位置取鼠标所在格子" : ""));
	if (_terrain == "obstacle") {
		array_push(_out, "  注意：该格子是障碍地形（手动种植会被拦住，这里不拦）");
	}
}

/// @function console_cmd_summon_enemy(_args, _out)
/// @desc summon enemy <enemy_id> [行] [列]
///       普通鼠军：按格子坐标生成（允许出地图），落点沿用 debug 键的口径
///       （格子中心 x、y+38、depth 0）；不给行列则取鼠标所在格子。
///       BOSS：完全照 obj_battle 的 debug 逻辑（N 键）——忽略行列，随机行 + 第 10 列，
///       x-80 / y+33 / depth -200，并让 obj_battle.boss_count++（BOSS 血条的错位依赖它）。
function console_cmd_summon_enemy(_args, _out) {
	var _id = console_arg(_args, 0);
	if (is_undefined(_id)) {
		array_push(_out, "用法：summon enemy <enemy_id> [行] [列]（不填行列 = 鼠标所在格子，行列从 1 开始）");
		return;
	}
	if (_id == "?") {
		array_push(_out, "敌人 ID：" + console_ds_keys(global.enemy_map, 40));
		return;
	}
	if (!console_battle_ready(_out)) return;

	if (!ds_map_exists(global.enemy_map, _id)) {
		array_push(_out, "[错误] 未找到敌人：" + _id + "（用 summon enemy ? 列出全部）");
		return;
	}
	var _data = global.enemy_map[? _id];
	if (!is_struct(_data) || !struct_exists(_data, "_obj")) {
		array_push(_out, "[错误] 敌人 " + _id + " 的注册数据不完整（缺 _obj），无法生成");
		return;
	}
	var _name = struct_exists(_data, "name") ? string(_data.name) : _id;

	if (enemy_is_boss(_id)) {
		var _boss_row = irandom_range(0, global.grid_rows - 1);
		var _boss_pos = get_world_position_from_grid(10, _boss_row);
		instance_create_depth(_boss_pos.x - 80, _boss_pos.y + 33, -200, _data._obj);
		with (obj_battle) {
			boss_count++;
		}
		array_push(_out, "已生成 BOSS " + _name + "（" + _id + "）：随机第 " + string(_boss_row + 1) + " 行"
			+ "（BOSS 按 debug 逻辑从第 10 列外侧进场，行列参数已忽略）");
		return;
	}

	var _cell = console_summon_cell(console_arg(_args, 1), console_arg(_args, 2), _out);
	if (!_cell.ok) return;

	var _pos     = get_world_position_from_grid(_cell.col, _cell.row);
	var _outside = !console_in_grid(_cell.col, _cell.row);
	instance_create_depth(_pos.x, _pos.y + 38, 0, _data._obj);

	array_push(_out, "已生成 " + _name + "（" + _id + "）：第 " + string(_cell.row + 1) + " 行第 "
		+ string(_cell.col + 1) + " 列" + (_cell.from_mouse ? "（鼠标所在格子）" : "")
		+ (_outside ? "  ⚠ 该格在地图外（敌人允许）" : ""));
}

// ── 入口 ───────────────────────────────────────────────────────────────────
/// @function console_run(_input)
/// @desc 执行一行控制台输入，返回输出行数组
function console_run(_input) {
	var _out = [];

	if (!global.console_enabled) {
		array_push(_out, "[错误] 控制台当前不可用（config.ini → [settings] console_enabled = false）");
		return _out;
	}

	var _args = console_tokenize(_input);
	if (array_length(_args) == 0) return _out;

	var _cmd = string_lower(_args[0]);
	array_delete(_args, 0, 1);

	switch (_cmd) {
		case "help":
			_out = console_usage();
			break;

		case "give":
			console_cmd_give(_args, _out);
			break;

		case "unlock": {
			var _sub = console_arg(_args, 0);
			if (is_undefined(_sub)) {
				array_push(_out, "用法：unlock card|weapon|gem <id> …");
				break;
			}
			_sub = string_lower(_sub);
			array_delete(_args, 0, 1);
			if (_sub == "card")        console_cmd_unlock_card(_args, _out);
			else if (_sub == "weapon") console_cmd_unlock_weapon(_args, _out);
			else if (_sub == "gem")    console_cmd_unlock_gem(_args, _out);
			else array_push(_out, "[错误] unlock 后面只能跟 card / weapon / gem");
			break;
		}

		case "complete_level":
			console_cmd_complete_level(_args, _out);
			break;

		case "edit": {
			var _sub2 = console_arg(_args, 0);
			if (is_undefined(_sub2) || string_lower(_sub2) != "card") {
				array_push(_out, "用法：edit card <card_id> [level|shape|skill|max_level|max_shape <值>] ...");
				break;
			}
			array_delete(_args, 0, 1);
			console_cmd_edit_card(_args, _out);
			break;
		}

		case "summon": {
			var _sub_summon = console_arg(_args, 0);
			if (is_undefined(_sub_summon)) {
				array_push(_out, "用法：summon card|enemy <id> [行] [列]");
				break;
			}
			_sub_summon = string_lower(_sub_summon);
			array_delete(_args, 0, 1);
			if (_sub_summon == "card")       console_cmd_summon_card(_args, _out);
			else if (_sub_summon == "enemy") console_cmd_summon_enemy(_args, _out);
			else array_push(_out, "[错误] summon 后面只能跟 card / enemy");
			break;
		}

		case "debug":
			console_cmd_debug(_out);
			break;

		case "unlock_all":
			console_cmd_unlock_all(_out);
			break;

		default:
			array_push(_out, "[错误] 未知指令：" + _cmd + "（输入 help 查看全部指令）");
			break;
	}

	return _out;
}