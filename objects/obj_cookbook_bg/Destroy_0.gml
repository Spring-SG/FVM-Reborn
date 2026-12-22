instance_destroy(obj_closecookbook_btn)
instance_destroy(obj_cookbook_list_btn)
instance_destroy(obj_cookbook_select_btn)
// 关闭食谱页面时统一保存一次（装配/卸下只改内存）
save_file(global.save_slot)
// 菜单状态统一走 scripts/menu_ui：备战房间没有 obj_player_info_ui / obj_world_map_button
menu_ui_reset()

panel_anim_free(id)