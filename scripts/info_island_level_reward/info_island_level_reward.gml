/// @file info_island_level_reward
/// @description 情报岛「关卡」页的首通奖励
///
/// 点选关卡时读一次该关卡文件，把 rewards[1]（首通奖励）整理成与准备房间
/// （obj_readyroom_manager）完全相同的文本行，之后只画缓存 —— 不预生成全部关卡、
/// 也不在每帧里读文件。文件读不出来 / 校验不过 / JSON 解析失败时返回空数组，
/// 界面就不显示这一块。
///
/// 火山遗迹在世界地图上是六关（果仁瀑布/榛子瀑布、黑提丛林/蓝莓丛林、
/// 奶昔基地/圣代基地），情报岛把它们合并成三栏（瀑布遗迹/丛林遗迹/基地遗迹），
/// 奖励取合并后的「第二关」。

/// @function info_island_reward_level_id
/// @description 情报岛关卡 id → 真正取奖励的关卡 id（火山遗迹的两关合并取第二关）
/// @param {String} _level_id 情报岛里的关卡 id
/// @returns {String}
function info_island_reward_level_id(_level_id) {
	switch (_level_id) {
		case "kernel_waterfall": return "hazelnut_waterfall";   // 瀑布遗迹：果仁瀑布 + 榛子瀑布
		case "grape_jungle":     return "blueberry_jungle";     // 丛林遗迹：黑提丛林 + 蓝莓丛林
		case "milkshake_base":   return "sundae_base";          // 基地遗迹：奶昔基地 + 圣代基地
	}
	return _level_id;
}

/// @function level_file_path_by_id
/// @description 关卡 id → datafiles 下的相对路径（从世界地图注册表里查）
/// @param {String} _level_id 关卡 id
/// @returns {String} 找不到返回空串
function level_file_path_by_id(_level_id) {
	var _map_ids = ds_map_keys_to_array(global.maps_map);
	for (var i = 0; i < array_length(_map_ids); i++) {
		var _map = global.maps_map[? _map_ids[i]];
		if (!is_struct(_map)) continue;
		var _levels = _map.levels_data;
		if (!is_array(_levels)) continue;
		for (var j = 0; j < array_length(_levels); j++) {
			if (_levels[j].id == _level_id) return _levels[j].level_file;
		}
	}
	return "";
}

/// @function level_reward_field
/// @description 取奖励里的字段，缺字段时返回默认值
///              （本机运行时的 struct_get 只有两参数版本，没有默认值重载）
function level_reward_field(_struct, _key, _default) {
	if (variable_struct_exists(_struct, _key)) return _struct[$ _key];
	return _default;
}

/// @function level_reward_lines
/// @description 关卡 JSON 的首通奖励 → 文本行（与准备房间的排版一致）
/// @param {Struct} _level_json level_load_json_verified 解析出来的关卡数据
/// @returns {Array<String>} 没有首通奖励数据时返回空数组
function level_reward_lines(_level_json) {
	var _out = [];
	if (!is_struct(_level_json)) return _out;
	var _rewards = _level_json.rewards;
	if (!is_array(_rewards) || array_length(_rewards) < 2) return _out;
	var _reward = _rewards[1];
	if (!is_struct(_reward)) return _out;

	array_push(_out, "金币（" + string(level_reward_field(_reward, "gold", 0)) + "）");
	array_push(_out, "技能：" + string(level_reward_field(_reward, "skill_level", 0)) + "级");

	var _item_text = "";
	var _items = level_reward_field(_reward, "items", []);
	for (var i = 0; i < array_length(_items); i++) {
		var _item_id = _items[i].id;
		var _item_name = _item_id;
		var _item_info = get_material_info(_item_id);
		if (!is_undefined(_item_info)) _item_name = _item_info.name;
		_item_text += _item_name + "（" + string(_items[i].amount) + "） ";
	}
	if (_item_text != "") array_push(_out, _item_text);

	array_push(_out, "等级：" + string(level_reward_field(_reward, "player_level", 0)) + "级");

	var _card_text = "";
	var _card_ids = level_reward_field(_reward, "card_unlock", []);
	for (var i = 0; i < array_length(_card_ids); i++) {
		var _card_name = string(_card_ids[i]);
		var _card_data = get_plant_shape_data(_card_ids[i], 0);
		if (!is_undefined(_card_data)) _card_name = _card_data[? "name"];
		_card_text += _card_name + " ";
	}
	array_push(_out, "卡片解锁：" + _card_text);

	var _weapon_text = "";
	var _weapon_ids = level_reward_field(_reward, "weapon_unlock", []);
	for (var i = 0; i < array_length(_weapon_ids); i++) {
		var _weapon_name = string(_weapon_ids[i]);
		var _weapon_data = get_weapon_info(_weapon_ids[i]);
		if (!is_undefined(_weapon_data)) _weapon_name = _weapon_data.name;
		_weapon_text += _weapon_name + " ";
	}
	array_push(_out, "武器解锁：" + _weapon_text);

	var _gem_text = "";
	var _gem_ids = level_reward_field(_reward, "gem_unlock", []);
	for (var i = 0; i < array_length(_gem_ids); i++) {
		var _gem_name = string(_gem_ids[i]);
		var _gem_data = get_gem_info(_gem_ids[i]);
		if (!is_undefined(_gem_data)) _gem_name = _gem_data.name;
		_gem_text += _gem_name + " ";
	}
	array_push(_out, "宝石解锁：" + _gem_text);

	return _out;
}

/// @function info_island_level_reward_load
/// @description 读取关卡文件并返回首通奖励文本行；读取失败返回空数组（界面不显示）
/// @param {String} _level_id 情报岛里的关卡 id
/// @returns {Array<String>}
function info_island_level_reward_load(_level_id) {
	var _reward_level_id = info_island_reward_level_id(_level_id);
	var _file = level_file_path_by_id(_reward_level_id);
	if (_file == "") {
		show_debug_message("[INFO] 首通奖励：关卡未在世界地图登记：" + string(_reward_level_id));
		return [];
	}

	// 与进关时同一条读取链路：内容校验 + JSON 解析，失败就当没有奖励信息
	var _result = level_load_json_verified("level_data/" + _file);
	if (_result.is_failed()) {
		show_debug_message("[INFO] 首通奖励读取失败：" + string(_result.message));
		return [];
	}
	return level_reward_lines(_result.data);
}
