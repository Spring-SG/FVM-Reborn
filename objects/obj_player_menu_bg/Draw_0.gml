draw_self()
draw_sprite_ext(spr_player_menu_bg_ex, 0, x-2, y-0.8, 0.9, 0.9, 0, c_white, 1)

// 任务按钮上方的气泡提示（有新任务 / 有已完成的任务，见 scripts/task_tip）
// 状态由 task_tip_check() 在进房间 / 关菜单时更新一次，这里只负责画，不每帧扫描存档
if (instance_exists(task_btn)){
	var _btn_top = task_btn.y - sprite_get_height(spr_task_btn) * task_btn.image_yscale
	task_tip_draw(task_btn.x, _btn_top)
}
