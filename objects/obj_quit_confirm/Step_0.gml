// obj_quit_confirm - Step Event
selected_button = -1;

// 点过一次就锁住，之后只推进动画。
// 起因：点「确定」后窗口不会立刻销毁（要淡出 / 等房间转场），而确定流程已经把
// global.menu_screen 置成 true；这期间再点一下会再进一次「确定」分支，
// 于是直接 game_end() —— 表现就是连点两次退出游戏。
if (click_locked) {
    pop_anim_step(id)
    exit
}

// 检测鼠标交互
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

for (var i = 0; i < array_length(buttons); i++) {
    var btn = buttons[i];
    var btn_x = x + btn[0] * pop_s;
    var btn_y = y + 70 * pop_s;
    var btn_width = btn[2];
    var btn_height = btn[3];
    
    if (point_in_rectangle(mx, my, 
        btn_x - btn_width/2, btn_y - btn_height/2,
        btn_x + btn_width/2, btn_y + btn_height/2)) 
    {
        selected_button = i;
        
        if (mouse_check_button_released(mb_left)) {
            click_locked = true;   // 先锁住，再执行动作
            switch (i) {
                case 1: // 取消
					if instance_exists(obj_player_info_ui){
						obj_player_info_ui.menu_type = 0
					}
					if instance_exists(obj_world_map_button){
						obj_world_map_button.world_map = 0
					}
                    panel_anim_close(id);   // 淡出后再销毁
                    break;
                    
                case 0: // 确定
                    // 退出游戏逻辑
					if instance_exists(obj_player_info_ui){
						obj_player_info_ui.menu_type = 0
					}
					if instance_exists(obj_world_map_button){
						obj_world_map_button.world_map = 0
					}
					if global.menu_screen{
						game_end()
					}
					else{
						if global.map_id == "tower_cake" || global.map_id == "delicious_town"{
							global.map_id = "delicious_island"
							global.map_name = "美味岛"
						}
						global.menu_screen = true
						global.gui_stack.pop()
					}
                    break;
            }
			global.audio.play(snd_button,0,0)
        }
        break;
    }
}

// ESC键关闭确认窗口
if (keyboard_check_pressed(vk_escape)) {
    click_locked = true;
    panel_anim_close(id);   // 淡出后再销毁
}

// 推进弹出/回缩（GuiStack pop_anim_step）
pop_anim_step(id)
