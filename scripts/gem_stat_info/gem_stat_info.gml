/// @file gem_stat_info
/// @description 宝石「当前星级」的数值文本
///
/// 背包的宝石详情（obj_gem_edit_menu）与合成屋的强化槽（obj_craft_bg）都要显示
/// 当前星级这一档的数值 —— 只显示当前档，不列全部星级。
///
/// 数值来源是 scripts/weapons_init 里 register_gem 的数据：
///   * 数组字段（cooldown / range / star_amount …）按星级当数组下标取；
///   * 标量字段（first_cooldown 等）所有星级相同，直接用；
///   * 攻击宝石 / 疾风宝石 / 强力宝石没有自己的数值，显示「属性由对应武器决定」，
///     对应槽位装着武器时，再按该武器的 atk_impact / cycle_impact 取当前星级那一档。
///
/// 星级口径由调用方给：背包里是 level，合成屋是 max_level。

/// @function gem_stat_fields
/// @description 各宝石按展示顺序排列的数据字段（键名即 register_gem 里的字段名）
/// @returns {Struct}
function gem_stat_fields() {
	if (!variable_global_exists("gem_stat_field_table")) {
		global.gem_stat_field_table = {
			"laser_gem":         ["range", "cooldown", "first_cooldown"],
			"cateye_gem":        ["range", "cooldown", "first_cooldown"],
			"bomb_gem":          ["cooldown", "first_cooldown"],
			"freeze_gem":        ["cooldown", "first_cooldown"],
			"starlight_gem":     ["cooldown", "first_cooldown", "star_amount"],
			"holy_gem":          ["cooldown", "first_cooldown", "max_time"],
			"flame_recover_gem": ["cooldown", "first_cooldown", "flame_value", "flame_amount"],
			"transform_gem":     ["value"],
			"ice_gem":           ["ice_time"],
			"health_gem":        ["hp_increase"],
			"produce_gem":       ["first_produce_delay", "cycle", "flame_value"],
			"slow_down_gem":     ["cooldown"],
			"bleed_gem":         ["atk"],
			"guard_gem":         ["max_hp_increase"],
			"strength_gem":      ["atk_ratio"]
		};
	}
	return global.gem_stat_field_table;
}

/// @function gem_stat_label
/// @description 数据字段 → 中文标签
function gem_stat_label(_key) {
	switch (_key) {
		case "range":               return "范围";
		case "cooldown":            return "冷却时间";
		case "first_cooldown":      return "初始冷却";
		case "star_amount":         return "星星数量";
		case "max_time":            return "持续时间";
		case "flame_value":
		case "value":               return "火苗价值";
		case "flame_amount":        return "火苗数量";
		case "ice_time":            return "减速时间";
		case "hp_increase":         return "生命值";
		case "first_produce_delay": return "首次生产";
		case "cycle":               return "生产间隔";
		case "atk":                 return "攻击力";
		case "max_hp_increase":     return "生命上限";
		case "atk_ratio":           return "攻击力加成";
	}
	return _key;
}

/// @function gem_stat_unit
/// @description 数据字段 → 单位后缀（没有单位返回空串）
function gem_stat_unit(_key) {
	switch (_key) {
		case "range":               return "格";
		case "cooldown":
		case "first_cooldown":
		case "max_time":
		case "ice_time":
		case "first_produce_delay":
		case "cycle":               return "秒";
		case "atk_ratio":           return "%";
	}
	return "";
}

/// @function gem_stat_value
/// @description 从宝石/武器数据里取某一星级的数值（数组按下标取并夹住，标量原样返回）
/// @param {Struct} _info 数据结构体
/// @param {String} _key 字段名
/// @param {Real} _level 星级
/// @returns {Real|Undefined} 字段不存在时返回 undefined
function gem_stat_value(_info, _key, _level) {
	if (!variable_struct_exists(_info, _key)) return undefined;
	var _value = _info[$ _key];
	if (is_array(_value)) {
		var _count = array_length(_value);
		if (_count <= 0) return undefined;
		return _value[clamp(floor(_level), 0, _count - 1)];
	}
	return _value;
}

/// @function gem_stat_number
/// @description 数值转文本：整数不留小数点，小数最多两位
function gem_stat_number(_value) {
	if (!is_numeric(_value)) return string(_value);
	if (abs(_value - round(_value)) < 0.0001) return string(round(_value));
	// GML 的 string(6.5) 是 "6.50"：去掉多余的尾零，最多保留两位小数
	var _text = string(round(_value * 100) / 100);
	while (string_length(_text) > 1) {
		if (string_char_at(_text, string_length(_text)) != "0") break;
		_text = string_delete(_text, string_length(_text), 1);
	}
	if (string_char_at(_text, string_length(_text)) == ".") {
		_text = string_delete(_text, string_length(_text), 1);
	}
	return _text;
}

/// @function gem_stat_lines
/// @description 当前星级的数值文本行（每行一条，调用方按行绘制）
/// @param {String} _gem_id 宝石 id
/// @param {Real} _level 当前星级
/// @returns {Array<String>}
function gem_stat_lines(_gem_id, _level) {
	var _out = [];
	var _info = get_gem_info(_gem_id);
	if (is_undefined(_info)) return _out;

	var _lv = max(0, floor(_level));

	// ── 攻击 / 疾风 / 强力：数值由镶嵌的武器决定 ──────────────────────
	if (_gem_id == "attack_gem" || _gem_id == "gale_gem" || _gem_id == "power_gem") {
		array_push(_out, "属性由对应武器决定");
		var _slot = _info.slot;
		var _slot_data = global.save_data.equipped_items[$ _slot];
		if (is_undefined(_slot_data)) return _out;
		var _weapon_id = _slot_data.id;
		if (_weapon_id == "") return _out;
		var _weapon = get_weapon_info(_weapon_id);
		if (is_undefined(_weapon)) return _out;

		var _weapon_name = string_replace_all(_weapon.name, "（主武器）", "");
		_weapon_name = string_replace_all(_weapon_name, "（超级武器）", "");
		array_push(_out, "当前武器：" + _weapon_name);

		if (_gem_id == "gale_gem") {
			var _cycle = gem_stat_value(_weapon, "cycle_impact", _lv);
			if (!is_undefined(_cycle)) array_push(_out, "攻击间隔：" + gem_stat_number(_cycle / 60) + "秒");
		} else {
			var _atk = gem_stat_value(_weapon, "atk_impact", _lv);
			if (!is_undefined(_atk)) array_push(_out, "攻击力：" + gem_stat_number(_atk));
		}
		return _out;
	}

	// ── 其余宝石：按登记好的字段顺序逐条取当前星级 ──────────────────
	var _fields = gem_stat_fields();
	var _keys = [];
	if (variable_struct_exists(_fields, _gem_id)) _keys = _fields[$ _gem_id];

	// 没登记的新宝石：把数据里的数值字段全列出来，至少不至于什么都不显示
	if (array_length(_keys) == 0) {
		var _names = variable_struct_get_names(_info);
		for (var i = 0; i < array_length(_names); i++) {
			var _name = _names[i];
			if (_name == "name" || _name == "description" || _name == "icon"
				|| _name == "slot" || _name == "obj" || _name == "max_level") continue;
			var _raw = _info[$ _name];
			if (is_array(_raw) || is_numeric(_raw)) array_push(_keys, _name);
		}
	}

	for (var i = 0; i < array_length(_keys); i++) {
		var _key = _keys[i];
		var _value = gem_stat_value(_info, _key, _lv);
		if (is_undefined(_value)) continue;
		var _shown = _value;
		if (_key == "atk_ratio") _shown = _value * 100;      // 0.05 → 5%
		array_push(_out, gem_stat_label(_key) + "：" + gem_stat_number(_shown) + gem_stat_unit(_key));
	}
	return _out;
}
