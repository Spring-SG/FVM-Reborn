// obj_island_notice - Create Event
// 「岛屿解锁」提示窗：room_map 里由 island_notice_try_show() 创建，创建后覆盖 title / message
// 外观与交互沿用 obj_quit_confirm：spr_battle_escape_menu + spr_common_button
bg = spr_battle_escape_menu;
width = sprite_get_width(bg);
height = sprite_get_height(bg);

// 按钮定义（x 偏移, 文字, 点击框宽, 点击框高, 动作）
// 动作 "goto" = 关窗并打开世界地图，"close" = 只关窗；
// 具体布局由 island_notice_buttons(key) 在创建后覆盖（如「探险营地」只有「我知道了」一个按钮）
buttons = [
    [-95, "立即前往", 128, 40, "goto"],
    [ 95, "知道了",   128, 40, "close"]
];

selected_button = -1;
click_locked = false;      // 点过一次就锁住，避免淡出期间重复触发
keep_menu_state = false;   // 「立即前往」把菜单状态交给世界地图，销毁时不要复位

title = "解锁提示";
message = "";
notice_key = "";

// 定位到屏幕中心
x = room_width / 2;
y = room_height / 2;

// 三级菜单淡入淡出（等级 1 起）
panel_anim_init(id, 0.18, 0.22, 0, 3)
panel_anim_kids(id, [])

// 弹窗弹出/回缩：GuiStack pop_anim_*（0.20s，ease-out back），关闭时反向缩回
pop_anim_init(id, [])