// Inherit the parent event
event_inherited();

mouse_id = "ice_giant_mouse"
state = BOSS_STATE.APPEAR
hp = 80000
maxhp = 80000
immune_to_ash = true
wait_time = 240
sprite_index = spr_ice_giant_mouse_idle
is_boss = true

image_xscale = 1.8
image_yscale = 1.8
image_speed = 0
image_alpha = 0
appear = false

// 技能循环计数：0 = 下一个技能1，1 = 下一个技能2，2 = 下一个技能3
skill_count = 0
// 技能2分两段（移动到随机行第7列两次），1 表示第二段（加强版雪卷风）
skill2_phase = 0

// DISAPPEAR 跳跃移动参数
jump_duration = 13 * 5
jump_height = global.grid_cell_size_y * 0.9
jump_start_x = 0
jump_start_y = 0
jump_target_x = 0
jump_target_y = 0

// 技能3判定：当前 3*3 内的某一格是否摧毁过卡片
skill_hit_flag = false

hpbar_inst = instance_create_depth(450,1040,-900,obj_boss_hpbar)
hpbar_inst.target_boss = id
hpbar_inst.boss_id = mouse_id

if obj_battle.boss_count > 0{
	hpbar_inst.y -= 40
}