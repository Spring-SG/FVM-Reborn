/// loading_tip —— 加载界面进度条下方的随机小贴士
/// 用法：
///   · obj_menu_manager Create：self.tip_index = loading_tip_pick(-1)
///   · obj_menu_manager pre_load_texture：每加载 4 个纹理组调用 loading_tip_pick 换一条
///   · obj_menu_manager on_draw：loading_tip_text(self.tip_index) 取文本

/// @description 返回全部小贴士文本
function loading_tip_list(){
	return [
		"同时携带小火炉和酒杯灯，通关更轻松！",
		"合成屋中高级材料可以替代低级材料使用。",
		"在背包中点击卡片可以编辑星级、转职、技能。",
		"情报岛中可以查看BOSS的详细技能。",
		"情报岛中可以查看关卡的掉落物信息。",
		"魔塔蛋糕中点击未解锁的关卡可以提前查看转职奖励。",
		"情报岛中可以查看卡片相对原版的改动。",
		"魔塔的转职奖励不仅是为了更好地通关主线，也可能是为了下一关做准备……",
		//"魔塔打不过的话，请在心中默念“万恶的永恒”。",
	]
}

/// @description 随机抽取一条小贴士下标，尽量不与上一条重复
/// @param {Real} _prev 上一次的下标（-1 表示没有）
function loading_tip_pick(_prev){
	var _list = loading_tip_list();
	var _n = array_length(_list);
	if (_n <= 0) return -1;
	if (_n == 1) return 0;
	var _i = irandom(_n - 1);
	if (_i == _prev){
		// 在其余 n-1 条里重新抽一条
		_i = (_prev + 1 + irandom(_n - 2)) mod _n;
	}
	return _i;
}

/// @description 按下标取小贴士文本
/// @param {Real} _index 小贴士下标
function loading_tip_text(_index){
	var _list = loading_tip_list();
	if (_index < 0 || _index >= array_length(_list)) return "";
	return _list[_index];
}