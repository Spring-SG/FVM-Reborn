// 菜单页面（背包 / 商店 / 合成屋 / 任务 / 食神谱 / 情报）或关卡预览开着时，
// 滚轮归它们自己用：选卡区不再跟着滚 —— 否则一次滚轮会同时滚页面和它背后这片卡池。
// 这里直接查实例存在，不用 is_submenu_open（它在 Step 里算，鼠标事件早于 Step，会晚一帧）。
if (menu_ui_page_exists() || instance_exists(obj_level_preview)) exit;

if y_offset_target > 40{
	y_offset_target -= 40
}
else{
	y_offset_target = 0
}
