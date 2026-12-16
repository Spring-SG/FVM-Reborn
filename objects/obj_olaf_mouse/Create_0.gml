// Inherit the parent event
event_inherited();

mouse_id = "olaf_mouse"
state = BOSS_STATE.APPEAR
hp = 50000
maxhp = 50000
immune_to_ash = true
wait_time = 300
sprite_index = spr_olaf_mouse_idle
idle_spr = spr_olaf_mouse_idle
is_boss = true
target_type = "normal"

skill_count = 0
image_alpha = 0
appear = false
t_pos = {}
x_move = 0
y_move_speed = 0

hpbar_inst = instance_create_depth(450,1040,-900,obj_boss_hpbar)
hpbar_inst.target_boss = id
hpbar_inst.boss_id = mouse_id

if obj_battle.boss_count > 0{
	hpbar_inst.y -= 40
}