// Inherit the parent event
event_inherited();

timer = 0
death_timer = 0
hp = 10000
maxhp = 10000
banding_cave_obj = noone
immune_to_ash = true
image_alpha = 1
y_speed = 15
x_speed = -3
state = "appear"
anim_wait = 90
special_ash = true
mouse_id = "angelababy_diamond"
target_type = "obstacle"

current_grid_type = ""

// 障碍格占用记录（存活时占格，Destroy / Room End 时还原）
obstacle_col = -1
obstacle_row = -1
grid_claimed = false