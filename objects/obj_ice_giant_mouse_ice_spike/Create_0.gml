// Inherit the parent event
event_inherited();

mouse_id = "ice_giant_mouse_ice_spike"
timer = 0
clear_timer = 0
hp = 5000
maxhp = 5000
immune_to_ash = true
special_ash = true
target_type = "obstacle"
is_boss = false
state = "appear"

sprite_index = spr_ice_giant_mouse_ice_spike
image_speed = 0
image_index = 0
image_alpha = 1
image_xscale = 1.8
image_yscale = 1.8

// 障碍格占用记录（存活时占格，Destroy / Room End 时还原）
obstacle_col = -1
obstacle_row = -1
current_grid_type = ""
grid_claimed = false