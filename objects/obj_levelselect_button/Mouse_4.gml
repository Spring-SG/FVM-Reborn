if on_click && obj_player_info_ui.menu_type == 0 && unlock{
	pressed = true
    global.audio.play(snd_button, 0, 0);
	texture_prefetch("cards")
	if target_level_id == "tower_cake"{
		global.gui_stack.to(room_tower_cake)
	}
	else if target_level_id == "camp_shop"{
		instance_create_depth(room_width/2,room_height/2,-5,obj_camp_shop_bg)
		obj_player_info_ui.menu_type = 4
		obj_world_map_button.world_map = 2
	}
	else if target_level_id == "camp_port"{
		camp_port_tip_mark()   // 点过一次探险港口，按钮上方的引导提示永久消失
		instance_create_depth(room_width/2,room_height/2,-5,obj_camp_port_menu)
		obj_player_info_ui.menu_type = 4
		obj_world_map_button.world_map = 2
	}
	else{
		global.level_id = target_level_id;

		// 这是文件在 datafiles 目录下的相对路径
		var _file_path = "level_data/" + target_level_file; 
		if global.difficulty >= 2{
			_file_path = "level_data/" + target_level_file_hard; 
		}

		// 读取关卡文件并校验内存中的内容（GameMaker 会静默读坏文件，见 scripts/level_integrity）
		var _load_result = level_load_json_verified(_file_path);
		if (_load_result.is_failed()) {
			// 先退回地图，再提示读取失败；不要进备战房间
			level_load_failed_back_to_map(_file_path, _load_result.message);
			exit;
		}
		global.level_file = _load_result.data;

		var map_button_array = struct_get(ds_map_find_value(global.maps_map,global.map_id),"levels_data")
		global.level_data = map_button_array[level_index]
		show_debug_message(global.level_data)

		global.gui_stack.to(room_ready)
	}
}
if !unlock && obj_player_info_ui.menu_type == 0{
	if player_level_require > 80{
		show_notice("暂未开放，敬请期待！",60)
	}
	else{
		if global.save_data.player.level < player_level_require{
			show_notice("达到"+string(player_level_require)+"级以解锁此关",60)
		}
		else{
			show_notice("完成前置关卡以解锁此关",60)
		}
	}
}
