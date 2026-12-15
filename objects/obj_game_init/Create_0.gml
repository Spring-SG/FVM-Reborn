function init_native_log() {
    var _local_log_file = global.native_util.get_path_in_local_appdata("\\FVM_Reborn\\native\\latest.log")
	var _error_code = native_set_native_log_file_path(_local_log_file)
	if (_error_code != 0) {
        global.native_util.show_error(_error_code, "设置日志路径失败")
	}

}

function move_files () {
    var _local_folder = global.native_util.get_path_in_local_appdata("\\FVM_Reborn")
    var _saves_old = global.native_util.get_path_in_local_appdata("\\FVM_Reborn\\美食大战老鼠_重生\\saves")
    var _saves_new = global.native_util.get_path_in_local_appdata("\\FVM_Reborn\\saves")
    var _save_folder_new_exists = native_folder_exists(_saves_new)
    var _save_folder_old_exists = native_folder_exists(_saves_old)
    if ((_save_folder_new_exists == 0) && (_save_folder_old_exists == 1)) {
        var _copy_result = native_copy_folder(_saves_old, _local_folder)
        if (_copy_result == 0) {
            show_message_async("存档已自动迁移到[" + _saves_new + "]")
        } else {
            global.native_util.show_error(_copy_result, "存档迁移失败")
        }
    }

    var _local_laboratory = global.native_util.transfer_path_to_windows(working_directory + "laboratory")
    var _local_laboratory_exists = native_folder_exists(_local_laboratory)
    if (_local_laboratory_exists == 1) {
        var _lab_copy_result = native_copy_folder(_local_laboratory, _local_folder)
        if (_lab_copy_result != 0) {
            global.native_util.show_error(_lab_copy_result, "实验室目录迁移失败")
        } else {
            var _lab_delete_result = native_delete_folder(_local_laboratory)
            if (_lab_delete_result != 0) {
                global.native_util.show_error(_lab_delete_result, "旧实验室目录删除失败")
            }
        }
    }
}

global.level = 1
global.menu_screen = true
global.map_name = "美味岛"
global.map_id = "delicious_town"
global.level_id = ""
global.level_file = {}
global.level_name = "曲奇岛"
global.level_data = {}
global.debug = 0
// ── 控制台（obj_console，默认 ~ 键）──────────────────────────────────────
// console_enabled：控制台是否可用。false 时 ~ 键不响应、指令也拒绝执行；
//                  对应 config.ini → [settings] console_enabled，默认开启。
// console_open   ：控制台当前是否展开，供其它对象判断「是否该跳过按键」。
global.console_enabled = false
global.console_open = false
global.laboretory_room = false
global.game_version = "3.1.2"
global.tower_level_click = false
global.tower_cake_page = 1
// 关卡文件哈希校验开关（见 scripts/level_integrity）：
//   正式版 = true，读取关卡时会拿内存中的内容与 scripts/level_hashes 的离线哈希比对，
//            不一致就退回地图并提示「关卡文件读取失败」。
//   测试版 = false，改关卡 JSON 时不必每次重跑 tools/gen_level_hashes.py。
global.level_hash_verify = false
// 本次运行中「存档写入校验失败」的累计次数：第 3 次弹窗时无论点确定还是取消都退出游戏
global.save_fail_count = 0

Music_Init()

global.laboratory_manager = new LaboratoryManager()
global.laboratory_manager.init()
global.gui_stack = new GuiStack()
global.native_util = new NativeUtil()

init_native_log()
move_files()

// 初始化全局键位映射
global.keybind_map = ds_map_create();
// 定义所有快捷键配置
global.keybind_config = [
    {"name": "铲子", "default1": vk_tab, "tooltip": ""},
    {"name": "卡槽1", "default1": ord("1"), "tooltip": ""},
    {"name": "卡槽2", "default1": ord("2"), "tooltip": ""},
    {"name": "卡槽3", "default1": ord("3"), "tooltip": ""},
    {"name": "卡槽4", "default1": ord("4"), "tooltip": ""},
    {"name": "卡槽5", "default1": ord("5"), "tooltip": ""},
    {"name": "卡槽6", "default1": ord("6"), "tooltip": ""},
    {"name": "卡槽7", "default1": ord("7"), "tooltip": ""},
    {"name": "卡槽8", "default1": ord("8"), "tooltip": ""},
    {"name": "卡槽9", "default1": ord("9"), "tooltip": ""},
    {"name": "卡槽10", "default1": ord("0"), "tooltip": ""},
    {"name": "卡槽11", "default1": ord("Q"), "tooltip": ""},
    {"name": "卡槽12", "default1": ord("W"), "tooltip": ""},
	{"name": "卡槽13", "default1": ord("E"), "tooltip": ""},
    {"name": "卡槽14", "default1": ord("R"), "tooltip": ""},
    {"name": "卡槽15", "default1": ord("T"), "tooltip": ""},
    {"name": "卡槽16", "default1": ord("Y"), "tooltip": ""},
    {"name": "卡槽17", "default1": ord("A"), "tooltip": ""},
    {"name": "卡槽18", "default1": ord("S"), "tooltip": ""},
	{"name": "卡槽19", "default1": ord("D"), "tooltip": ""},
    {"name": "卡槽20", "default1": ord("F"), "tooltip": ""},
    {"name": "卡槽21", "default1": ord("G"), "tooltip": ""},
	// 控制台：OEM 键 ~（GMS 里对应 VK_OEM_3 = 192）
    {"name": "控制台", "default1": 192, "tooltip": ""}
];
//window_set_caption("FVM:Reborn")
// 初始化全局设置（如果不存在配置文件）
if (!file_exists("config.ini")) {
    ini_open("config.ini");
    ini_write_bool("settings", "screen_shake", true);
    ini_write_bool("settings", "screen_flash", true);
	ini_write_bool("settings", "fullscreen", false);
	ini_write_real("settings", "music_volume", 0.7);
	ini_write_real("settings", "sound_volume", 0.7);
	ini_write_bool("settings", "quick_placement", false);
	ini_write_bool("settings", "replace_placement", false);
	ini_write_bool("settings", "card_hpbar", false);
	ini_write_bool("settings", "enemy_hpbar", false);
	ini_write_bool("settings", "tex_fliter", true);
	ini_write_real("settings", "difficulty", 1)
	ini_write_bool("settings", "borderless_window", true);
	ini_write_real("settings", "save_slot", 0)
	ini_write_bool("settings", "lose_focus_pause", true)
	ini_write_real("settings", "ui_anim", 0)
	ini_write_bool("settings", "pause_filter", false)
	ini_write_bool("settings", "mouse_limit_enabled", false)
	ini_open("config.ini");
    for (var i = 0; i < array_length(global.keybind_config); i++) {
        var kb = global.keybind_config[i];
        ini_write_real("keybinds", kb.name, kb.default1);
    }
    ini_close();
}
// 初始化全局音量变量
global.music_volume_before_mute = 0.7;
global.sound_volume_before_mute = 0.7;

// 读取配置到全局变量
ini_open("config.ini");

// 音效播放管理器配置（Issue #79）：全项目音效统一走 global.audio.play，见 scripts/Music_Init
// ⚠️ 必须在 ini_open / ini_close 区间内读取，否则会报 INI 文件未定义。
// ⚠️ 优先级：config.ini 里已有的值 > 这里的默认值（默认值只在 ini 缺键时才写入）。
//    所以改 scripts/Music_Init 里的默认值对已有配置无效 —— 要么直接改 config.ini，
//    要么把 config.ini 里对应的 audio_* 行删掉，让这里重新写一遍。
global.audio.enable     = ini_read_bool("settings", "audio_opt_enable", true);
global.audio.gap_ms     = ini_read_real("settings", "audio_snd_gap_ms", 20);   // 同一音效最小间隔ms（地板）
global.audio.gap_ratio  = ini_read_real("settings", "audio_gap_ratio", 0.25);  // 间隔 = 音效时长×该比例
global.audio.gap_max    = ini_read_real("settings", "audio_gap_max", 400);     // 间隔上限ms
global.audio.same_max   = ini_read_real("settings", "audio_same_max", 8);      // 同音并发上限
global.audio.duck       = ini_read_bool("settings", "audio_duck", true);       // 同音叠加增益
global.audio.jitter     = ini_read_real("settings", "audio_jitter", 0.25);     // 间隔抖动 ±比例
global.audio.density_ms = ini_read_real("settings", "audio_density_ms", 300);  // 增益密度窗口ms
global.audio.vary_pitch = ini_read_real("settings", "audio_vary_pitch", 0.06); // 音高随机 ±比例
// 键缺失时补写默认值，玩家可直接手改 config.ini
if (ini_read_string("settings", "audio_snd_gap_ms", "") == "") {
    ini_write_bool("settings", "audio_opt_enable", true);
    ini_write_real("settings", "audio_snd_gap_ms", 20);
    ini_write_real("settings", "audio_same_max", 8);
    ini_write_bool("settings", "audio_duck", true);
}
if (ini_read_string("settings", "audio_gap_ratio", "") == "") {
    ini_write_real("settings", "audio_gap_ratio", 0.25);
}
if (ini_read_string("settings", "audio_gap_max", "") == "") {
    ini_write_real("settings", "audio_gap_max", 400);
}
if (ini_read_string("settings", "audio_jitter", "") == "") {
    ini_write_real("settings", "audio_jitter", 0.25);
    ini_write_real("settings", "audio_density_ms", 300);
    ini_write_real("settings", "audio_vary_pitch", 0.06);
}

global.screen_shake = ini_read_bool("settings", "screen_shake", true);
global.screen_flash = ini_read_bool("settings", "screen_flash", true);
global.fullscreen = ini_read_bool("settings", "fullscreen", false);
global.music_volume = ini_read_real("settings", "music_volume", 0.7);
global.sound_volume = ini_read_real("settings", "sound_volume", 0.7);
global.quick_placement = ini_read_bool("settings", "quick_placement", false);
global.replace_placement = ini_read_bool("settings", "replace_placement", false);
global.card_hpbar = ini_read_bool("settings", "card_hpbar", false);
global.enemy_hpbar = ini_read_bool("settings", "enemy_hpbar", false);
global.tex_fliter = ini_read_bool("settings", "tex_fliter", true);
global.difficulty = ini_read_real("settings", "difficulty", 1)
global.borderless_window = ini_read_bool("settings", "borderless_window", true);
global.save_slot = ini_read_real("settings", "save_slot", 0)
global.lose_focus_pause = ini_read_bool("settings", "lose_focus_pause", true);
global.ime_block = ini_read_bool("settings", "ime_block", true); // 输入法屏蔽开关（个别输入法环境异常时可关）
global.ui_anim = clamp(ini_read_real("settings", "ui_anim", 0), 0, 2); // 界面动效分级：0=关闭 1=基础 2=完全（设置界面「画面设置」页的滑块改它）
// 暂停滤镜：[settings] pause_filter
//   false（默认）= 原来的行为：空格暂停时叠一层黑色半透明遮罩
//   true          = 开启该选项后，暂停页不再绘制黑色半透明遮罩（暂停时能直接看清战场）
global.pause_filter = ini_read_bool("settings", "pause_filter", false);
// 兼容旧配置：键缺失时补写，玩家可手改 %LOCALAPPDATA%\FVM_Reborn\config.ini
if (ini_read_string("settings", "pause_filter", "") == "") {
    ini_write_bool("settings", "pause_filter", false);
}
// 兼容旧配置：键缺失时补写，玩家可手改 %LOCALAPPDATA%\FVM_Reborn\config.ini 关闭
if (ini_read_string("settings", "ime_block", "") == "") {
    ini_write_bool("settings", "ime_block", true);
}

// ══ 鼠标限频（native 的 WH_MOUSE_LL 钩子 + SendInput 补发）════════════════════
// [settings] mouse_limit_enabled：总开关，默认 false（关闭）。
//   关闭时 obj_file_manager 里所有鼠标钩子代码整段跳过，native 侧一次都不会安装钩子、
//   也不会注入任何鼠标事件 —— 游戏走系统原生鼠标输入，玩家侧零风险。
//   开启后按 [settings] mouse_limit_hz 限频（默认 500 Hz，设 0 视同关闭）。
// 两个键都在下面 ini_open / ini_close 区间内读取（读在区间外会报 INI 文件未定义），
// 旧配置缺键时补写默认值，玩家可手改 %LOCALAPPDATA%\FVM_Reborn\config.ini。
global.mouse_limit_enabled = ini_read_bool("settings", "mouse_limit_enabled", false);
if (ini_read_string("settings", "mouse_limit_enabled", "") == "") {
    ini_write_bool("settings", "mouse_limit_enabled", false);
}
global.mouse_limit_hz = ini_read_real("settings", "mouse_limit_hz", 500);
if (ini_read_string("settings", "mouse_limit_hz", "") == "") {
    ini_write_real("settings", "mouse_limit_hz", 500);
}
for (var i = 0; i < array_length(global.keybind_config); i++) {
	    var kb = global.keybind_config[i];
	    var key_val = ini_read_real("keybinds", kb.name, kb.default1);
	    global.keybind_map[? kb.name] = key_val;
	    // 兼容旧配置：后加的键位（如「控制台」）在旧 config.ini 里没有这一行，补写一条默认值
	    if (ini_read_string("keybinds", kb.name, "") == "") {
	        ini_write_real("keybinds", kb.name, kb.default1);
	    }
}

// 控制台开关：config.ini → [settings] console_enabled
//   true（默认）= 可用；false = 完全禁用（~ 键不响应，指令也不执行）
// 旧配置补写，玩家可手改 %LOCALAPPDATA%\FVM_Reborn\config.ini
global.console_enabled = ini_read_bool("settings", "console_enabled", false);
if (ini_read_string("settings", "console_enabled", "") == "") {
    ini_write_bool("settings", "console_enabled", false);
}



ini_close();
audio_group_set_gain(music,global.music_volume,0)
audio_group_set_gain(sound,global.sound_volume,0)
window_set_fullscreen(global.fullscreen)
gpu_set_tex_filter(global.tex_fliter)
window_enable_borderless_fullscreen(global.borderless_window)

// 设置初始静音状态
global.music_volume_before_mute = global.music_volume > 0 ? global.music_volume : 0.7;
global.sound_volume_before_mute = global.sound_volume > 0 ? global.sound_volume : 0.7;

show_debug_message(working_directory)

// 屏蔽输入法（IME）：游戏内全程中文候选框不弹出
if (global.ime_block && native_disable_ime != undefined) {
    native_disable_ime(window_handle());
}

// ═══ 鼠标输入限频 ══════════════════════════════════════════════════════════
// 做法：native 侧（mouse_limit.h）用系统级 WH_MOUSE_LL 钩子，跑在独立线程上；快于目标
//       频率的移动被吞掉，被吞掉的位移以"上次注入位置"为基准累加，到时间点再以绝对
//       坐标一次性补发 —— 补回的是 100% 位移，与注入频率无关。
// 范围：只对快于目标频率的输入生效；等于或低于目标频率的鼠标逐条通过，不会变顿。
// 安全：① 启停由 GML 按 window_has_focus() 决定（native 不做任何前台/几何判断）；
//       ② 注入线程心跳超过 300 ms 未刷新则全部放行，不会冻结系统鼠标。
// 开关：[settings] mouse_limit_enabled（默认 false = 关闭）是总闸，关闭时项目内所有鼠标
//       钩子代码都跳过不执行；开启后再看 [settings] mouse_limit_hz（默认 500，0 = 关闭）。
//       两个值都已在上方 ini_open / ini_close 区间读取，此处仅作说明、不启用。
// ═════════════════════════════════════════════════════════════════════════════
// 启停统一由 obj_file_manager/Step_0.gml 管：此处不要直接调 native_start_mouse_limit，
// 以保证 ml_on 与 native 状态一致。
