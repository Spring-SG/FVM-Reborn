/// task_cat_notice —— 任务菜单左侧三个分类按钮（主线 / 支线 / 挑战）右上角的红点
///
/// 红点含义：该分类里存在「新解锁（state == "new"）」或「已完成待领取（state == "completed"）」的任务。
/// 只在固定时机算一次，不逐帧扫描存档（与 scripts/task_tip 同一套思路）：
///   · 打开任务菜单（obj_task_bg 的 Create 末尾）
///   · 点开一个任务条目（obj_task_line_bg 的 Mouse 4，new -> viewed）
///   · 点击领取按钮（obj_task_claim_btn 的 Mouse 4，领完可能又解锁了下一条）
///
/// 结果写进 obj_task_bg.task_cat_notice（长度 3 的布尔数组，下标 = 按钮的 btn_index），
/// obj_task_select_btn 的 Draw 只读它、不负责算。

/// @description 重新检查一次三类任务的提示状态，写进 obj_task_bg.task_cat_notice
function task_cat_notice_refresh(){
	if (!instance_exists(obj_task_bg)){
		return
	}
	var _notice = [false, false, false]
	var _tasks = global.save_data.tasks
	if (is_array(_tasks)){
		for (var i = 0; i < array_length(_tasks); i++){
			var _state = _tasks[i].state
			// 只有「新解锁」和「已完成待领取」要点红点；viewed / claimed 不点
			if (_state != "new" && _state != "completed"){
				continue
			}
			var _data = get_task_data(_tasks[i].id)
			if (is_undefined(_data)){
				continue
			}
			var _idx = -1
			if (_data.type == "main_task"){
				_idx = 0
			}
			else if (_data.type == "side_task"){
				_idx = 1
			}
			else if (_data.type == "challenge_task"){
				_idx = 2
			}
			if (_idx >= 0){
				_notice[_idx] = true
			}
		}
	}
	with (obj_task_bg){
		task_cat_notice = _notice
	}
}