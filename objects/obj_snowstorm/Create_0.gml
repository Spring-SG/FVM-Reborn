// ===== 暴风雪 =====
// 由 obj_event_manager 的 snowstorm 事件创建：事件每隔 interval 秒在随机格生成一个暴风雪。
// 一个「暴风雪」由同一对象的两个实例组成（用 layer_role 区分），这样警示框能落在卡片下方、
// 暴雪动画能盖在卡片上方：
//   layer_role 0 = 前层：播 spr_snowstorm 动画，动画播完给 5*5 范围里的卡片上冰冻 / 减速
//   layer_role 1 = 后层：只画 spr_snowstorm_warn 警示框（深度在所有卡片之后）
layer_role = 0
owner_inst = noone
warn_inst = noone

timer = 0
warn_pulse = 0

// 贴图与动画：精灵按 12fps 设计 → 每 5 帧推进一帧（与 obj_desert_tornado 同款）
sprite_index = spr_snowstorm
image_speed = 0
image_index = 0
image_alpha = 1
image_xscale = 1.8
image_yscale = 1.8
anim_delay = 5

// 效果范围：以自身为中心 5*5 格（半径 2）
effect_radius = 2
freeze_frames = 60 * 60		// 冰冻 60 秒
slow_frames = 120 * 60		// 减速 120 秒

// 深度：前层放在全部卡片（calculate_plant_depth 产出 -10 ~ -330）之前、
// 子弹与爆炸（-500 起）之后；后层在 Step 里改到 -1（卡片之后、地面贴图之前）
depth = -800

// 自身所在格：创建时放在格心，自己反算，不依赖创建者的赋值顺序
var _gp = get_grid_position_from_world(x, y)
grid_col = clamp(_gp.col, 0, global.grid_cols - 1)
grid_row = clamp(_gp.row, 0, global.grid_rows - 1)

/// 动画播完：5*5 范围内「非玩家 / 非无敌 / 非咖啡」的卡片冰冻 60 秒、减速 120 秒
/// 已有更长的同类状态时只延长不缩短（取 max），避免短暴风雪覆盖掉长 debuff
apply_freeze = function(){
	with obj_card_parent{
		if plant_id != "player" && plant_type != "coffee" && !invincible
		&& abs(grid_col - other.grid_col) <= other.effect_radius
		&& abs(grid_row - other.grid_row) <= other.effect_radius{
			frozen_timer = max(frozen_timer, other.freeze_frames)
			ice_timer = max(ice_timer, other.slow_frames)
		}
	}
}