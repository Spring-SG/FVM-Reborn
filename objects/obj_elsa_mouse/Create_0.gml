// Inherit the parent event
event_inherited();

mouse_id = "elsa_mouse"
jump_times = 0
state = BOSS_STATE.APPEAR
hp = 100000
maxhp = 100000
immune_to_ash = true
wait_time = 240
cave = noone
sprite_index = spr_elsa_mouse_idle
is_boss = true

// 爱莎鼠全程为空中单位
target_type = "air"

image_alpha = 0
image_xscale = 1.8
image_yscale = 1.8
appear = false
first_appear = true	// appear 动画仅在首次出场时播放一次

// ===== 技能循环：0 = 技能1，1 = 技能2，2 = 技能3 =====
skill_count = 0
// 技能2 分两段释放（移动到第10列两次），1 = 第二段
skill2_phase = 0

// ===== 技能1 =====
skill1_destroy_count = 5			// 随机摧毁 5 个格子上的卡片
skill1_cast_time = 10 * 5			// 释放帧
skill1_anim_frames = 28				// 动画半段帧数（28 正常 + 28 受伤）

// ===== 技能2 =====
skill2_row_min = 1					// 2-6 行（0 基下标 1..5）
skill2_row_max = 5
skill2_col = 10						// 第 10 列（与 x-90 口径配套：本体落在 1 基第 10 列）
skill2_cast_times = [13 * 5, 15 * 5, 17 * 5, 19 * 5]	// 4 轮齐射
skill2_damage = 50
skill2_bullet_speed = 14
skill2_anim_frames = 23				// 动画半段帧数（23 正常 + 23 受伤）

// ===== 技能3 =====
skill3_row = 3						// 第 4 行（0 基）
skill3_col = 8						// 第 8 列（与 x-90 口径配套：本体落在 1 基第 8 列）
skill3_bullet_col = 7				// 本体实际所在列（0 基，即 1 基第 8 列）
skill3_cast_time = 10 * 5			// 召唤帧
skill3_anim_frames = 24				// 动画半段帧数（24 正常 + 24 受伤）

// ===== 其它动画帧数 =====
appear_anim_frames = 11				// 11 正常 + 11 受伤
idle_anim_frames = 14				// 14 正常 + 14 受伤
move_anim_frames = 10				// 10 正常 + 10 受伤

// DISAPPEAR 位移目标
mv_target_x = 0
mv_target_y = 0

hpbar_inst = instance_create_depth(450,1040,-900,obj_boss_hpbar)
hpbar_inst.target_boss = id
hpbar_inst.boss_id = mouse_id

if obj_battle.boss_count > 0{
	hpbar_inst.y -= 40
}