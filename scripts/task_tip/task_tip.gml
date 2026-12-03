/// task_tip —— 菜单栏「任务」按钮上方的气泡提示（有新任务 / 有已完成的任务）
///
/// 只在固定时机检查一次，不逐帧扫描存档：
///   · 进入 room_menu / room_map / room_ready
///   · 关闭任意玩家菜单（页面 Destroy 走 menu_ui_reset，另有设置 / 致谢 / 编辑 / 世界地图）
///
/// global.task_tip_mode：0 = 无提示，1 = 有新任务（优先级更高），2 = 有已完成的任务

/// @description 重新检查一次任务状态，更新 global.task_tip_mode
function task_tip_check(){
	var _new = false
	var _done = false
	var _tasks = global.save_data.tasks
	if (is_array(_tasks)){
		for (var i = 0; i < array_length(_tasks); i++){
			var _state = _tasks[i].state
			if (_state == "new"){
				_new = true
			}
			else if (_state == "completed"){
				_done = true
			}
		}
	}
	if (_new){
		global.task_tip_mode = 1      // 新任务优先
	}
	else if (_done){
		global.task_tip_mode = 2
	}
	else{
		global.task_tip_mode = 0
	}
}

/// @description 在任务按钮上方画气泡（obj_player_menu_bg 的 Draw 里调）
/// @param {Real} _x 任务按钮中心 x
/// @param {Real} _y 任务按钮上边缘 y
function task_tip_draw(_x, _y){
	if (!variable_global_exists("task_tip_mode")){
		return
	}
	var _mode = global.task_tip_mode
	if (_mode == 0){
		return
	}
	var _text = (_mode == 1) ? "有新任务！" : "有已完成的任务！"
	// spr_task_tip 的原点在尾部尖端（217x40，主体占 y 0~31、尾巴 32~39），底部贴着按钮上沿
	var _by = _y - 4

	draw_sprite_ext(spr_task_tip, 0, _x, _by, 1.6, 1.6, 0, c_white, 1)

	draw_set_font(font_yuan)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_set_color(make_color_rgb(40, 70, 110))
	draw_text(_x, _by - 40, _text)

	// 复位，别把绘制状态漏给后面的绘制
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_color(c_white)
}