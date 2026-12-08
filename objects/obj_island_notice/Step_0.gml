// obj_island_notice - Step Event
selected_button = -1;

if (click_locked) {
    pop_anim_step(id)
    exit
}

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
            click_locked = true;
            global.audio.play(snd_button, 0, 0);

            switch (btn[4]) {
                case "goto": // 立即前往：关掉本窗并打开世界地图（与点右上角世界地图按钮同一条路）
                    keep_menu_state = true;   // 菜单状态交给世界地图，销毁时不要复位成 0
                    menu_ui_set_world_map(1);
                    menu_ui_set_type(3);
                    instance_create_depth(room_width / 2, room_height / 2, -5, obj_world_map_menu);
                    panel_anim_close(id);
                    break;

                case "close": // 知道了 / 我知道了：只关窗（销毁时统一复位菜单状态）
                    panel_anim_close(id);
                    break;
            }
            break;
        }
        break;
    }
}

// ESC = 知道了
if (keyboard_check_pressed(vk_escape)) {
    click_locked = true;
    panel_anim_close(id);
}

// 推进弹出/回缩（GuiStack pop_anim_step）
pop_anim_step(id)