draw_self()
draw_set_font(font_yuan)
draw_set_colour(c_white)
draw_set_halign(fa_left)
draw_set_valign(fa_middle)
ui_anim_text_alpha(id)	// 文字不吃 image_alpha，跟着面板一起淡
draw_text(x-250,y,btn_text)

// 右上角红点：分类里有「新解锁 / 已完成待领取」的任务时才点。
// 状态是 obj_task_bg 在固定时机算好的（scripts/task_cat_notice），这里只读、不检查。
if (instance_exists(obj_task_bg)
&& is_array(obj_task_bg.task_cat_notice)
&& btn_index >= 0 && btn_index < array_length(obj_task_bg.task_cat_notice)
&& obj_task_bg.task_cat_notice[btn_index]){
	// 按钮贴图 304x31、原点居中、image_scale 1.8 → 右边缘 x+273.6、上边缘 y-27.9
	var _dot_x = x + 260
	var _dot_y = y - 14
	draw_set_circle_precision(24)
	draw_set_colour(make_color_rgb(104, 10, 10))    // 深红外圈：矢量圆没抗锯齿，加一圈压一下毛边
	draw_circle(_dot_x, _dot_y, 10, false)
	draw_set_colour(make_color_rgb(232, 42, 34))
	draw_circle(_dot_x, _dot_y, 7.5, false)
	draw_set_colour(c_white)
}

draw_set_alpha(1)
if obj_task_bg.button_select == btn_index{
	image_index = 2
}
else{
	if on_click{
		image_index = 1
	}
	else{
		image_index = 0
	}
}