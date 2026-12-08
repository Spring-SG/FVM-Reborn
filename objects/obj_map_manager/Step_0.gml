// 岛屿解锁提示窗开着时把 ESC 让给它自己处理（它的 Step 在本对象之后执行），
// 否则 ESC 会直接退回菜单房，把提示窗一起带走
if !global.console_open && !instance_exists(obj_island_notice) && keyboard_check_pressed(vk_escape){
	if instance_exists(obj_config_menu){
		panel_anim_close(obj_config_menu)
		obj_player_info_ui.menu_type = 0
	}
	else if instance_exists(obj_edit_menu){
		panel_anim_close(obj_edit_menu)
		obj_player_info_ui.menu_type = 0
	}
	else if instance_exists(obj_credits_menu){
		panel_anim_close(obj_credits_menu)
		obj_player_info_ui.menu_type = 0
	}
	else if instance_exists(obj_world_map_menu){
		panel_anim_close(obj_world_map_menu)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_package_bg){
		panel_anim_close(obj_package_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_info_island_bg){
		panel_anim_close(obj_info_island_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_shop_bg){
		panel_anim_close(obj_shop_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_task_bg){
		panel_anim_close(obj_task_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_craft_bg){
		panel_anim_close(obj_craft_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_cookbook_bg){
		panel_anim_close(obj_cookbook_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_tower_cake_bg){
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
		global.gui_stack.pop()
	}
	else if instance_exists(obj_camp_shop_bg){
		panel_anim_close(obj_camp_shop_bg)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else if instance_exists(obj_camp_port_menu){
		panel_anim_close(obj_camp_port_menu)
		obj_player_info_ui.menu_type = 0
		obj_world_map_button.world_map = 0
	}
	else{
		global.gui_stack.to(room_menu)
	}
}

if current_map_id != global.map_id && ds_map_exists(global.maps_map, global.map_id){
	instance_destroy(obj_levelselect_button)
	current_map_id = global.map_id
	var map_button_array = struct_get(ds_map_find_value(global.maps_map,current_map_id),"levels_data")
	var button_array_length = array_length(map_button_array)
	for(var i = 0 ; i <button_array_length ; i++){
		var button_struct = map_button_array[i]
		var inst = instance_create_depth(button_struct.button_x,button_struct.button_y,-2,obj_levelselect_button)
		inst.image_index = button_struct.button_index
		inst.target_level_id = button_struct.id
		inst.target_level_file_hard = button_struct.hard_level_file
		inst.target_level_file = button_struct.level_file
		inst.level_index = i
		inst.player_level_require = button_struct.player_level_require
		inst.pre_level_require = button_struct.pre_level_require
		inst.sprite_index = button_struct.button_spr
	}
	//切换地图时也要做一次检查
	island_notice_try_show()
	task_tip_check()
	camp_port_tip_check()
}