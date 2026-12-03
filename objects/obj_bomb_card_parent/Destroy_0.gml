/// 炸弹卡片通用引爆流程（obj_bomb_card_parent）
/// 子对象在 Create 里配置下面这些变量，Destroy 只保留自己的表现层，结尾调 event_inherited()：
///   bomb_rects         矩形爆炸范围列表，每项 [横向半径(px), 行半径]，见 bomb_in_blast()
///   bomb_target_type   只炸某类目标（"" = 不限；麻辣串炸弹用 "air"）
///   bomb_require_idle  是否必须处于 CARD_STATE.IDLE 才引爆（开水壶 / 冰桶）
///   bomb_clear_ladder  是否连带清除范围内的梯子
///   bomb_ash_sprite    灰烬特效固定贴图（-1 = 沿用被炸对象的贴图；冰桶用冰冻碎屑）
///   bomb_ignore_immune 不看免疫灰烬，只要血比伤害多就只造成伤害（冰桶）
///   bomb_drop_flame    是否给每个命中的敌人掉一簇火苗（美食烟花）

var _target_type = variable_instance_exists(id, "bomb_target_type") ? bomb_target_type : "";
var _require_idle = variable_instance_exists(id, "bomb_require_idle") ? bomb_require_idle : false;
var _clear_ladder = variable_instance_exists(id, "bomb_clear_ladder") ? bomb_clear_ladder : false;
var _ash_sprite = variable_instance_exists(id, "bomb_ash_sprite") ? bomb_ash_sprite : -1;
var _ignore_immune = variable_instance_exists(id, "bomb_ignore_immune") ? bomb_ignore_immune : false;
var _drop_flame = variable_instance_exists(id, "bomb_drop_flame") ? bomb_drop_flame : false;

var _armed = true;
if (_require_idle && state != CARD_STATE.IDLE) {
	_armed = false;
}

if (_armed) {
	// ========== 范围内的敌人：斩杀 / 伤害 / 灰烬 ==========
	with (obj_enemy_parent) {
		if (bomb_in_blast(other, x, grid_row)
			&& (_target_type == "" || target_type == _target_type)) {
			bomb_hit_enemy(other, other.atk, _ash_sprite, _ignore_immune, _drop_flame);
		}
	}

	// ========== 范围内的梯子一起清掉 ==========
	if (_clear_ladder) {
		with (obj_ladder) {
			if (host_plant != noone && instance_exists(host_plant)
				&& bomb_in_blast(other, host_plant.x, host_plant.grid_row)) {
				instance_destroy();
			}
		}
	}
}

// 交给 obj_card_parent：任务计数 + 从网格里摘掉自己
event_inherited();