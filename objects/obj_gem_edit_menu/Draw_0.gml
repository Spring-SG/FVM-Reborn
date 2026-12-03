// 绘制半透明遮罩
panel_anim_step(id)                 // 自己的淡入淡出（关闭播完自己销毁）
if (!instance_exists(id)) { exit }
var _a = ui_anim_alpha(id)   // 跟着背包面板一起淡（文字不吃 image_alpha）
draw_set_alpha(0.5 * _a)
draw_rectangle_color(0, 0, room_width, room_height, c_black, c_black, c_black, c_black, false);
draw_set_alpha(_a);
draw_self()

draw_self()
// 绘制标题
draw_set_color(c_white)
draw_set_font(font_yuan); // 使用菜单字体
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text(x, y - 165 * pop_s, "宝石信息编辑");
// 绘制文字
draw_text(x, y - 105 * pop_s, "星级");
for(var i = 0 ; i< 1 ; i++){
	draw_sprite_ext(spr_package_number_bg, 0, x, y+(-70+80*i)*pop_s, 0.75*pop_s, 0.75*pop_s, 0, c_white, _a)
}
if not info_got{
	var card_id = global.save_data.unlocked_gems[target_card_index].id
	target_current_info = get_gem_level(card_id)
	target_max_info = get_gem_max_level(card_id)
	view_max_shape = global.save_data.unlocked_items.max_gem_level
	info_got = 1
}
draw_set_font(font_number);
draw_text(x,y+(-70)*pop_s,$"{target_current_info}/{target_max_info}")

// 当前星级的数值：只画这一档，不铺开全部星级。
// 背包里的当前星级是 level，target_current_info 的初值就是 level；
// 上下调星级时按调到的档预览（确认后才写回存档）。
var _gem_id = global.save_data.unlocked_gems[target_card_index].id
var _stat_rows = gem_stat_lines(_gem_id, target_current_info)
if (array_length(_stat_rows) > 0) {
	draw_set_font(font_yuan)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	draw_set_color(c_white)
	// 整块按最宽一行居中（行内仍左对齐，逐行居中会显得参差）
	var _stat_w = 0
	for (var _wi = 0; _wi < array_length(_stat_rows); _wi++) {
		_stat_w = max(_stat_w, string_width(_stat_rows[_wi]))
	}
	var _stat_x = x - _stat_w / 2
	var _stat_y = y - 40
	for (var _si = 0; _si < array_length(_stat_rows); _si++) {
		draw_text(_stat_x, _stat_y + _si * 32, _stat_rows[_si])
	}
}
draw_set_font(font_yuan);
draw_set_alpha(1)