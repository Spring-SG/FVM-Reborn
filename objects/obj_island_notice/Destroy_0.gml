// obj_island_notice - Destroy Event
// 关窗后统一复位菜单状态（「立即前往」把状态交给世界地图了，那里自己会管）
if (!keep_menu_state) {
    menu_ui_reset()
}
task_tip_check()