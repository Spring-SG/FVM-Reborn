if global.is_paused{
	exit
}

event_timer ++
{//（旧代码）硬编码的事件和地图物件
	if global.level_data.name == "布丁岛（日）" || global.level_data.name == "布丁岛（夜）"{
		if event_timer mod 1800 == 5{
			//(测试)生成老鼠洞
			var can_summon = true
			for(var i = 0 ; i < 100;i++){
				can_summon = true
				var pos_x = irandom_range(4,global.grid_cols-1)
				var pos_y = irandom_range(0,global.grid_rows-1)
				var cave_pos = get_world_position_from_grid(pos_x,pos_y)
				var plant_list = ds_grid_get(global.grid_plants,cave_pos.col,cave_pos.row)
				with obj_mouse_hole{
					var pos1 = get_grid_position_from_world(x,y)
					if(pos1.row == cave_pos.row && pos1.col == cave_pos.col){
						can_summon = false
					}
				}
				if ds_list_size(plant_list)>0{
					can_summon = false
				}
				if can_summon{
					instance_create_depth(cave_pos.x,cave_pos.y,-5,obj_mouse_hole)
					break
				}
			}
		}
	}

	if global.level_data.name == "咖喱岛（日）" || global.level_data.name == "咖喱岛（夜）"{
		if event_timer == 1{
			for(var i = 0 ; i < global.grid_rows ; i++){
				for(var j = 6 ; j < global.grid_cols+3;j++){
					var pos = get_world_position_from_grid(j,i)
					var fog = instance_create_depth(pos.x+10,pos.y-50,-800,obj_fog)
					fog.col = j
					fog.row = i
				}
			}
		}
	}

	if global.level_data.name == "深渊岛" || global.level_data.name == "可可岛（夜）"{
		if event_timer mod 1800 == 1799{
			var b_col = irandom_range(0,8)
			var b_row = irandom_range(0,6)
			var target_pos = get_world_position_from_grid(b_col,b_row) 
			var inst = instance_create_depth(target_pos.x+10,target_pos.y-room_height,-500,obj_bat_mouse_target)
			inst.target_col = b_col
			inst.target_row = b_row
			var bat = instance_create_depth(target_pos.x+10,target_pos.y-room_height,-500,obj_bat_mouse)
			bat.target_col = b_col
			bat.target_row = b_row
			bat.banding_target_inst = inst
		}
	}

	if (global.level_id == "mustard_cottage_daytime" || global.level_id == "tower_cake_7_1" || global.level_id == "tower_cake_7_2" || global.level_id == "tower_cake_8_1" || global.level_id == "tower_cake_8_2") && event_timer == 1{
		var obs_pos = get_world_position_from_grid(6,5)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 5
	}
	if global.level_id == "mustard_cottage_night" && event_timer == 1{
		var obs_pos = get_world_position_from_grid(6,1)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 1
	}
	if (global.level_id == "tower_cake_9_1" || global.level_id == "tower_cake_9_2") && event_timer == 1{
		var obs_pos = get_world_position_from_grid(6,2)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 2
	}
	if (global.level_id == "cheese_castle" || global.level_id == "tower_cake_10_1" || global.level_id == "tower_cake_10_2") && event_timer == 1{
		var obs_pos = get_world_position_from_grid(6,1)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 1
		var obs_pos2 = get_world_position_from_grid(6,5)
		var inst2 = instance_create_depth(obs_pos2.x,obs_pos2.y-35,-1200,obj_obstacle)
		inst2.row = 5
	}
	if global.level_id == "mint_beach_daytime" && event_timer == 1{
		var obs_pos = get_world_position_from_grid(5,0)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 0
		var obs_pos2 = get_world_position_from_grid(7,3)
		var inst2 = instance_create_depth(obs_pos2.x,obs_pos2.y-35,-1200,obj_obstacle)
		inst2.row = 3
		var obs_pos3 = get_world_position_from_grid(3,5)
		var inst3 = instance_create_depth(obs_pos3.x,obs_pos3.y-35,-1200,obj_obstacle)
		inst3.row = 5
	}
	if global.level_id == "mint_beach_night" && event_timer == 1{
		var obs_pos = get_world_position_from_grid(2,0)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 0
		var obs_pos2 = get_world_position_from_grid(1,3)
		var inst2 = instance_create_depth(obs_pos2.x,obs_pos2.y-35,-1200,obj_obstacle)
		inst2.row = 3
		var obs_pos3 = get_world_position_from_grid(8,3)
		var inst3 = instance_create_depth(obs_pos3.x,obs_pos3.y-35,-1200,obj_obstacle)
		inst3.row = 3
		var obs_pos4 = get_world_position_from_grid(5,6)
		var inst4 = instance_create_depth(obs_pos4.x,obs_pos4.y-35,-1200,obj_obstacle)
		inst4.row = 6
	}
	if global.level_id == "charcoal_jungle_daytime" && event_timer == 1{
		var obs_pos = get_world_position_from_grid(7,0)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 0
		var obs_pos2 = get_world_position_from_grid(3,1)
		var inst2 = instance_create_depth(obs_pos2.x,obs_pos2.y-35,-1200,obj_obstacle)
		inst2.row = 1
		var obs_pos3 = get_world_position_from_grid(5,5)
		var inst3 = instance_create_depth(obs_pos3.x,obs_pos3.y-35,-1200,obj_obstacle)
		inst3.row = 5
		var obs_pos4 = get_world_position_from_grid(6,6)
		var inst4 = instance_create_depth(obs_pos4.x,obs_pos4.y-35,-1200,obj_obstacle)
		inst4.row = 6
	}
	if global.level_id == "charcoal_jungle_night" && event_timer == 1{
		var obs_pos = get_world_position_from_grid(6,0)
		var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_obstacle)
		inst.row = 0
		var obs_pos2 = get_world_position_from_grid(6,1)
		var inst2 = instance_create_depth(obs_pos2.x,obs_pos2.y-35,-1200,obj_obstacle)
		inst2.row = 1
		var obs_pos3 = get_world_position_from_grid(4,4)
		var inst3 = instance_create_depth(obs_pos3.x,obs_pos3.y-35,-1200,obj_obstacle)
		inst3.row = 4
		var obs_pos4 = get_world_position_from_grid(4,5)
		var inst4 = instance_create_depth(obs_pos4.x,obs_pos4.y-35,-1200,obj_obstacle)
		inst4.row = 5
		var obs_pos5 = get_world_position_from_grid(1,6)
		var inst5 = instance_create_depth(obs_pos5.x,obs_pos5.y-35,-1200,obj_obstacle)
		inst5.row = 6
	}
	if (global.level_id == "macchiato_port" || global.level_id == "tower_cake_15_1" || global.level_id == "tower_cake_15_2") && event_timer == 1{
		var obs_pos = get_world_position_from_grid(8,1)
		var inst = instance_create_depth(obs_pos.x+5,obs_pos.y-35,-1200,obj_wind_tunnel)
		inst.row = 1
		var obs_pos2 = get_world_position_from_grid(8,3)
		var inst2 = instance_create_depth(obs_pos2.x+5,obs_pos2.y-35,-1200,obj_wind_tunnel)
		inst2.row = 3
		var obs_pos3 = get_world_position_from_grid(8,5)
		var inst3 = instance_create_depth(obs_pos3.x+5,obs_pos3.y-35,-1200,obj_wind_tunnel)
		inst3.row = 5
		var obs_pos4 = get_world_position_from_grid(6,2)
		var inst4 = instance_create_depth(obs_pos4.x+5,obs_pos4.y-35,-1200,obj_wind_tunnel)
		inst4.row = 2
		var obs_pos5 = get_world_position_from_grid(6,4)
		var inst5 = instance_create_depth(obs_pos5.x+5,obs_pos5.y-35,-1200,obj_wind_tunnel)
		inst5.row = 4
	}
	if (global.level_id == "jam_tribe_daytime" || global.level_id == "tower_cake_19_1" || global.level_id == "tower_cake_19_2") && event_timer == 1{
		var lava_pos_list = [
		[0,0,0,0,1,1,1,0,0],
		[0,0,0,0,1,0,1,0,0],
		[0,0,0,0,1,1,1,0,0],
		[0,0,0,1,1,1,0,0,0],
		[0,0,0,1,1,1,0,0,0],
		[0,0,0,1,0,1,0,0,0],
		[0,0,0,1,1,1,0,0,0]
		]
		for(var i = 0 ; i < array_length(lava_pos_list) ; i++){
			for(var j = 0 ; j < array_length(lava_pos_list[i]) ; j++){
			
				if lava_pos_list[i][j] == 1{ 
					var obs_pos = get_world_position_from_grid(j,i)
					var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_lava)
					inst.row = i
					inst.col = j
					inst.depth = calculate_plant_depth(j,i,"coffee")
				}
			}
		}
	}
	if (global.level_id == "jam_tribe_night" || global.level_id == "tower_cake_18_1" || global.level_id == "tower_cake_18_2") && event_timer == 1{
		var lava_pos_list = [
		[0,0,0,0,0,1,1,0,0],
		[0,0,0,0,0,0,1,0,0],
		[0,0,0,0,0,1,1,0,0],
		[0,0,0,0,1,1,0,0,0],
		[0,0,0,0,1,1,0,0,0],
		[0,0,0,0,0,1,0,0,0],
		[0,0,0,0,1,1,0,0,0]
		]
		for(var i = 0 ; i < array_length(lava_pos_list) ; i++){
			for(var j = 0 ; j < array_length(lava_pos_list[i]) ; j++){
			
				if lava_pos_list[i][j] == 1{ 
					var obs_pos = get_world_position_from_grid(j,i)
					var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_lava)
					inst.row = i
					inst.col = j
					inst.depth = calculate_plant_depth(j,i,"coffee")
				}
			}
		}
	}
	if (global.level_id == "snowcap_volcano" || global.level_id == "tower_cake_20_1" || global.level_id == "tower_cake_20_2") && event_timer == 1{
		var lava_pos_list = [
		[0,0,0,0,1,1,0,0,1],
		[0,0,0,0,0,0,0,0,1],
		[0,0,1,1,0,0,0,1,1],
		[0,0,0,0,0,0,0,0,0],
		[0,0,1,1,0,0,0,0,0],
		[0,0,0,1,0,1,0,0,1],
		[0,0,0,0,0,0,0,0,1]
		]
		for(var i = 0 ; i < array_length(lava_pos_list) ; i++){
			for(var j = 0 ; j < array_length(lava_pos_list[i]) ; j++){
			
				if lava_pos_list[i][j] == 1{ 
					var obs_pos = get_world_position_from_grid(j,i)
					var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_lava)
					inst.row = i
					inst.col = j
					inst.depth = calculate_plant_depth(j,i,"coffee")
				}
			}
		}
	}

	if (global.level_id == "mustard_cottage_daytime" || global.level_id == "mustard_cottage_night") && obj_battle.current_wave >= global.level_file.elite_wave && obj_battle.level_stage != "boss"{
		if event_timer mod 1800 == 5{
			var b_col = irandom_range(0,8)
			var b_row = irandom_range(0,6)
			var target_pos = get_world_position_from_grid(b_col,b_row) 
			var inst = instance_create_depth(target_pos.x,target_pos.y+38,-500,obj_pink_paul_tentacle)
		}
	}

	if global.level_id == "cheese_castle" && obj_battle.current_wave >= 2 && obj_battle.level_stage != "boss" && obj_battle.current_wave < global.level_file.elite_wave{
		if event_timer mod 1800 == 5{
			var b_col = irandom_range(0,8)
			var b_row = irandom_range(0,6)
			var target_pos = get_world_position_from_grid(b_col,b_row) 
			var inst = instance_create_depth(target_pos.x,target_pos.y+38,-500,obj_pink_paul_tentacle)
		}
	}

	if (global.level_id == "cheese_castle" && obj_battle.current_wave == 6 && obj_battle.current_subwave == 0)
	|| ((global.level_id == "tower_cake_10_1" || global.level_id == "tower_cake_10_2") && obj_battle.current_wave == 2 && obj_battle.current_subwave == 1){
		cheese_castle_anim_timer++
		if cheese_castle_anim_timer == 1{
			var inst = instance_create_depth(0,0,49,obj_map_change_effect)
			inst.map_spr = spr_cheese_castle
			inst.map_spr_index = 0
			obj_battle.map_spr_index = 1
		}
		else if cheese_castle_anim_timer == 45{
			var inst = instance_create_depth(0,0,49,obj_map_change_effect)
			inst.map_spr = spr_cheese_castle
			inst.map_spr_index = 1
			obj_battle.map_spr_index = 2
		}
		else if cheese_castle_anim_timer == 90{
			var inst = instance_create_depth(0,0,49,obj_map_change_effect)
			inst.map_spr = spr_cheese_castle
			inst.map_spr_index = 2
			obj_battle.map_spr_index = 3
		}
	
		if obj_battle.map_spr_index != 3{
		
			for(var i = 0 ; i < global.grid_rows ; i++){
				for(var j = 0 ; j < global.grid_cols ; j++){
					if global.grid_terrains[i][j].type == "water"{
						global.grid_terrains[i][j].type = "normal"
					}
				}
			}
		}
		with obj_card_parent{
			if plant_id == "wooden_plate"{
				instance_destroy()
			}
		}
	}

	if (global.level_id == "cheese_castle" && obj_battle.current_wave == 5 && obj_battle.current_subwave == 9 && obj_battle.wave_timer == 1)
	||((global.level_id == "tower_cake_10_1" || global.level_id == "tower_cake_10_2") && obj_battle.current_wave == 2 && obj_battle.current_subwave == 0 && obj_battle.wave_timer == 1){
		for(var i = 0 ; i < 7 ; i ++){
			global.row_feature[i] = "land"
		}
	}

	if global.level_id == "cotton_candy_sky_daytime" || global.level_id == "tower_cake_16_1" || global.level_id == "tower_cake_16_2"{
		if event_timer mod 1800 == 1799{
			can_cloud_hole_summon = true
		}
		if event_timer == 1{
			for(var i = 2 ; i < global.grid_cols  ; i ++){
				for(var j = 0 ; j < global.grid_rows  ; j ++){
					var cloud_pos = get_world_position_from_grid(i,j)
					var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,10,obj_cloud)
					cloud_inst.image_index = cloud_count mod 2
					cloud_inst.depth += cloud_count mod 2
					cloud_inst.image_alpha = 1
				}
				cloud_count ++
			}
		}
		if event_timer mod 480 == 1{
			var hole_row = -1
			if can_cloud_hole_summon{
				hole_row = irandom_range(0,global.grid_rows-1)
			}
			for(var i = 0 ; i < global.grid_rows  ; i ++){
				var cloud_pos = get_world_position_from_grid(9,i)
				var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,10,obj_cloud)
				cloud_inst.image_index = cloud_count mod 2
				cloud_inst.depth += cloud_count mod 2
				if i == hole_row{
					cloud_inst.is_hole = true
				}
			}
			can_cloud_hole_summon = false
			cloud_count ++
		}
	}
	if global.level_id == "cotton_candy_sky_night" || global.level_id == "tower_cake_17_1" || global.level_id == "tower_cake_17_2"{
		if event_timer mod 1800 == 1799{
			can_cloud_hole_summon = true
		}
		if event_timer == 1{
			for(var i = 2 ; i < global.grid_cols  ; i ++){
				for(var j = 0 ; j < global.grid_rows  ; j ++){
					var cloud_pos = get_world_position_from_grid(i,j)
					var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,10,obj_cloud)
					cloud_inst.image_index = cloud_count mod 2
					cloud_inst.depth += cloud_count mod 2
					cloud_inst.image_alpha = 1
					cloud_inst.sprite_index = spr_cloud_night
				}
				cloud_count ++
			}
		}
		if event_timer mod 480 == 1{
			var hole_row = -1
			if can_cloud_hole_summon{
				hole_row = irandom_range(0,global.grid_rows-1)
			}
			for(var i = 0 ; i < global.grid_rows  ; i ++){
				var cloud_pos = get_world_position_from_grid(9,i)
				var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,10,obj_cloud)
				cloud_inst.image_index = cloud_count mod 2
				cloud_inst.depth += cloud_count mod 2
				cloud_inst.sprite_index = spr_cloud_night
				if i == hole_row{
					cloud_inst.is_hole = true
				}
			}
			can_cloud_hole_summon = false
			cloud_count ++
		}
	}
}

//为版本号大于1.5的关卡执行事件
if is_real(global.level_file.version){
	if global.level_file.version >= 1.5{
		var event_list = struct_get(global.level_file,"events")
		//遍历事件数组
		for(var i = 0 ; i < array_length(event_list) ; i++){
			//处理蝙蝠鼠生成事件
			if event_list[i].id == "bat_mouse_spawn"{
				if event_timer mod (event_list[i].interval*60) == (event_list[i].interval*60-1){
					for(var __count__ = 0 ; __count__ < event_list[i].mouse_amount ; __count__++){
						var b_col = irandom_range(0,global.grid_cols-1)
						var b_row = irandom_range(0,global.grid_rows-1)
						var target_pos = get_world_position_from_grid(b_col,b_row) 
						var inst = instance_create_depth(target_pos.x+10,target_pos.y-room_height,-500,obj_bat_mouse_target)
						inst.target_col = b_col
						inst.target_row = b_row
						var bat = instance_create_depth(target_pos.x+10,target_pos.y-room_height,-500,obj_bat_mouse)
						bat.target_col = b_col
						bat.target_row = b_row
						bat.banding_target_inst = inst
					}
				}
			}
			//处理老鼠洞生成事件
			if event_list[i].id == "mouse_hole_spawn"{
				if event_timer mod (event_list[i].interval*60) == 5{
					for(var __count__ = 0 ; __count__ < event_list[i].hole_amount ; __count__++){
						var can_summon = true
						for(var hole_try_count = 0 ; hole_try_count < 100;hole_try_count++){
							can_summon = true
							var pos_x = irandom_range(4,global.grid_cols-1)
							var pos_y = irandom_range(0,global.grid_rows-1)
							var cave_pos = get_world_position_from_grid(pos_x,pos_y)
							var plant_list = ds_grid_get(global.grid_plants,cave_pos.col,cave_pos.row)
							with obj_mouse_hole{
								var pos1 = get_grid_position_from_world(x,y)
								if(pos1.row == cave_pos.row && pos1.col == cave_pos.col){
									can_summon = false
								}
							}
							if ds_list_size(plant_list)>0 or global.grid_terrains[cave_pos.row][cave_pos.col].type == "water"{
								can_summon = false
							}
							if can_summon{
								instance_create_depth(cave_pos.x,cave_pos.y,-5,obj_mouse_hole)
								break
							}
						}
					}
				}
			}
			//处理突袭鼠生成事件
			if event_list[i].id == "assault_mouse_spawn"{
				if event_timer mod (event_list[i].interval*60) == (event_list[i].interval*60-1){
					for(var __count__ = 0 ; __count__ < event_list[i].mouse_amount ; __count__++){
						for(var assault_try = 0 ; assault_try < 100 ; assault_try ++){
							var b_col = irandom_range(4,global.grid_cols-1)
							var b_row = irandom_range(0,global.grid_rows-1)
							var target_pos = get_world_position_from_grid(b_col,b_row)
							if global.grid_terrains[b_row][b_col].type == "water"{
								var inst = instance_create_depth(target_pos.x+10,target_pos.y+33,-500,obj_assault_mouse)
								inst.grid_col = b_col
								inst.grid_row = b_row
								break
							}
						}
					}
				}
			}
			//处理迷雾生成
			if event_list[i].id == "fog_spawn"{
				if event_timer == 1{
					for(var f_row = 0 ; f_row < global.grid_rows ; f_row++){
						for(var j = clamp(global.grid_cols-event_list[i].fog_cols,0,global.grid_cols-1) ; j < global.grid_cols+3;j++){
							if array_get_index(event_list[i].fog_rows,f_row+1) != -1{
								var pos = get_world_position_from_grid(j,f_row)
								var fog = instance_create_depth(pos.x+10,pos.y-50,-800,obj_fog)
								fog.col = j
								fog.row = f_row
							}
						}
					}
				}
			}
			//处理沙漠龙卷风
			//参数：start_col / start_row 初始列、行
			//      x_speed / y_speed 每帧位移（像素）
			//      spawn_interval    生成间隔（秒），0 或缺省表示整关只在开局生成一次
			if event_list[i].id == "desert_tornado"{
				var tornado_interval = 0
				if variable_struct_exists(event_list[i],"spawn_interval"){
					tornado_interval = event_list[i].spawn_interval
				}
				else if variable_struct_exists(event_list[i],"interval"){
					tornado_interval = event_list[i].interval
				}
				var tornado_spawn = false
				if tornado_interval > 0 && (event_timer-1) mod round(tornado_interval*60) == round(tornado_interval*60)-5{
					tornado_spawn = true
				}
				if tornado_spawn{
					var tornado_col = global.grid_cols-1
					var tornado_row = 3
					var tornado_x_speed = -1
					var tornado_y_speed = 0
					if variable_struct_exists(event_list[i],"start_col"){
						tornado_col = event_list[i].start_col
					}
					if variable_struct_exists(event_list[i],"start_row"){
						tornado_row = event_list[i].start_row
					}
					if variable_struct_exists(event_list[i],"x_speed"){
						tornado_x_speed = event_list[i].x_speed
					}
					if variable_struct_exists(event_list[i],"y_speed"){
						tornado_y_speed = event_list[i].y_speed
					}
					var tornado_inst = instance_create_depth(0,0,-750,obj_desert_tornado)
					tornado_inst.col = tornado_col
					tornado_inst.row = tornado_row
					tornado_inst.x_speed = tornado_x_speed
					tornado_inst.y_speed = tornado_y_speed
				}
			}
			//处理沙漠沙尘暴
			//参数：init_delay 初始生成延迟（秒）
			//      init_cols 初始沙尘暴列数
			//      advance_interval 每隔多少秒向左侧多推进一列
			//      respawn_delay 被换气扇吹散后等多少秒重生（独立参数，不取换气扇的 cycle）
			if event_list[i].id == "desert_sandstorm"{
				if event_timer == 1{
					var sandstorm_ctrl = instance_create_depth(0,0,0,obj_desert_sandstorm_controller)
					if variable_struct_exists(event_list[i],"init_delay"){
						sandstorm_ctrl.init_delay = event_list[i].init_delay
					}
					if variable_struct_exists(event_list[i],"init_cols"){
						sandstorm_ctrl.init_cols = event_list[i].init_cols
					}
					if variable_struct_exists(event_list[i],"advance_interval"){
						sandstorm_ctrl.advance_interval = event_list[i].advance_interval
					}
					if variable_struct_exists(event_list[i],"respawn_delay"){
						sandstorm_ctrl.respawn_delay = event_list[i].respawn_delay
					}
				}
			}
			//处理暴风雪
			//参数：interval 生成间隔（秒）
			//随机格排除：每行最左两格 / 最右两格，每列最上两格 / 最下两格
			if event_list[i].id == "snowstorm"{
				var snowstorm_interval = 0
				if variable_struct_exists(event_list[i],"interval"){
					snowstorm_interval = event_list[i].interval
				}
				if snowstorm_interval > 0{
					var snowstorm_period = round(snowstorm_interval * 60)
					if event_timer mod snowstorm_period == snowstorm_period - 1{
						var snowstorm_col_min = 2
						var snowstorm_col_max = global.grid_cols - 3
						var snowstorm_row_min = 2
						var snowstorm_row_max = global.grid_rows - 3
						if snowstorm_col_max >= snowstorm_col_min && snowstorm_row_max >= snowstorm_row_min{
							var snowstorm_col = irandom_range(snowstorm_col_min,snowstorm_col_max)
							var snowstorm_row = irandom_range(snowstorm_row_min,snowstorm_row_max)
							var snowstorm_pos = get_world_position_from_grid(snowstorm_col,snowstorm_row)
							// -400：在全部卡片（-10 ~ -330）之前、子弹与爆炸（-500 起）之后
							instance_create_depth(snowstorm_pos.x,snowstorm_pos.y,-400,obj_snowstorm)
						}
					}
				}
			}
			//处理云和云洞生成
			if event_list[i].id == "cloud"{
				if event_timer mod (event_list[i].interval*60) == (event_list[i].interval*60 - 1){
					can_cloud_hole_summon = true
				}
				if event_timer == 1{
					for(var c_col = 2 ; c_col < global.grid_cols  ; c_col ++){
						for(var c_row = 0 ; c_row < global.grid_rows  ; c_row ++){
							if array_get_index(event_list[i].cloud_rows,c_row+1) != -1{
								var cloud_pos = get_world_position_from_grid(c_col,c_row)
								var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,30,obj_cloud)
								cloud_inst.image_index = cloud_count mod 2
								cloud_inst.depth += cloud_count mod 2
								cloud_inst.image_alpha = 1
								if event_list[i].cloud_type == "night"{
									cloud_inst.sprite_index = spr_cloud_night
								}
								if global.map_id == "floating_island"{
									cloud_inst.y -= 20
								}
							}
						}
						cloud_count ++
					}
				}
				if event_timer mod 480 == 1{
					var hole_row = -1
					if can_cloud_hole_summon{
						hole_row = irandom_range(0,array_length(event_list[i].cloud_rows)-1)
					}
					for(var c_row = 0 ; c_row < global.grid_rows  ; c_row ++){
						if array_get_index(event_list[i].cloud_rows,c_row+1) != -1{
							var cloud_pos = get_world_position_from_grid(9,c_row)
							var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,30,obj_cloud)
							cloud_inst.image_index = cloud_count mod 2
							cloud_inst.depth += cloud_count mod 2
							if event_list[i].cloud_type == "night"{
								cloud_inst.sprite_index = spr_cloud_night
							}
							if can_cloud_hole_summon{
								if c_row+1 == event_list[i].cloud_rows[hole_row]{
									cloud_inst.is_hole = true
								}
							}
							if global.map_id == "floating_island"{
								cloud_inst.y -= 20
							}
						}
					}
					can_cloud_hole_summon = false
					cloud_count ++
				}
			}
			//处理静态云
			if event_list[i].id == "static_cloud"{
				if event_timer == 1{
					for(var c_col = 0 ; c_col < 2  ; c_col ++){
						for(var c_row = 0 ; c_row < global.grid_rows  ; c_row ++){
							if array_get_index(event_list[i].cloud_rows,c_row+1) != -1{
								var cloud_pos = get_world_position_from_grid(c_col,c_row)
								var cloud_inst = instance_create_depth(cloud_pos.x,cloud_pos.y-10,35,obj_static_cloud)
								if event_list[i].cloud_type == "night"{
									cloud_inst.sprite_index = spr_cloud_night
								}
								if global.map_id == "floating_island"{
									cloud_inst.y -= 20
								}
							}
						}
					}
				}
			}
			//处理退潮事件
			if event_list[i].id == "tide_cheese_castle"{
				if obj_battle.current_wave == event_list[i].target_wave && obj_battle.current_subwave == 0 && obj_battle.wave_timer == 1{
					for(var c_row = 0 ; c_row < 7 ; c_row ++){
						global.row_feature[c_row] = "land"
					}
				}
				if obj_battle.current_wave == event_list[i].target_wave && obj_battle.current_subwave == 1{
					cheese_castle_anim_timer++
					if cheese_castle_anim_timer == 1{
						var inst = instance_create_depth(0,0,49,obj_map_change_effect)
						inst.map_spr = spr_cheese_castle
						inst.map_spr_index = 0
						obj_battle.map_spr_index = 1
					}
					else if cheese_castle_anim_timer == 45{
						var inst = instance_create_depth(0,0,49,obj_map_change_effect)
						inst.map_spr = spr_cheese_castle
						inst.map_spr_index = 1
						obj_battle.map_spr_index = 2
					}
					else if cheese_castle_anim_timer == 90{
						var inst = instance_create_depth(0,0,49,obj_map_change_effect)
						inst.map_spr = spr_cheese_castle
						inst.map_spr_index = 2
						obj_battle.map_spr_index = 3
					}
	
					if obj_battle.map_spr_index != 3{
		
						for(var c_row = 0 ; c_row < global.grid_rows ; c_row++){
							for(var j = 0 ; j < global.grid_cols ; j++){
								if global.grid_terrains[c_row][j].type == "water"{
									global.grid_terrains[c_row][j].type = "normal"
								}
							}
						}
					}
					with obj_card_parent{
						if plant_id == "wooden_plate"{
							instance_destroy()
						}
					}
				}
				
			}
			//处理浮空岛移动板块事件
			if event_list[i].id == "moving_platform"{
				if event_timer == 1{
					if event_list[i].plat_type == 0{//茴香竹筏类型
						// 平台1：位于 1~4 列，0~4 行，初始向向下移动
						var pos1 = get_world_position_from_grid(1, 0)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat1.sprite_index = spr_fennel_raft_platform_daytime
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_fennel_raft_platform_night
						}
						plat1.start_col = 1
						plat1.start_row = 0
						plat1.width = 4
						plat1.length = 5
						plat1.move_distance = 2
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0; // 初始位置：偏移0格
						plat1.initial_idle_duration = 0; // 初始停顿时间

						// 平台2：位于 5~8 列，2~6 行，初始向上移动
						var pos2 = get_world_position_from_grid(5, 2)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat2.sprite_index = spr_fennel_raft_platform_daytime
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_fennel_raft_platform_night
						}
						plat2.start_col = 5
						plat2.start_row = 2
						plat2.width = 4
						plat2.length = 5
						plat2.move_distance = 2
						plat2.move_direction = -1
						plat2.boundary_idle_duration = 480; // 边界停留时间
						plat2.move_speed = 0.005;
						plat2.initial_offset = 0; // 初始位置：偏移0格
						plat2.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 1{//孜然断桥类型
						var pos1 = get_world_position_from_grid(3, 1)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat1.sprite_index = spr_cumin_bridge_platform_daytime
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_cumin_bridge_platform_night
						}
						plat1.move_axis = "x"
						plat1.start_col = 3
						plat1.start_row = 1
						plat1.width = 4
						plat1.length = 1
						plat1.move_distance = 2
						plat1.move_direction = -1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 2;
						plat1.initial_idle_duration = 0; // 初始停顿时间

						var pos2 = get_world_position_from_grid(2, 2)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat2.sprite_index = spr_cumin_bridge_platform_daytime
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_cumin_bridge_platform_night
						}
						plat2.move_axis = "x"
						plat2.start_col = 2
						plat2.start_row = 2
						plat2.width = 4
						plat2.length = 1
						plat2.move_distance = 3
						plat2.move_direction = 1
						plat2.boundary_idle_duration = 480; // 边界停留时间
						plat2.move_speed = 0.005;
						plat2.initial_offset = 0;
						plat2.initial_idle_duration = 0; // 初始停顿时间

						var pos3 = get_world_position_from_grid(3, 3)
						var plat3 = instance_create_depth(pos3.x - global.grid_cell_size_x/2, pos3.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat3.sprite_index = spr_cumin_bridge_platform_daytime
						if event_list[i].time_feature == "night"{
							plat3.sprite_index = spr_cumin_bridge_platform_night
						}
						plat3.move_axis = "x"
						plat3.start_col = 3
						plat3.start_row = 3
						plat3.width = 4
						plat3.length = 1
						plat3.move_distance = 2
						plat3.move_direction = -1
						plat3.boundary_idle_duration = 480; // 边界停留时间
						plat3.move_speed = 0.005;
						plat3.initial_offset = 2;
						plat3.initial_idle_duration = 0; // 初始停顿时间

						var pos4 = get_world_position_from_grid(2, 4)
						var plat4 = instance_create_depth(pos4.x - global.grid_cell_size_x/2, pos4.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat4.sprite_index = spr_cumin_bridge_platform_daytime
						if event_list[i].time_feature == "night"{
							plat4.sprite_index = spr_cumin_bridge_platform_night
						}
						plat4.move_axis = "x"
						plat4.start_col = 2
						plat4.start_row = 4
						plat4.width = 4
						plat4.length = 1
						plat4.move_distance = 3
						plat4.move_direction = 1
						plat4.boundary_idle_duration = 480; // 边界停留时间
						plat4.move_speed = 0.005;
						plat4.initial_offset = 0;
						plat4.initial_idle_duration = 0; // 初始停顿时间

						var pos5 = get_world_position_from_grid(3, 5)
						var plat5 = instance_create_depth(pos5.x - global.grid_cell_size_x/2, pos5.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat5.sprite_index = spr_cumin_bridge_platform_daytime
						if event_list[i].time_feature == "night"{
							plat5.sprite_index = spr_cumin_bridge_platform_night
						}
						plat5.move_axis = "x"
						plat5.start_col = 3
						plat5.start_row = 5
						plat5.width = 4
						plat5.length = 1
						plat5.move_distance = 2
						plat5.move_direction = -1
						plat5.boundary_idle_duration = 480; // 边界停留时间
						plat5.move_speed = 0.005;
						plat5.initial_offset = 2;
						plat5.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 2{//卤料花园类型
						var pos1 = get_world_position_from_grid(0, 0)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat1.sprite_index = spr_marinade_garden_platform
						plat1.move_axis = "x"
						plat1.start_col = 0
						plat1.start_row = 0
						plat1.width = 6
						plat1.length = 7
						plat1.move_distance = 3
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0; // 初始位置：偏移0格
						plat1.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 3{//月桂天空类型
						var pos1 = get_world_position_from_grid(0, 0)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 40, 800, obj_platform)
						plat1.sprite_index = spr_laurel_sky_platform_daytime
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_laurel_sky_platform_night
						}
						plat1.move_axis = "x"
						plat1.start_col = 0
						plat1.start_row = 0
						plat1.width = 5
						plat1.length = 2
						plat1.move_distance = 4
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0; // 初始停顿时间

						var pos2 = get_world_position_from_grid(4, 5)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 40, 800, obj_platform)
						plat2.sprite_index = spr_laurel_sky_platform_daytime
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_laurel_sky_platform_night
						}
						plat2.move_axis = "x"
						plat2.start_col = 4
						plat2.start_row = 5
						plat2.width = 5
						plat2.length = 2
						plat2.move_distance = 4
						plat2.move_direction = -1
						plat2.boundary_idle_duration = 480; // 边界停留时间
						plat2.move_speed = 0.005;
						plat2.initial_offset = 0;
						plat2.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 4{//香叶空港类型
						var pos1 = get_world_position_from_grid(0, 1)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 30, 800, obj_platform)
						plat1.sprite_index = spr_bayleaf_airport_platform_daytime
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_bayleaf_airport_platform_night
						}
						plat1.move_axis = "x"
						plat1.start_col = 0
						plat1.start_row = 1
						plat1.width = 4
						plat1.length = 1
						plat1.move_distance = 5
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0; // 初始停顿时间

						var pos2 = get_world_position_from_grid(0, 3)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 30, 800, obj_platform)
						plat2.sprite_index = spr_bayleaf_airport_platform_daytime
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_bayleaf_airport_platform_night
						}
						plat2.move_axis = "x"
						plat2.start_col = 0
						plat2.start_row = 3
						plat2.width = 4
						plat2.length = 1
						plat2.move_distance = 5
						plat2.move_direction = 1
						plat2.boundary_idle_duration = 480; // 边界停留时间
						plat2.move_speed = 0.005;
						plat2.initial_offset = 2;
						plat2.initial_idle_duration = 0; // 初始停顿时间

						var pos3 = get_world_position_from_grid(5, 5)
						var plat3 = instance_create_depth(pos3.x - global.grid_cell_size_x/2, pos3.y - global.grid_cell_size_y/2 - 30, 800, obj_platform)
						plat3.sprite_index = spr_bayleaf_airport_platform_daytime
						if event_list[i].time_feature == "night"{
							plat3.sprite_index = spr_bayleaf_airport_platform_night
						}
						plat3.move_axis = "x"
						plat3.start_col = 5
						plat3.start_row = 5
						plat3.width = 4
						plat3.length = 1
						plat3.move_distance = 5
						plat3.move_direction = -1
						plat3.boundary_idle_duration = 480; // 边界停留时间
						plat3.move_speed = 0.005;
						plat3.initial_offset = 0;
						plat3.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 5{//香料飞船类型
						var pos1 = get_world_position_from_grid(0, 2)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 30, 800, obj_platform)
						plat1.sprite_index = spr_spice_airship_platform
						plat1.move_axis = "x"
						plat1.start_col = 0
						plat1.start_row = 2
						plat1.width = 6
						plat1.length = 3
						plat1.move_distance = 3
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 480; // 边界停留时间
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0; // 初始停顿时间
					}
					if event_list[i].plat_type == 6{//花椒浮岛类型
						var pos1 = get_world_position_from_grid(3, 0)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2+3, pos1.y - global.grid_cell_size_y/2 - 38, 800, obj_platform)
						plat1.sprite_index = spr_pepper_floating_isle_platform_daytime_1
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_pepper_floating_isle_platform_night_1
						}
						plat1.move_axis = "x"
						plat1.start_col = 3
						plat1.start_row = 0
						plat1.width = 3
						plat1.length = 2
						plat1.move_distance = 3
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 510;
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0;

						var pos3 = get_world_position_from_grid(3, 5)
						var plat3 = instance_create_depth(pos3.x - global.grid_cell_size_x/2+3, pos3.y - global.grid_cell_size_y/2 - 38, 800, obj_platform)
						plat3.sprite_index = spr_pepper_floating_isle_platform_daytime_3
						if event_list[i].time_feature == "night"{
							plat3.sprite_index = spr_pepper_floating_isle_platform_night_3
						}
						plat3.move_axis = "x"
						plat3.start_col = 3
						plat3.start_row = 5
						plat3.width = 3
						plat3.length = 2
						plat3.move_distance = 3
						plat3.move_direction = -1
						plat3.boundary_idle_duration = 510;
						plat3.move_speed = 0.005;
						plat3.initial_offset = 0;
						plat3.initial_idle_duration = 0;

						var pos2 = get_world_position_from_grid(1, 2)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2+7, pos2.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat2.sprite_index = spr_pepper_floating_isle_platform_daytime_2
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_pepper_floating_isle_platform_night_2
						}
						plat2.move_axis = "y"
						plat2.start_col = 1
						plat2.start_row = 2
						plat2.width = 2
						plat2.length = 3
						plat2.move_distance = 2
						plat2.move_direction = -1
						plat2.boundary_idle_duration = 710;
						plat2.move_speed = 0.005;
						plat2.initial_offset = 0;
						plat2.initial_idle_duration = 0;

						var pos4 = get_world_position_from_grid(6, 2)
						var plat4 = instance_create_depth(pos4.x - global.grid_cell_size_x/2+5, pos4.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat4.sprite_index = spr_pepper_floating_isle_platform_daytime_4
						if event_list[i].time_feature == "night"{
							plat4.sprite_index = spr_pepper_floating_isle_platform_night_4
						}
						plat4.move_axis = "y"
						plat4.start_col = 6
						plat4.start_row = 2
						plat4.width = 2
						plat4.length = 3
						plat4.move_distance = 2
						plat4.move_direction = 1
						plat4.boundary_idle_duration = 710;
						plat4.move_speed = 0.005;
						plat4.initial_offset = 0;
						plat4.initial_idle_duration = 0;
					}
					if event_list[i].plat_type == 7{//丁香彩虹类型
						var pos1 = get_world_position_from_grid(0, 0)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat1.sprite_index = spr_lilac_rainbow_platform_daytime_1
						if event_list[i].time_feature == "night"{
							plat1.sprite_index = spr_lilac_rainbow_platform_night_1
						}
						plat1.move_axis = "x"
						plat1.start_col = 0
						plat1.start_row = 0
						plat1.width = 5
						plat1.length = 1
						plat1.move_distance = 4
						plat1.move_direction = 1
						plat1.boundary_idle_duration = 840;
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0;

						var pos2 = get_world_position_from_grid(0, 1)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat2.sprite_index = spr_lilac_rainbow_platform_daytime_2
						if event_list[i].time_feature == "night"{
							plat2.sprite_index = spr_lilac_rainbow_platform_night_2
						}
						plat2.move_axis = "x"
						plat2.start_col = 0
						plat2.start_row = 1
						plat2.width = 5
						plat2.length = 1
						plat2.move_distance = 4
						plat2.move_direction = 1
						plat2.boundary_idle_duration = 840;
						plat2.move_speed = 0.005;
						plat2.initial_offset = 1;
						plat2.initial_idle_duration = 0;

						var pos3 = get_world_position_from_grid(0, 2)
						var plat3 = instance_create_depth(pos3.x - global.grid_cell_size_x/2, pos3.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat3.sprite_index = spr_lilac_rainbow_platform_daytime_3
						if event_list[i].time_feature == "night"{
							plat3.sprite_index = spr_lilac_rainbow_platform_night_3
						}
						plat3.move_axis = "x"
						plat3.start_col = 0
						plat3.start_row = 2
						plat3.width = 5
						plat3.length = 1
						plat3.move_distance = 4
						plat3.move_direction = 1
						plat3.boundary_idle_duration = 840;
						plat3.move_speed = 0.005;
						plat3.initial_offset = 2;
						plat3.initial_idle_duration = 0;

						var pos4 = get_world_position_from_grid(0, 3)
						var plat4 = instance_create_depth(pos4.x - global.grid_cell_size_x/2, pos4.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat4.sprite_index = spr_lilac_rainbow_platform_daytime_4
						if event_list[i].time_feature == "night"{
							plat4.sprite_index = spr_lilac_rainbow_platform_night_4
						}
						plat4.move_axis = "x"
						plat4.start_col = 0
						plat4.start_row = 3
						plat4.width = 5
						plat4.length = 1
						plat4.move_distance = 4
						plat4.move_direction = 1
						plat4.boundary_idle_duration = 840;
						plat4.move_speed = 0.005;
						plat4.initial_offset = 3;
						plat4.initial_idle_duration = 0;

						var pos5 = get_world_position_from_grid(0, 4)
						var plat5 = instance_create_depth(pos5.x - global.grid_cell_size_x/2, pos5.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat5.sprite_index = spr_lilac_rainbow_platform_daytime_5
						if event_list[i].time_feature == "night"{
							plat5.sprite_index = spr_lilac_rainbow_platform_night_5
						}
						plat5.move_axis = "x"
						plat5.start_col = 0
						plat5.start_row = 4
						plat5.width = 5
						plat5.length = 1
						plat5.move_distance = 4
						plat5.move_direction = 1
						plat5.boundary_idle_duration = 840;
						plat5.move_speed = 0.005;
						plat5.initial_offset = 4;
						plat5.initial_idle_duration = 0;

						var pos6 = get_world_position_from_grid(0, 5)
						var plat6 = instance_create_depth(pos6.x - global.grid_cell_size_x/2, pos6.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat6.sprite_index = spr_lilac_rainbow_platform_daytime_6
						if event_list[i].time_feature == "night"{
							plat6.sprite_index = spr_lilac_rainbow_platform_night_6
						}
						plat6.move_axis = "x"
						plat6.start_col = 0
						plat6.start_row = 5
						plat6.width = 5
						plat6.length = 1
						plat6.move_distance = 4
						plat6.move_direction = 1
						plat6.boundary_idle_duration = 840;
						plat6.move_speed = 0.005;
						plat6.initial_offset = 3;
						plat6.initial_idle_duration = 0;

						var pos7 = get_world_position_from_grid(0, 6)
						var plat7 = instance_create_depth(pos7.x - global.grid_cell_size_x/2, pos7.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat7.sprite_index = spr_lilac_rainbow_platform_daytime_7
						if event_list[i].time_feature == "night"{
							plat7.sprite_index = spr_lilac_rainbow_platform_night_7
						}
						plat7.move_axis = "x"
						plat7.start_col = 0
						plat7.start_row = 6
						plat7.width = 5
						plat7.length = 1
						plat7.move_distance = 4
						plat7.move_direction = 1
						plat7.boundary_idle_duration = 840;
						plat7.move_speed = 0.005;
						plat7.initial_offset = 2;
						plat7.initial_idle_duration = 0;
					}
					if event_list[i].plat_type == 8{//十三香中心岛类型
						var pos1 = get_world_position_from_grid(2, 1)
						var plat1 = instance_create_depth(pos1.x - global.grid_cell_size_x/2, pos1.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat1.sprite_index = spr_spices_central_isle_platform_1
						plat1.move_axis = "y"
						plat1.start_col = 2
						plat1.start_row = 1
						plat1.width = 3
						plat1.length = 1
						plat1.move_distance = 1
						plat1.move_direction = -1
						plat1.boundary_idle_duration = 700;
						plat1.move_speed = 0.005;
						plat1.initial_offset = 0;
						plat1.initial_idle_duration = 0;

						var pos2 = get_world_position_from_grid(4, 5)
						var plat2 = instance_create_depth(pos2.x - global.grid_cell_size_x/2, pos2.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat2.sprite_index = spr_spices_central_isle_platform_1
						plat2.move_axis = "y"
						plat2.start_col = 4
						plat2.start_row = 5
						plat2.width = 3
						plat2.length = 1
						plat2.move_distance = 1
						plat2.move_direction = 1
						plat2.boundary_idle_duration = 700;
						plat2.move_speed = 0.005;
						plat2.initial_offset = 0;
						plat2.initial_idle_duration = 0;

						var pos3 = get_world_position_from_grid(5, 1)
						var plat3 = instance_create_depth(pos3.x - global.grid_cell_size_x/2, pos3.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat3.sprite_index = spr_spices_central_isle_platform_2
						plat3.move_axis = "y"
						plat3.start_col = 5
						plat3.start_row = 1
						plat3.width = 1
						plat3.length = 3
						plat3.move_distance = 1
						plat3.move_direction = -1
						plat3.boundary_idle_duration = 700;
						plat3.move_speed = 0.005;
						plat3.initial_offset = 0;
						plat3.initial_idle_duration = 0;

						var pos4 = get_world_position_from_grid(3, 3)
						var plat4 = instance_create_depth(pos4.x - global.grid_cell_size_x/2, pos4.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat4.sprite_index = spr_spices_central_isle_platform_2
						plat4.move_axis = "y"
						plat4.start_col = 3
						plat4.start_row = 3
						plat4.width = 1
						plat4.length = 3
						plat4.move_distance = 1
						plat4.move_direction = 1
						plat4.boundary_idle_duration = 700;
						plat4.move_speed = 0.005;
						plat4.initial_offset = 0;
						plat4.initial_idle_duration = 0;

						var pos5 = get_world_position_from_grid(2, 3)
						var plat5 = instance_create_depth(pos5.x - global.grid_cell_size_x/2, pos5.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat5.sprite_index = spr_spices_central_isle_platform_3
						plat5.move_axis = "x"
						plat5.start_col = 2
						plat5.start_row = 3
						plat5.width = 1
						plat5.length = 3
						plat5.move_distance = 2
						plat5.move_direction = -1
						plat5.boundary_idle_duration = 500;
						plat5.move_speed = 0.005;
						plat5.initial_offset = 0;
						plat5.initial_idle_duration = 0;

						var pos6 = get_world_position_from_grid(6, 1)
						var plat6 = instance_create_depth(pos6.x - global.grid_cell_size_x/2, pos6.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat6.sprite_index = spr_spices_central_isle_platform_3
						plat6.move_axis = "x"
						plat6.start_col = 6
						plat6.start_row = 1
						plat6.width = 1
						plat6.length = 3
						plat6.move_distance = 2
						plat6.move_direction = 1
						plat6.boundary_idle_duration = 500;
						plat6.move_speed = 0.005;
						plat6.initial_offset = 0;
						plat6.initial_idle_duration = 0;

						var pos7 = get_world_position_from_grid(2, 2)
						var plat7 = instance_create_depth(pos7.x - global.grid_cell_size_x/2, pos7.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat7.sprite_index = spr_spices_central_isle_platform_4
						plat7.move_axis = "x"
						plat7.start_col = 2
						plat7.start_row = 2
						plat7.width = 3
						plat7.length = 1
						plat7.move_distance = 2
						plat7.move_direction = -1
						plat7.boundary_idle_duration = 500;
						plat7.move_speed = 0.005;
						plat7.initial_offset = 0;
						plat7.initial_idle_duration = 0;

						var pos8 = get_world_position_from_grid(4, 4)
						var plat8 = instance_create_depth(pos8.x - global.grid_cell_size_x/2, pos8.y - global.grid_cell_size_y/2 - 35, 800, obj_platform)
						plat8.sprite_index = spr_spices_central_isle_platform_4
						plat8.move_axis = "x"
						plat8.start_col = 4
						plat8.start_row = 4
						plat8.width = 3
						plat8.length = 1
						plat8.move_distance = 2
						plat8.move_direction = 1
						plat8.boundary_idle_duration = 500;
						plat8.move_speed = 0.005;
						plat8.initial_offset = 0;
						plat8.initial_idle_duration = 0;
					}
						
				}
			}
			//处理全屏海水事件
			if event_list[i].id == "full_seawater"{
				if event_timer == 1{
					for(var __count__ = 0 ; __count__ < global.grid_rows ; __count__++){
						for(var j = 0 ; j < global.grid_cols; j++){

							var obs_pos = get_world_position_from_grid(j,__count__)
							var inst = instance_create_depth(obs_pos.x,obs_pos.y-35,-1200,obj_seawater)
							inst.row = __count__
							inst.col = j
							inst.depth = calculate_plant_depth(j,__count__,"coffee")
						
						}
					}
				}
			}
			//处理人面曲奇生成事件
			if event_list[i].id == "face_cookie_spawn"{
				if event_timer > event_list[i].start_time*60{
					if (event_timer - event_list[i].start_time*60) mod (event_list[i].interval*60) == 5{
						for(var __count__ = 0 ; __count__ < event_list[i].cookie_amount ; __count__++){
							var can_summon = true
							for(var hole_try_count = 0 ; hole_try_count < 100;hole_try_count++){
								can_summon = true
								var pos_x = irandom_range(3,global.grid_cols-2)
								var pos_y = irandom_range(0,global.grid_rows-1)
								var cave_pos = get_world_position_from_grid(pos_x,pos_y)
								var plant_list = ds_grid_get(global.grid_plants,cave_pos.col,cave_pos.row)
								with obj_face_cookie{
									var pos1 = get_grid_position_from_world(x,y)
									if(pos1.row == cave_pos.row && pos1.col == cave_pos.col){
										can_summon = false
									}
								}
								if ds_list_size(plant_list)>0 or global.grid_terrains[cave_pos.row][cave_pos.col].type == "obstacle"{
									can_summon = false
								}
								if can_summon{
									var inst = instance_create_depth(cave_pos.x,cave_pos.y+15,-5,obj_face_cookie)
									if event_list[i].time_type == "night"{
										inst.sprite_index = spr_face_cookie_night
									}
									break
								}
							}
						}
					}
				}
			}
		}
	}
}
