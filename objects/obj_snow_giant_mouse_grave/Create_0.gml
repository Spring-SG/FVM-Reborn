// Inherit the parent event
event_inherited();

timer = 0
clear_timer = 0
hp = 5000
maxhp = 5000
banding_cave_obj = noone
y_speed = 1
state = "appear"
current_grid_type = ""
target_type = "obstacle"
anim_wait = 90
special_ash = true
immune_to_ash = true
mouse_id = "snow_giant_mouse_grave"

// 障碍格占用记录（存活时占格，Destroy / Room End 时还原）
obstacle_col = -1
obstacle_row = -1
grid_claimed = false
