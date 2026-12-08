/// island_notice —— 「岛屿解锁」提示弹窗的数据 / 触发（只在 room_map 弹）
///
/// 提示时机（每条只弹一次，弹过的 key 记在 save_data.island_notices 里）：
///   1. 首次通关深渊（abyss）后回到地图房        → 火山岛已解锁
///   2. 第一次进入火山岛（map_id = volcanic_island） → 海底旋涡 / 探险营地已解锁
///   3. 首次通关雪顶火山（snowcap_volcano）后回到地图房 → 浮空岛已解锁
///   4. 第一次进入浮空岛（map_id = floating_island）  → 火山遗迹已解锁
///   5. 第一次进入探险营地（map_id = explore_camp）    → 提示可从探险港口去更多地图（单按钮）
///
/// 窗口本体是 obj_island_notice（外观与交互沿用 obj_quit_confirm）。

/// @description 确保存档里有 island_notices 字段（老存档没有）
function island_notice_init(){
	if (!variable_struct_exists(global.save_data, "island_notices")
	|| !is_array(global.save_data.island_notices)){
		global.save_data.island_notices = []
	}
}

/// @description 这条提示是否已经弹过
function island_notice_shown(_key){
	island_notice_init()
	return array_get_index(global.save_data.island_notices, _key) != -1
}

/// @description 记下这条提示已弹过（立刻落盘，避免重开游戏再弹一次）
function island_notice_mark(_key){
	island_notice_init()
	if (array_get_index(global.save_data.island_notices, _key) != -1){
		return
	}
	array_push(global.save_data.island_notices, _key)
	save_file(global.save_slot)
}

/// @description 当前该弹哪一条提示；没有则返回空串
function island_notice_pending(){
	// 通关后解锁的排在前面（先解锁、后进入，顺序不会乱）
	if (is_level_completed("abyss") && !island_notice_shown("volcanic_unlocked")){
		return "volcanic_unlocked"
	}
	if (is_level_completed("snowcap_volcano") && !island_notice_shown("floating_unlocked")){
		return "floating_unlocked"
	}
	if (global.map_id == "volcanic_island" && !island_notice_shown("volcanic_entered")){
		return "volcanic_entered"
	}
	if (global.map_id == "floating_island" && !island_notice_shown("floating_entered")){
		return "floating_entered"
	}
	if (global.map_id == "explore_camp" && !island_notice_shown("camp_entered")){
		return "camp_entered"
	}
	return ""
}

/// @description 提示正文（\n 换行，与 obj_island_notice 的绘制口径一致）
function island_notice_message(_key){
	switch (_key){
		case "volcanic_unlocked": return "你已解锁火山岛，\n可从世界地图前往"
		case "volcanic_entered":  return "你已解锁海底旋涡和探险营地，\n可从世界地图前往"
		case "floating_unlocked": return "你已解锁浮空岛，\n可从世界地图前往"
		case "floating_entered":  return "你已解锁火山遗迹，\n可从世界地图前往"
		case "camp_entered":      return "你可以从探险港口中前往更多地图！\n不要忘记哦~"
	}
	return ""
}

/// @description 窗口按钮布局（[x 偏移, 文字, 点击框宽, 点击框高, 动作]）
///             动作 "goto" = 关窗并打开世界地图，"close" = 只关窗
function island_notice_buttons(_key){
	if (_key == "camp_entered"){
		// 只提示一句，不用给「立即前往」——玩家就在营地里，留一个「我知道了」就够
		return [[0, "我知道了", 128, 40, "close"]]
	}
	return [
		[-95, "立即前往", 128, 40, "goto"],
		[ 95, "知道了",   128, 40, "close"]
	]
}

/// @description 检查并弹出提示（room_map 的 Create 里调一次）。返回是否弹了
function island_notice_try_show(){
	var _key = island_notice_pending()
	if (_key == ""){
		return false
	}
	island_notice_mark(_key)
	var _inst = instance_create_depth(room_width / 2, room_height / 2, -100, obj_island_notice)
	_inst.notice_key = _key
	_inst.message = island_notice_message(_key)
	_inst.buttons = island_notice_buttons(_key)
	// 占住菜单状态：挡住地图上的关卡按钮、菜单栏按钮、右上角世界地图按钮
	menu_ui_set_type(4)
	menu_ui_set_world_map(2)
	return true
}