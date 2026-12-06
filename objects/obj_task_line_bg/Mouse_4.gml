if obj_task_bg.target_task_index != btn_index{
	var task_id = obj_task_bg.current_task_list[btn_index].id
	if get_task_state(task_id) == "new"{
		edit_task_state(task_id,"viewed")
	}
	obj_task_bg.target_task_index = btn_index
	task_cat_notice_refresh()   // 看过这条任务后（new -> viewed），分类红点可能该灭
	global.audio.play(snd_button,0,0)
}