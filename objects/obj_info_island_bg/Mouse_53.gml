//if package_button_select == 1{
//	if not is_submenu_opened{
//		if hover_card_index != -1{
//			global.audio.play(snd_button,0,0)
//			var inst = instance_create_depth(room_width/2,room_height/2,depth-5,obj_card_edit_menu)
//			inst.target_card_index = hover_card_index
//			is_submenu_opened = true
//		}
//	}
//}
if not is_submenu_opened{
if hover_card_index != -1{
	global.audio.play(snd_button,0,0)
	select_card_index = hover_card_index
	//view_card_shape = 0

	// 关卡页：每点一次读一次关卡文件（与进关同一条读取链路：内容校验 + JSON 解析），
	// 不预生成全部关卡、也不在 Draw 里读；读不出来就是空数组，界面不显示奖励
	if (info_button_select == 3) {
		level_reward_id = global.level_id_list[select_card_index]
		level_reward_rows = info_island_level_reward_load(level_reward_id)
	}
}
}