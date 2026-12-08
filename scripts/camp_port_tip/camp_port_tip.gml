/// camp_port_tip —— 探险营地「探险港口」按钮上方的引导提示
///
/// 玩家还没点过一次探险港口按钮时，在按钮上方显示黑底白字「点击这里前往其他地图」；
/// 点过一次（也就是打开过港口菜单）后永久消失，状态记在 save_data.camp_port_tip_done，
/// 与 island_notice 一样立刻落盘，避免重开游戏又冒出来。
///
/// 调用点：
///   · obj_map_manager Create          → camp_port_tip_check()  刷新 global.camp_port_tip_show
///   · obj_levelselect_button Draw     → camp_port_tip_draw(x, 按钮上边缘 y)
///   · obj_levelselect_button Mouse 4  → 点 camp_port 时 camp_port_tip_mark()

/// @description 确保存档里有 camp_port_tip_done 字段（老存档没有）
function camp_port_tip_init(){
	if (!variable_struct_exists(global.save_data, "camp_port_tip_done")){
		global.save_data.camp_port_tip_done = false
	}
}

/// @description 玩家是否已经点过一次探险港口按钮
function camp_port_tip_done(){
	camp_port_tip_init()
	return global.save_data.camp_port_tip_done == true
}

/// @description 记下「已点过探险港口」（立刻落盘），提示从此不再显示
function camp_port_tip_mark(){
	camp_port_tip_init()
	global.camp_port_tip_show = false
	if (global.save_data.camp_port_tip_done == true){
		return
	}
	global.save_data.camp_port_tip_done = true
	save_file(global.save_slot)
}

/// @description 进地图房 / 切地图时刷新一次 global.camp_port_tip_show
function camp_port_tip_check(){
	global.camp_port_tip_show = !camp_port_tip_done()
}

/// @description 现在要不要画提示（Draw 每帧只读这个全局量，不逐帧翻存档）
function camp_port_tip_visible(){
	if (!variable_global_exists("camp_port_tip_show")){
		return false
	}
	return global.camp_port_tip_show
}

/// @description 在探险港口按钮上方画「黑底半透明 + 白字」的提示条
/// @param {Real} _x        按钮中心 x
/// @param {Real} _btn_top  按钮上边缘 y
function camp_port_tip_draw(_x, _btn_top){
	if (!camp_port_tip_visible()){
		return
	}
	var _text = "点击这里前往其他地图"
	var _box_h = 40
	var _gap = 12          // 提示条底边与按钮上沿的间距
	var _tail_h = 9        // 指向按钮的小三角高

	draw_set_font(font_yuan)
	var _box_w = string_width(_text) + 32
	var _box_bottom = _btn_top - _gap
	var _box_top = _box_bottom - _box_h

	// 黑色半透明底板
	draw_set_alpha(0.6)
	draw_set_color(c_black)
	draw_rectangle(_x - _box_w / 2, _box_top, _x + _box_w / 2, _box_bottom, false)
	draw_triangle(_x - 9, _box_bottom, _x + 9, _box_bottom, _x, _box_bottom + _tail_h, false)

	// 白字
	draw_set_alpha(1)
	draw_set_color(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_text(_x, (_box_top + _box_bottom) / 2, _text)

	// 复位绘制状态，别漏给后面的绘制
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_color(c_white)
}