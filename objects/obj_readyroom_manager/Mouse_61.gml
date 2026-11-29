// 同 Mouse_60：菜单页面 / 关卡预览开着时，滚轮不再滚选卡区（避免和页面自己的滚动叠加）
if (menu_ui_page_exists() || instance_exists(obj_level_preview)) exit;

if y_offset_target <= 96*slot_rows - 40 - 485{
	y_offset_target += 40
}
else{
	y_offset_target = 96*slot_rows - 485
}
