global.menu_screen = true

depth = -1200

// 强制清除application_surface，避免上一房间图像残留
if surface_exists(application_surface){
	surface_set_target(application_surface);
	draw_clear_alpha(c_black, 0); // 用透明黑色清除surface，alpha值0表示完全透明
	surface_reset_target();
}

instance_create_depth(1355,820,-2,obj_startgame_button)
instance_create_depth(100,0,-2,obj_player_info_ui)

/// @type {Asset.GMObject.EventEntranceList} 
var _entrance_list = instance_create_depth(0, 0, -2, EventEntranceList)
_entrance_list.set_position(600,20)
              .set_size(900, 300)


if not instance_exists(obj_menu_music_controller){
	var mus_inst = instance_create_depth(0,0,0,obj_menu_music_controller)
	mus_inst.menu_music = mus_town
}
if not instance_exists(obj_world_map_button){
	instance_create_depth(1670,80,0,obj_world_map_button)
}
instance_create_depth(room_width-210,room_height,-1,obj_player_menu_bg)
timer = 0

/// @description preload textures

global.laboretory_room = false




self.texture_to_load = [
	"UI",
	"cards",
	"enemy_delicious",
	"enemy_volcanic",
	"bullet",
	"effects",
	"player",
	"maps",
	"enemy_tower",
	"enemy_floating",
	"pack_undersea_vortex",
	"pack_explore_camp",
	"pack_desert_trip",
	"pack_snow_mountain"
]

self.texture_count = array_length(self.texture_to_load)
self.texture_loaded = 0
// 加载界面小贴士：随机抽一条，每加载 4 个纹理组随机切换一条
self.tip_index = loading_tip_pick(-1)
self.tip_last_loaded = 0
global.preloaded = variable_global_exists("preloaded") ? global.preloaded : false
self.display_progress = 0

if !global.preloaded{
	instance_create_depth(-800,-800,0,obj_update_checker_btn)
}

function after_texture_load() {
	if (ui_anim_on(1)) self.outro_t = 0   // 等级 1/2 才开始收尾（黑滤镜淡出 + LOGO 下移 50px 淡出）；等级 0 加载界面直接消失
    scribble_font_set_default("font_hei")
    scribble_font_bake_outline_4dir("font_hei", "font_hei_outline_4dir_black", c_dkgray, false)
	if !global.preloaded{
		with obj_update_checker_btn{
			event_user(1)
		}
		global.preloaded = true;
	}
	obj_player_info_ui.menu_type = 0
	obj_world_map_button.world_map = 0
}

function pre_load_texture() {
    if (global.preloaded) return;
	
	obj_player_info_ui.menu_type = 4
	obj_world_map_button.world_map = 2
	
    if (self.animating) {
        var _target = self.texture_loaded;
        self.display_progress = lerp(self.display_progress, _target, 0.1);

        if (abs(self.display_progress - _target) < 0.01) {
            self.display_progress = _target;
            self.animating = false;
            
            if (self.texture_loaded >= self.texture_count) {
                after_texture_load();
            }
        }
        return;
    }

    if (self.texture_loaded < self.texture_count) {
        texture_prefetch(self.texture_to_load[self.texture_loaded]);
        self.texture_loaded += 1;
        self.animating = true;
        // 每加载 4 个纹理组，随机切换一条小贴士
        if (self.texture_loaded - self.tip_last_loaded >= 4) {
            self.tip_last_loaded = self.texture_loaded;
            self.tip_index = loading_tip_pick(self.tip_index);
        }
    }
}


self.total_progress_bar_width = 700
self.active_bg = $fde98b
self.inactive_bg = c_white
self.active_width = 0
self.offset_x = (room_width - self.total_progress_bar_width) / 2
self.offset_y = (room_height/2 + 250)
self.animating = false
self.outro_t = -1            // 收尾动画：-1 = 无；>=0 = 播放中（加载完成后触发）
self.outro_frames = 48       // 时长（帧），60fps ≈ 0.8s
function on_draw() {
    if (self.outro_t < 0) {
        if (global.preloaded) return;
        if (!self.animating && self.texture_loaded == 0) return;
    }

    // 收尾进度 0 → 1（非线性 ease-out：起步快、收尾慢）
    var _out = 0;
    if (self.outro_t >= 0) {
        _out = clamp(self.outro_t / self.outro_frames, 0, 1);
        _out = 1 - (1 - _out) * (1 - _out) * (1 - _out);
    }
    var _fade = 1 - _out;   // 加载界面留存度（黑滤镜 / 进度条 / 文字一起淡出）

    draw_set_colour(c_black);
    draw_set_alpha(0.8 * _fade);
    draw_rectangle(0, 0, room_width, room_height, false);

    var _ratio = (self.texture_count > 0) ? (self.display_progress / self.texture_count) : 0;
    var _current_width = self.total_progress_bar_width * _ratio;

    var _x1 = self.offset_x;
    var _y1 = self.offset_y;
    var _bar_h = 20;

    draw_set_alpha(_fade);
    draw_set_color(self.inactive_bg);
    draw_rectangle(_x1 - 2, _y1 - 2, _x1 + self.total_progress_bar_width + 2, _y1 + _bar_h + 2, false);

    draw_set_color(self.active_bg);
    draw_rectangle(_x1, _y1, _x1 + _current_width, _y1 + _bar_h, false);
	// LOGO：加载完成后下移 50px 并淡出
	draw_sprite_ext(spr_game_logo,0,room_width/2,room_height/3 + 50 * _out,1,1,0,c_white,_fade)
    
	draw_set_valign(fa_left)
	draw_set_halign(fa_top)
    draw_set_color(c_white);
    draw_set_font(font_yuan);
	var _text = "加载完成！"
	if self.texture_loaded <= array_length(self.texture_to_load)-1{
		_text = "加载中 " + string(self.texture_loaded) + "/" + string(self.texture_count) + " " + self.texture_to_load[clamp(self.texture_loaded,0,array_length(self.texture_to_load)-1)];
	}
    draw_text(_x1, _y1 - 35, _text);

    // 进度条下方的小贴士（随机抽取，每加载 4 个纹理组切换一条）
    var _tip = loading_tip_text(self.tip_index);
    if (_tip != ""){
        draw_set_halign(fa_center)
        draw_set_valign(fa_top)
        draw_set_font(font_yuan)
        draw_set_color(c_white)
        draw_set_alpha(_fade)
        draw_text(_x1 + self.total_progress_bar_width / 2, _y1 + _bar_h + 24, "Tips：" + _tip)
    }
	draw_set_valign(fa_middle)
	draw_set_halign(fa_center)
	draw_set_colour(c_yellow)
	draw_text(_x1+self.total_progress_bar_width/2, _y1 - 80, "本游戏为免费开源游戏，任何付费获取方式均为诈骗\n游戏作者B站名称：Spring曙光");
	draw_set_alpha(1)
}

// 进入菜单房检查一次任务状态，菜单栏「任务」按钮上方的气泡靠它更新
task_tip_check()