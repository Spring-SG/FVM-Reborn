if layer_role == 1{
	// 警示框：呼吸式明暗，即使被卡片压住也能从边缘看出危险区域
	var _alpha = 1//0.45 + 0.3 * sin(warn_pulse * 0.12)
	draw_sprite_ext(spr_snowstorm_warn, 0, x+2, y-33, 1.8, 1.8, 0, c_white, _alpha)
}
else{
	draw_sprite_ext(sprite_index, image_index, x-120, y-120, 1.8, 1.8, 0, c_white, image_alpha)
}