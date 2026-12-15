 // Inherit the parent event
event_inherited();
hp = 1200
maxhp = 1200
helmet_hp = 900
helmet_max_hp = 900
move_anim = 8
attack_anim = 4
death_anim = 12
move_speed = 0.6
mouse_id = "snow_balloon_mouse"
attack_range = 90

target_type = "air"

state = ENEMY_STATE.APPEAR
sprite_index = spr_snow_balloon_mouse_air
special_ash = true
anim_timer = 0
immune_to_ash = true
thrown = false

// 飞行时抬高贴图，避免气球距离地面太近（同 obj_flight_barrier_mouse）
y -= 30

