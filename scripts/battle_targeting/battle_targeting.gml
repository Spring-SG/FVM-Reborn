/// battle_targeting —— 战斗索敌表
///
/// 每帧由 obj_battle_targeting 的 Begin Step 调一次 tg_scan()：
/// **全场敌人只遍历一次**，结果写进下面这些全局表，卡片 / 子弹只查表，不再各自 with(obj_enemy_parent)。
///
/// 敌人 target_type 分 6 类（TG_TYPES），下标即槽位：
///   0 normal / 1 obstacle / 2 diver / 3 air / 4 dance / 5 underground
///
/// 表（stride = grid_cols + 2，格子下标沿用 obj_battle 的 row * stride + col）：
///   global.has_enemy_<type>[row*stride+col]      该格该类敌人数量（行内已做前缀和 → 区间查询 O(1)）
///   global.enemy_array[row*stride+col]           该格敌人实例列表
///   global.enemy_array_left[row]                 col < 0（已走到场地左侧）的敌人
///   global.tg_norm_next[row*(grid_cols+1)+col]   **normal 卡片的索敌表**：本行从 col 起最靠左的目标列，-1 = 没有
///   global.tg_track_id / tg_track_x / tg_track_hp   章鱼烧：最靠左的可打敌人（normal / diver / air）
///   global.tg_air_id / tg_air_x / tg_air_hp         糖葫芦：最靠左的空中敌人（章鱼烧优先进攻它）
///   global.tg_curry_col/row/x/hp                    咖喱龙虾炮：目标**格**（最大生命优先，同血量取更左）
///   global.tg_curry_alive[row*stride+col]           该格是否还有可打的敌人（炮弹判定目标格失效用）
///
/// ⚠ 本脚本只能由 obj_battle_targeting 调用。扫描放在 Begin Step，
///   这样无论实例创建顺序如何，卡片的 Step 一定读到本帧刚算好的表。
/// ⚠ 敌人坐标取的是上一帧 Step 的结果（与旧的 obj_battle 结尾扫描完全一致）。

#macro TG_TYPES 6

/// 掩码位
#macro TG_BIT_NORMAL      1
#macro TG_BIT_OBSTACLE    2
#macro TG_BIT_DIVER       4
#macro TG_BIT_AIR         8
#macro TG_BIT_DANCE       16
#macro TG_BIT_UNDERGROUND 32

/// 卡片 target_type → 可打敌人的槽位掩码（与 can_target_on(card_type, enemy_type) 等价）
///   当前索敌表只预生成 normal（normal + obstacle）这一种，其余掩码留给以后按需扩展
function tg_mask(_card_target_type) {
	switch (_card_target_type) {
		case "all":      return 63;
		case "rotate":   return 63;
		case "normal":   return TG_BIT_NORMAL | TG_BIT_OBSTACLE;
		case "air_only": return TG_BIT_AIR;
		case "air":      return TG_BIT_NORMAL | TG_BIT_AIR;
		case "track":    return TG_BIT_NORMAL | TG_BIT_DIVER | TG_BIT_AIR;
		case "throw":    return TG_BIT_NORMAL | TG_BIT_DIVER;
		case "pierce":   return TG_BIT_NORMAL | TG_BIT_OBSTACLE | TG_BIT_DANCE;
		case "d_fruit":  return TG_BIT_NORMAL | TG_BIT_OBSTACLE | TG_BIT_DIVER | TG_BIT_DANCE | TG_BIT_UNDERGROUND;
	}
	// 未知 / "invisible" 这类卡：can_target_on 只放行 normal
	return TG_BIT_NORMAL;
}

/// 建表（obj_battle_targeting 的 Create 调用；grid_* 必须已经赋值）
function tg_init() {
	global.tg_rows = global.grid_rows;
	global.tg_cols = global.grid_cols;
	var _size = global.tg_rows * (global.tg_cols + 2);

	global.has_enemy_normal      = array_create(_size, 0);
	global.has_enemy_obstacle    = array_create(_size, 0);
	global.has_enemy_diver       = array_create(_size, 0);
	global.has_enemy_air         = array_create(_size, 0);
	global.has_enemy_dance       = array_create(_size, 0);
	global.has_enemy_underground = array_create(_size, 0);

	global.enemy_array = array_create(_size);
	for (var _i = 0; _i < _size; _i++) {
		global.enemy_array[_i] = [];
	}
	global.enemy_array_left = array_create(global.tg_rows);
	for (var _r = 0; _r < global.tg_rows; _r++) {
		global.enemy_array_left[_r] = [];
	}

	// 行 × (列数 + 1)：最后一列收纳「地图右侧之外」的敌人
	global.tg_norm_next = array_create(global.tg_rows * (global.tg_cols + 1), -1);

	global.tg_curry_alive = array_create(_size, false);
	global.tg_curry_col = -1;
	global.tg_curry_row = -1;
	global.tg_curry_hp  = 0;
	global.tg_curry_x   = 0;

	global.tg_track_id = noone;
	global.tg_track_x  = 0;
	global.tg_track_hp = 0;

	global.tg_air_id = noone;
	global.tg_air_x  = 0;
	global.tg_air_hp = 0;
}

/// 每帧唯一一次敌人遍历，结果落表
function tg_scan() {
	if (!variable_global_exists("tg_norm_next")) {
		tg_init();
	} else if (global.tg_rows != global.grid_rows || global.tg_cols != global.grid_cols) {
		// 不同岛屿的行列数不一样，换关后重建
		tg_init();
	}

	var _rows   = global.tg_rows;
	var _cols   = global.tg_cols;
	var _stride = _cols + 2;
	var _size   = _rows * _stride;

	// ---------- 1. 清表（只跟格子数有关，与敌人数无关）----------
	for (var _i = 0; _i < _size; _i++) {
		global.has_enemy_normal[_i]      = 0;
		global.has_enemy_obstacle[_i]    = 0;
		global.has_enemy_diver[_i]       = 0;
		global.has_enemy_air[_i]         = 0;
		global.has_enemy_dance[_i]       = 0;
		global.has_enemy_underground[_i] = 0;
		array_resize(global.enemy_array[_i], 0);
		global.tg_curry_alive[_i] = false;
	}
	for (var _r = 0; _r < _rows; _r++) {
		array_resize(global.enemy_array_left[_r], 0);
	}

	global.tg_track_id = noone;
	global.tg_track_x  = 0;
	global.tg_track_hp = 0;

	global.tg_air_id = noone;
	global.tg_air_x  = 0;
	global.tg_air_hp = 0;

	global.tg_curry_col = -1;
	global.tg_curry_row = -1;
	global.tg_curry_hp  = 0;
	global.tg_curry_x   = 0;

	// ---------- 2. 全场唯一一次敌人遍历 ----------
	with (obj_enemy_parent) {
		if (hp <= 0) continue;

		var _gc = grid_col;
		var _gr = grid_row;
		var _in_row  = (_gr >= 0 && _gr < _rows);
		var _in_cell = (_in_row && _gc >= 0 && _gc < _stride);

		if (_in_cell) {
			var _idx = _gr * _stride + _gc;
			switch (target_type) {
				case "normal":      global.has_enemy_normal[_idx]      += 1; break;
				case "obstacle":    global.has_enemy_obstacle[_idx]    += 1; break;
				case "diver":       global.has_enemy_diver[_idx]       += 1; break;
				case "air":         global.has_enemy_air[_idx]         += 1; break;
				case "dance":       global.has_enemy_dance[_idx]       += 1; break;
				case "underground": global.has_enemy_underground[_idx] += 1; break;
			}
			array_push(global.enemy_array[_idx], id);
		} else if (_in_row && _gc < 0) {
			array_push(global.enemy_array_left[_gr], id);
		}

		// ---------- 三张追踪卡的目标（y > 0 = 已进入场地）----------
		if (_in_row && y > 0) {
			if (can_hit("track", target_type)) {
				// 章鱼烧：最靠左的可打敌人（同 x 取血高的）
				if (global.tg_track_id == noone || x < global.tg_track_x
					|| (x == global.tg_track_x)) {
					global.tg_track_id = id;
					global.tg_track_x  = x;
					//global.tg_track_hp = hp;
				}
				// 咖喱龙虾炮：目标格（最大生命优先，同血量取更靠左的）
				if (_in_cell) {
					global.tg_curry_alive[_idx] = true;
					if (maxhp > global.tg_curry_hp
						|| (maxhp == global.tg_curry_hp && (global.tg_curry_col < 0 || _gc < global.tg_curry_col))) {
						global.tg_curry_hp  = maxhp;
						global.tg_curry_col = _gc;
						global.tg_curry_row = _gr;
						global.tg_curry_x   = x;
					}
				}
			}
			// 糖葫芦 / 章鱼烧优先目标：最靠左的空中敌人（同 x 取血高的）
			if (target_type == "air") {
				if (global.tg_air_id == noone || x < global.tg_air_x
					|| (x == global.tg_air_x)) {
					global.tg_air_id = id;
					global.tg_air_x  = x;
					//global.tg_air_hp = hp;
				}
			}
		}
	}

	// ---------- 3. normal 卡片索敌表：行 × (列数 + 1) ----------
	// 先看每格「normal + obstacle 的存量」，再从右往左填「本行从该列起最靠左的目标列」
	for (var _r2 = 0; _r2 < _rows; _r2++) {
		var _base = _r2 * (_cols + 1);

		// 最后一列（下标 = grid_cols）代表地图右侧之外：col >= grid_cols 的敌人全部并入这里
		var _next = -1;
		for (var _cc = _cols; _cc < _stride; _cc++) {
			var _fi = _r2 * _stride + _cc;
			if (global.has_enemy_normal[_fi] + global.has_enemy_obstacle[_fi] > 0) {
				_next = _cols;
				break;
			}
		}
		global.tg_norm_next[_base + _cols] = _next;

		for (var _c = _cols - 1; _c >= 0; _c--) {
			var _ci = _r2 * _stride + _c;
			if (global.has_enemy_normal[_ci] + global.has_enemy_obstacle[_ci] > 0) {
				_next = _c;
			}
			global.tg_norm_next[_base + _c] = _next;
		}
	}

	// ---------- 4. 行内前缀和（爆米花机 / 三酒架 / 炭烧海星 / 双水管沿用）----------
	for (var _r3 = 0; _r3 < _rows; _r3++) {
		var _row_base = _r3 * _stride;
		for (var _j = 1; _j < _stride; _j++) {
			global.has_enemy_normal[_row_base + _j]      += global.has_enemy_normal[_row_base + _j - 1];
			global.has_enemy_obstacle[_row_base + _j]    += global.has_enemy_obstacle[_row_base + _j - 1];
			global.has_enemy_diver[_row_base + _j]       += global.has_enemy_diver[_row_base + _j - 1];
			global.has_enemy_air[_row_base + _j]         += global.has_enemy_air[_row_base + _j - 1];
			global.has_enemy_dance[_row_base + _j]       += global.has_enemy_dance[_row_base + _j - 1];
			global.has_enemy_underground[_row_base + _j] += global.has_enemy_underground[_row_base + _j - 1];
		}
	}
}

// ======================= 查询接口 =======================

/// 本行从 _col 起最靠左的 normal 卡片目标列（-1 = 没有目标）
///   表宽 grid_cols + 1，最后一列收纳地图右侧之外的敌人
function tg_normal_next_col(_row, _col) {
	if (!variable_global_exists("tg_norm_next")) return -1;
	if (_row < 0 || _row >= global.tg_rows) return -1;
	if (_col < 0) _col = 0;
	if (_col > global.tg_cols) return -1;
	return global.tg_norm_next[_row * (global.tg_cols + 1) + _col];
}

/// 本行从 _col 起是否有 normal 卡片可以打的目标
function tg_normal_has(_row, _col) {
	return tg_normal_next_col(_row, _col) >= 0;
}

/// 糖葫芦的目标：最靠左的空中敌人（没有返回 noone）
function tg_air_target() {
	if (!variable_global_exists("tg_air_id")) return noone;
	if (!instance_exists(global.tg_air_id)) return noone;
	return global.tg_air_id;
}

/// 章鱼烧的目标：优先空中敌人，否则最靠左的可打敌人（没有返回 noone）
function tg_takoyaki_target() {
	if (!variable_global_exists("tg_track_id")) return noone;
	var _air = tg_air_target();
	if (_air != noone) return _air;
	if (!instance_exists(global.tg_track_id)) return noone;
	return global.tg_track_id;
}

/// 咖喱龙虾炮的目标**格**（没有返回 noone）
function tg_curry_target() {
	if (!variable_global_exists("tg_curry_col")) return noone;
	if (global.tg_curry_col < 0 || global.tg_curry_row < 0) return noone;
	return { col: global.tg_curry_col, row: global.tg_curry_row };
}

/// 咖喱龙虾炮：某个格子现在还有没有可打的敌人
function tg_curry_cell_alive(_col, _row) {
	if (!variable_global_exists("tg_curry_alive")) return false;
	if (_col < 0 || _row < 0) return false;
	var _idx = _row * (global.tg_cols + 2) + _col;
	if (_idx < 0 || _idx >= array_length(global.tg_curry_alive)) return false;
	return global.tg_curry_alive[_idx];
}
