// 绘制事件
if (pnl_closing && pnl_o <= 0.001){ exit }   // 已经淡没了：一个像素都别再画出去

draw_set_alpha(0.5 * pnl_o);
// 绘制半透明遮罩
draw_rectangle_color(0, 0, room_width, room_height, c_black, c_black, c_black, c_black, false);
draw_set_alpha(1);

// 菜单内容全部先画进 anim_surf，最后分左右两半错开贴上（左半从左侧滑入、右半从右侧滑入，一起淡入）
if (!surface_exists(anim_surf)){
    anim_surf = surface_create(room_width, room_height)
}
surface_set_target(anim_surf)
draw_clear_alpha(c_black, 0)
draw_self()

// 绘制背包格子背景
draw_sprite_ext(spr_info_island_bg_1, 0, 530, room_height/2, 0.45, 0.45, 0, c_white, 1)

// 绘制玩家金币数量
draw_set_font(font_yuan); // 假设有一个字体font_main
draw_set_color(c_yellow);
draw_set_halign(fa_right);
draw_set_valign(fa_bottom);

draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_bottom);
draw_set_font(font_yuan)

// ── 页签切换：页面完全不动，只把「内容」换掉并让新内容淡入（等级 1）────────────────
// 页面内容单独录在 info_surface 里（下面三处 draw_surface_ext 乘 tab_fade 贴回），
// 「换页 + 淡入」只需要改这一个 alpha。
if (!variable_instance_exists(id, "tab_fade")) { tab_fade = 1; tab_fade_t = -1 }
if (variable_instance_exists(id, "tab_shown") && tab_shown != info_button_select) {
	tab_shown   = info_button_select
	tab_fade    = 0
	tab_fade_t  = 0
	// 切页签时钉住滚动位置：浮现期间内容不滑动，越界的记忆值夹回本页范围
	if (variable_instance_exists(id, "scroll_max")) { y_offset = clamp(y_offset_target, 0, scroll_max) }
	else { y_offset = y_offset_target }
	if (variable_instance_exists(id, "sr_rowv")) {
		for (var _k = 0; _k < array_length(sr_rowv); _k++) { sr_rowv[_k] = -1 }   // 换页后重新按行计时
	}
}
if (tab_fade_t >= 0) {
	if (!ui_anim_on(1)) { tab_fade = 1; tab_fade_t = -1 }
	else {
		tab_fade_t += ui_anim_dt()
		// 0.20s + 2 次幂（平方 ease-out）：前段不过冲，中间有可辨认区间
		tab_fade = ui_anim_ease(clamp(tab_fade_t / 0.20, 0, 1), 2)
		if (tab_fade_t >= 0.55) { tab_fade = 1; tab_fade_t = -1 }   // 给逐格浮现留出时间
	}
}

// ── 滚动浮现：每行一个计时器，新进视口的格子自己淡进来（动效等级 2）──
// 由"行进入视口"驱动，而非按位置切一条横线：不会留下半透明分界线，停下也不残留。
if (!variable_instance_exists(id, "sr_rowv")) { sr_rowv = array_create(info_rows + 2, -1) }
var _sr_i0 = max(0, floor((y_offset - 39.5) / 213));
var _sr_i1 = min(info_rows - 1, floor((y_offset + 700) / 213));   // 只算真正露出来的行（下沿往上留 80px）
for (var _sr_i = _sr_i0; _sr_i <= _sr_i1; _sr_i++){
if (sr_rowv[_sr_i] < 0) { sr_rowv[_sr_i] = 0 }
else if (sr_rowv[_sr_i] < 5) { sr_rowv[_sr_i] += ui_anim_dt() }
}

var _real_tab = info_button_select   // 页签动画期间先画「当前显示的那一页」，尾部还原
if (variable_instance_exists(id, "tab_shown")) info_button_select = tab_shown

if info_button_select == 1 {
	if surface_exists(info_surface){
		surface_set_target(info_surface)
		draw_clear_alpha(c_black,0)
    for(var i = 0 ; i < info_rows ; i++){
        for(var j = 0 ; j < info_cols ; j++){
			var _cag = cell_reveal_alpha(i, j);
			if j + i * info_cols == select_card_index{
				draw_sprite_ext(spr_info_island_info_bg, 1, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
			else{
				draw_sprite_ext(spr_info_island_info_bg, 0, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
        }
    }
    
    // 绘制所有已注册的植物卡片
    var card_index = 0;
    hover_card_index = -1; // 重置悬停卡片索引
    
    for(var i = 0; i < ds_list_size(global.player_deck); i += 2) {
        var card_id = global.player_deck[| i];
        var deck_entry = global.player_deck[| i+1];
		var card_data_shapes = deck_entry[? "shapes"]
		var card_data = card_data_shapes[| 0]
		var info = get_plant_shape_data(card_id,0)
		var card_shape = 0
        
        // 计算卡片位置
        var row = card_index div info_cols;
        var col = card_index mod info_cols;
        
        if (row < info_rows) {
            var card_x = x - 1154 + col * 128*1.5;
            var card_y = y - 435 + row * 142*1.5-y_offset;
            var _ca = cell_reveal_alpha(row, col);
            
            // 绘制卡片
				draw_sprite_ext(card_slot_sprite(card_id), 0, card_x, card_y-3, 0.30, 0.30, 0, c_white, _ca);
                draw_sprite_ext(card_data[? "sprite"], 0, card_x, card_y+15, 0.8, 0.8, 0, c_white, _ca);
				draw_set_color(c_white);
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				draw_set_font(font_yuan)
				draw_set_alpha(_ca)
				draw_text(card_x,card_y+87,info[? "name"])
				draw_set_alpha(1)
				draw_set_font(font_yuan)
                // 检查鼠标是否悬停在卡片上
                var spr_width = 128*1.5;
                var spr_height = 142*1.5;
                if (point_in_rectangle(mouse_x, mouse_y, 
                                      card_x - spr_width/2, card_y + 45,
                                      card_x + spr_width/2, card_y + 45+spr_height)) 
				&& mouse_y >= y - 375 && mouse_y <= y - 375 + surface_height {
                    hover_card_index = card_index;
                }
				if card_index == hover_card_index{
					draw_set_alpha(1)
					draw_sprite_ext(spr_info_island_select_box, 0, card_x, card_y, 1, 1, 0, c_white, 0.5 * _ca)
				}
                        
            card_index++;
        }
    }
	
	surface_reset_target()
	}
	draw_surface_ext(info_surface, x - 1380, y - 368, 1, 1, 0, c_white, tab_fade)
    // 绘制悬停提示
    if (hover_card_index != -1) {
        // 获取鼠标位置
        tooltip_set(mouse_x + 15, mouse_y - 15, "点击查看情报", 1);
    }
	if select_card_index != -1{
		//绘制右侧信息栏
		var card_id = global.player_deck[| select_card_index*2];
	    var deck_entry = global.player_deck[| select_card_index*2+1];
		var card_data_shapes = deck_entry[? "shapes"]
		
		
		var card_shape = view_card_shape
	
		var max_shape = ds_list_size(card_data_shapes)-1
		var current_view_shape = 0
		
		if view_card_shape >= max_shape{
			current_view_shape = max_shape
		}
		else{
			current_view_shape = view_card_shape
		}
		var card_data = card_data_shapes[| current_view_shape]
		var info = get_plant_data_with_skill(card_id, current_view_shape,view_card_level,view_card_skill);
		var name = get_plant_shape_data(card_id,current_view_shape)[? "name"]
		var info_text = global.info_island[? card_id]
		
		//绘制文本
		draw_set_font(font_hei)
		draw_sprite_ext(card_data[? "sprite"], 0, x-320, y-210, 1.5, 1.5, 0, c_white, 1);
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		draw_text(x-360,y-350,"当前查看数值：星级："+string(view_card_level)+"，转职："+string(current_view_shape)+"，技能："+string(view_card_skill))
		draw_set_color(c_white);
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		draw_text(x-320,y-190,name)
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		var sun = string(info[? "flame_produce"])
		if sun == "undefined"{
			sun = "无"
		}
		draw_text_ext_transformed(x-200,y-290,"攻击力："+string(info[? "atk"])+"\n"+"生命值："+string(info[? "hp"])+"\n"+"能量消耗："+string(info[? "cost"]),40,1920,1,1,0)
		draw_text_ext_transformed(x,y-290,"攻击间隔："+string(info[? "cycle"]/60)+"\n"+"冷却时间："+string(info[? "cooldown"]/60)+"\n"+"火苗产量："+sun,40,1920,1,1,0)
		info_text_draw(info_text, x-390, y-100)
		draw_set_font(font_yuan)
	}
}
else if info_button_select == 2 {
	if surface_exists(info_surface){
		surface_set_target(info_surface)
		draw_clear_alpha(c_black,0)
    for(var i = 0 ; i < info_rows ; i++){
        for(var j = 0 ; j < info_cols ; j++){
			var _cag = cell_reveal_alpha(i, j);
			if j + i * info_cols == select_card_index{
				draw_sprite_ext(spr_info_island_info_bg, 1, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
			else{
				draw_sprite_ext(spr_info_island_info_bg, 0, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
        }
    }
    
    // 绘制所有已注册的敌人
    var enemy_index = 0;
    hover_card_index = -1; // 重置悬停卡片索引
    
	var enemy_id_array = global.enemy_id_list
    for(var i = 0; i < array_length(enemy_id_array); i += 1) {
        var enemy_id = enemy_id_array[i]
		var enemy_data = global.enemy_map[? enemy_id];
		var info = global.enemy_info_island[? enemy_id]
        
        // 计算敌人位置
        var row = enemy_index div info_cols;
        var col = enemy_index mod info_cols;
        
        if (row < info_rows) {
            var card_x = x - 1154 + col * 128*1.5;
            var card_y = y - 435 + row * 142*1.5-y_offset;
            var _ca = cell_reveal_alpha(row, col);
            
            // 绘制敌人：先画进裁剪面再贴出，BOSS 大贴图不会盖住相邻格子。
            // 缩放按「普通 / BOSS」两档固定值，不随画布大小变化（否则留白多的贴图会显得过小）
				var _esc = enemy_is_boss(enemy_id) ? enemy_scale_boss : enemy_scale_normal
				sprite_clip_draw("info_enemy", enemy_data.spr, 0, card_x, card_y+65, enemy_clip_w, enemy_clip_h, _esc, _ca)
				draw_set_color(c_white);
				draw_set_halign(fa_center);
				draw_set_valign(fa_middle);
				draw_set_font(font_yuan)
				draw_set_alpha(_ca)
				draw_text(card_x,card_y+87,enemy_data.name)
				draw_set_alpha(1)
				draw_set_font(font_yuan)
                // 检查鼠标是否悬停在敌人上
                var spr_width = 128*1.5;
                var spr_height = 142*1.5;
                if (point_in_rectangle(mouse_x, mouse_y, 
                                      card_x - spr_width/2, card_y + 45,
                                      card_x + spr_width/2, card_y + 45+spr_height)) 
				&& mouse_y >= y - 375 && mouse_y <= y - 375 + surface_height {
                    hover_card_index = enemy_index;
                }
				if enemy_index == hover_card_index{
					draw_set_alpha(1)
					draw_sprite_ext(spr_info_island_select_box, 0, card_x, card_y, 1, 1, 0, c_white, 0.5 * _ca)
				}
                        
            enemy_index++;
        }
    }
	
	surface_reset_target()
	}
	draw_surface_ext(info_surface, x - 1380, y - 368, 1, 1, 0, c_white, tab_fade)
    // 绘制悬停提示
    if (hover_card_index != -1) {
        // 获取鼠标位置
        tooltip_set(mouse_x + 15, mouse_y - 15, "点击查看情报", 1);
    }
	if select_card_index != -1{
		//绘制右侧信息栏
		var enemy_id_array = global.enemy_id_list
        var enemy_id = enemy_id_array[select_card_index]
		var enemy_data = global.enemy_map[? enemy_id];
		var info = global.enemy_info_island[? enemy_id]
		var name = enemy_data.name
		
		
		//绘制文本
		draw_set_font(font_hei)
		draw_sprite_ext(enemy_data.spr, 0, x-320, y-180, 1.5, 1.5, 0, c_white, 1);
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		//draw_text(x-360,y-350,"当前查看数值：星级："+string(view_card_level)+"，转职："+string(current_view_shape)+"，技能："+string(view_card_skill))
		draw_set_color(c_white);
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		draw_text(x-320,y-160,name)
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		var ash = "否"
		if enemy_data.ash_proof{
			ash = "是"
		}
		draw_text_ext_transformed(x-200,y-310,"攻击力："+string(enemy_data.atk)+"\n"+"生命值："+string(enemy_data.hp)+"\n"+"移动速度："+string(enemy_data.speed),40,1920,1,1,0)
		draw_text_ext_transformed(x,y-310,"攻击间隔："+string(enemy_data.cycle/60)+"\n"+"盾牌血量："+string(enemy_data.shield)+"\n"+"防爆："+ash,40,1920,1,1,0)
		info_text_draw(info, x-390, y-100)
		draw_set_font(font_yuan)
	}
}
else if info_button_select == 3 {
	if surface_exists(info_surface){
		surface_set_target(info_surface)
		draw_clear_alpha(c_black,0)
    for(var i = 0 ; i < info_rows ; i++){
        for(var j = 0 ; j < info_cols ; j++){
			var _cag = cell_reveal_alpha(i, j);
			if j + i * info_cols == select_card_index{
				draw_sprite_ext(spr_info_island_info_bg, 1, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
			else{
				draw_sprite_ext(spr_info_island_info_bg, 0, x-1154+j*128*1.5, y - 435 + 142*1.5 * i-y_offset, 0.75, 0.75, 0, c_white, _cag)
			}
        }
    }
    
    // 绘制所有已注册的关卡
    var enemy_index = 0;
    hover_card_index = -1; // 重置悬停卡片索引
    
	var enemy_id_array = global.level_id_list
    for(var i = 0; i < array_length(enemy_id_array); i += 1) {
        var enemy_id = enemy_id_array[i]
		var enemy_data = global.level_info_island_map[? enemy_id];
		var info = enemy_data.description
        
        // 计算敌人位置
        var row = enemy_index div info_cols;
        var col = enemy_index mod info_cols;
        
        if (row < info_rows) {
            var card_x = x - 1154 + col * 128*1.5;
            var card_y = y - 435 + row * 142*1.5-y_offset;
            var _ca = cell_reveal_alpha(row, col);
            
            // 绘制敌人
			if struct_exists(enemy_data,"spr_index"){
				draw_sprite_ext(enemy_data.icon, enemy_data.spr_index, card_x, card_y, 0.2, 0.2, 0, c_white, _ca);
			}
			else{
				draw_sprite_ext(enemy_data.icon, enemy_index, card_x, card_y, 0.2, 0.2, 0, c_white, _ca);
			}
			draw_set_color(c_white);
			draw_set_halign(fa_center);
			draw_set_valign(fa_middle);
			draw_set_font(font_yuan)
			draw_set_alpha(_ca)
				draw_text(card_x,card_y+87,enemy_data.name)
				draw_set_alpha(1)
			draw_set_font(font_yuan)
            // 检查鼠标是否悬停在敌人上
            var spr_width = 128*1.5;
            var spr_height = 142*1.5;
            if (point_in_rectangle(mouse_x, mouse_y, 
                                    card_x - spr_width/2, card_y + 45,
                                    card_x + spr_width/2, card_y + 45+spr_height)) 
			&& mouse_y >= y - 375 && mouse_y <= y - 375 + surface_height {
                hover_card_index = enemy_index;
            }
			if enemy_index == hover_card_index{
				draw_set_alpha(1)
				draw_sprite_ext(spr_info_island_select_box, 0, card_x, card_y, 1, 1, 0, c_white, 0.5 * _ca)
			}
                        
            enemy_index++;
        }
    }
	
	surface_reset_target()
	}
	draw_surface_ext(info_surface, x - 1380, y - 368, 1, 1, 0, c_white, tab_fade)
    // 绘制悬停提示
    if (hover_card_index != -1) {
        // 获取鼠标位置
        tooltip_set(mouse_x + 15, mouse_y - 15, "点击查看情报", 1);
    }
	if select_card_index != -1{
		//绘制右侧信息栏
		var enemy_id_array = global.level_id_list
        var enemy_id = enemy_id_array[select_card_index]
		var enemy_data = global.level_info_island_map[? enemy_id];
		var info = enemy_data.description
		var name = enemy_data.name
		
		
		//绘制文本
		draw_set_font(font_hei)
		draw_sprite_ext(enemy_data.spr, 0, x-390, y-355, 0.2, 0.2, 0, c_white, 1);
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		//draw_text(x-360,y-350,"当前查看数值：星级："+string(view_card_level)+"，转职："+string(current_view_shape)+"，技能："+string(view_card_skill))
		draw_set_color(c_white);
		draw_set_halign(fa_center);
		draw_set_valign(fa_middle);
		//draw_text(x-320,y-160,name)
		draw_set_halign(fa_left);
		draw_set_valign(fa_top);
		info_text_draw(info, x-390, y-100)

		// 首通奖励（排版与准备房间一致）：点选关卡时读一次关卡文件得到的缓存，
		// 读取失败时 level_reward_rows 是空数组 → 整块不画
		if (array_length(level_reward_rows) > 0) {
			draw_set_font(font_hei)
			draw_set_halign(fa_left)
			draw_set_valign(fa_top)
			draw_set_color(#B08A58)
			draw_text(x - 390, y + 100, "首通奖励")
			draw_set_color(c_white)
			for (var _ri = 0; _ri < array_length(level_reward_rows); _ri++) {
				draw_text(x - 390, y + 132 + _ri * 30, level_reward_rows[_ri])
			}
		}
		draw_set_font(font_yuan)
	}
}


// ===== 滚动条参数 =====
    // 滚动平滑趋近：滚轮与点轨道只改目标值，这里每帧非线性逼近（等级 1；等级 0 直接到位）
    if (ui_anim_on(1)) {
        y_offset += (y_offset_target - y_offset) * 0.28
        if (abs(y_offset_target - y_offset) < 0.5) y_offset = y_offset_target
    } else {
        y_offset = y_offset_target
    }

var sb_x       = x - 1388 + surface_width + 10;  // 起始位置 x（左边界）
var sb_y_start = y - 352;                          // 起始位置 y（顶部）
var sb_y_end   = y - 384 + surface_height;         // 结束位置 y（底部）
var sb_w       = 2.2;                              // 宽度缩放
var sb_h       = 2.2;                              // 长度缩放
// ====================

// 绘制滚动条
var content_height = 142 * 1.5 * info_rows;
var scroll_max = content_height - surface_height;

if (scroll_max > 0) {
    var track_h = sb_y_end - sb_y_start;
    var spr_w = sprite_get_width(spr_info_island_scroll_bar);
    var spr_h = sprite_get_height(spr_info_island_scroll_bar);

    var bar_height = spr_h * sb_h;
    var bar_y = sb_y_start + (y_offset / scroll_max) * (track_h - bar_height);

    draw_sprite_ext(spr_info_island_scroll_bar, 0, sb_x, bar_y, sb_w, sb_h, 0, c_white, 1);

    // 记录滑块区域
    scrollbar_x = sb_x;
    scrollbar_y = bar_y;
    scrollbar_w = spr_w * sb_w;
    scrollbar_h = bar_height;

    // 拖拽逻辑 + 点轨道空白处跳到该处（与备战房 / 合成屋同一套交互）
    if (mouse_check_button_pressed(mb_left)) {
        if (point_in_rectangle(mouse_x, mouse_y, scrollbar_x, scrollbar_y,
                               scrollbar_x + scrollbar_w, scrollbar_y + scrollbar_h)) {
            scrollbar_dragging = true;
            scrollbar_drag_start_y = mouse_y;
            scrollbar_drag_start_offset = y_offset;
        } else if (point_in_rectangle(mouse_x, mouse_y, scrollbar_x, sb_y_start,
                                      scrollbar_x + scrollbar_w, sb_y_start + track_h)) {
            y_offset_target = clamp((mouse_y - sb_y_start - bar_height * 0.5) / (track_h - bar_height) * scroll_max, 0, scroll_max);
        }
    }

    if (scrollbar_dragging && mouse_check_button(mb_left)) {
        var dy = mouse_y - scrollbar_drag_start_y;
        y_offset = scrollbar_drag_start_offset + dy * (scroll_max / (track_h - bar_height));
        y_offset = clamp(y_offset, 0, scroll_max);
				y_offset_target = y_offset
    }

    if (mouse_check_button_released(mb_left)) {
        scrollbar_dragging = false;
    }
}

// 重置绘制设置
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);

// 提示框：推进尺寸/消失动画并绘制（每帧一次）
tooltip_draw();
// ---- 过渡：把刚画好的整屏内容分左右两半错开贴上 ----
surface_reset_target()
// 接缝 951 = 左边列表面板的右缘（素材几何硬算 955~956，实机取 951）；写死会切坏左边的面板。
// 注意：spr_info_island_bg_2 的 .yy 里 width/height 是过期的（写 473x487，PNG 实际 1892x1948），
//       别用 sprite_get_width() 反推尺寸。
var _split = 951
var _shift = (1 - pnl_o) * anim_slide

info_button_select = _real_tab        // 还原，别把「显示用页签」漏给 Step 逻辑

// （页签计时见 Draw_0 顶部）

// 菜单整体贴回：左半从左侧滑入、右半从右侧滑入，一起淡入（只有入场/退场动它，页签不参与）
draw_surface_part_ext(anim_surf, 0, 0, _split, room_height, -_shift, 0, 1, 1, c_white, pnl_o)
draw_surface_part_ext(anim_surf, _split, 0, room_width - _split, room_height, _split + _shift, 0, 1, 1, c_white, pnl_o)
