/// 营地商店悬浮提示框：商品说明 / 商品价格区的货币 / 右上角货币展示区，
/// 由商店背景统一判定并集中绘制一次（同商城：分散到各按钮里会多框同屏）。
if (is_submenu_opened) { tooltip_draw(); exit; }

// 命中区 = 商品图标那半边，不含右侧名称/价格与购买按钮：
//   卡片贴图 spr_camp_shop_goods_bg 208×98、原点 (104,49)、按 1.8 倍画在 (x-590+380*i, y-130+190*j)
//   图标画在卡片中心 + (-105, +25)，与商城图标框同比例 → 取图标中心离卡片中心 (-105, 0)、半边 (66, 79)
//   购买按钮建在同一格中心的 (+45, +40) 处 → 反推卡片中心 = (x-45, y-40)
var _tt_text = "";
with (obj_camp_shop_buy_btn) {
var _cx = x - 150;
var _cy = y - 40;
if (!is_disabled && tooltip_text != ""
 && point_in_rectangle(mouse_x, mouse_y, _cx - 66, _cy - 79, _cx + 66, _cy + 79)) {
_tt_text = tooltip_text;
}
}

// ── 商品价格区（币种图标 + 数量）→ 该商品所用货币的提示 ──────────────────────────
// 价格的画法见 obj_camp_shop_buy_btn/Draw_0：图标 spr_craft_material（88×88）0.5 倍画在
// 按钮中心 + (-50, -54)，数量用 font_number 画在 + (-20, -54)。命中区取这一条；
// 卖完（is_disabled）时价格本来就不画，也就不给提示。
if (_tt_text == "") {
with (obj_camp_shop_buy_btn) {
if (!is_disabled && coin_type != ""
 && point_in_rectangle(mouse_x, mouse_y, x - 76, y - 78, x + 22, y - 30)) {
var _coin_info = get_material_info(coin_type);
if (is_struct(_coin_info)) _tt_text = _coin_info.description;
}
}
}

// ── 右上角货币展示区 → 该种货币的提示 ────────────────────────────────────────────
// 底板 spr_camp_shop_coin_display（161×35、原点居中、1.8 倍）分别画在 (x+240, y-290) 与
// (x+570, y-290) → 半边 ≈ (145, 32)。左边那块是补给币、右边是营地金币（同 Draw_0 的绘制顺序）。
if (_tt_text == "") {
var _cur_ids = ["less_camp_coin", "camp_coin"];
var _cur_cx  = [240, 570];
for (var _ci = 0; _ci < array_length(_cur_ids); _ci++) {
if (point_in_rectangle(mouse_x, mouse_y,
                       x + _cur_cx[_ci] - 145, y - 290 - 32,
                       x + _cur_cx[_ci] + 145, y - 290 + 32)) {
var _cur_info = get_material_info(_cur_ids[_ci]);
if (is_struct(_cur_info)) _tt_text = _cur_info.description;
break;
}
}
}

if (_tt_text != "") {
// 锚点用 GUI 坐标：Draw GUI 画在 GUI 空间，mouse_x/mouse_y 是房间坐标
var _gx = device_mouse_x_to_gui(0);
var _gy = device_mouse_y_to_gui(0);
var _tt_left = (_gx >= display_get_gui_width() * 0.5);
draw_set_font(font_yuan);
tooltip_set(_tt_left ? _gx - 15 : _gx + 15, _gy - 25, _tt_text, _tt_left ? -1 : 1);
}
tooltip_draw();
