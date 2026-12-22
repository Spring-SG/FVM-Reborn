/// @function bomb_hit_enemy(_src, _damage, _ash_sprite, _ignore_immune, _drop_flame)
/// @desc 炸弹口径的单个敌人结算，必须在 with (obj_enemy_parent) 里调用。
///       规则：BOSS 只吃伤害；血已经空了直接清除（不出灰烬）；
///       can_mouse 走 into_act；免疫灰烬且血比伤害多时只掉血；其余灰烬 + 摧毁。
/// @param {Id.Instance} _src 伤害来源（炸弹卡 / 子弹 / 爆炸效果）
/// @param {Real} _damage 伤害值
/// @param {Real} _ash_sprite 灰烬固定贴图（-1 = 沿用被炸对象的贴图）
/// @param {Bool} _ignore_immune true = 不看免疫灰烬，只要血比伤害多就只掉血
/// @param {Bool} _drop_flame 命中是否掉一簇火苗（美食烟花）
/// @returns {Bool} true = 还活着（只掉血 / into_act / BOSS），false = 已被灰烬摧毁
function bomb_hit_enemy(_src, _damage, _ash_sprite = -1, _ignore_immune = false, _drop_flame = false)
{
	if (is_boss) {
		// BOSS 不参与斩杀，也不铺灰烬，只吃伤害
		damage_amount = _damage;
		damage_type = "all";
		event_user(0);
		return true;
	}

	if (hp <= 0) {
		// 血已经空了：直接清除斩杀，不再生成灰烬特效
		instance_destroy();
		return false;
	}

	if (variable_instance_exists(_src, "can_mouse_list")
		&& array_get_index(_src.can_mouse_list, mouse_id) != -1
		&& !can_dropped
		&& variable_instance_exists(id, "into_act")) {
		into_act();
		return true;
	}

	var _only_damage = _ignore_immune ? (hp > _damage) : (immune_to_ash && hp > _damage);
	if (_only_damage) {
		// 只造成伤害
		damage_amount = _damage;
		damage_type = "all";
		event_user(0);
	}
	else {
		// 旧逻辑：灰烬特效 + 直接摧毁
		var _skip_ash = (_ash_sprite >= 0 && special_ash);
		if (!_skip_ash) {
			var _ash = instance_create_depth(x, y - 20, depth, obj_mouse_ash_death);
			if (_ash_sprite >= 0) {
				_ash.sprite_index = _ash_sprite;
			}
			else if (special_ash) {
				_ash.special_ash = true;
				_ash.sprite_index = sprite_index;
				_ash.image_index = image_index;
			}
		}
		instance_destroy();
	}

	// 美食烟花：命中就掉一簇火苗（旧写法同样是"打中就掉"，不区分是否斩杀）
	if (_drop_flame && variable_instance_exists(_src, "shape")) {
		var _flame = instance_create_depth(x, y - 30, -2000, obj_flame);
		_flame.sprite_index = spr_flame_small;
		_flame.value = 15;
		if (_src.shape >= 1) {
			_flame.sprite_index = spr_flame;
			_flame.value = 25;
		}
	}

	// 已经被灰烬摧毁的目标不能再吃第二段伤害
	return _only_damage;
}