// Inherit the parent event
event_inherited();

timer = 0
hp = 600
maxhp = 600
banding_cave_obj = noone
image_alpha = 0
y_speed = 2
state = "appear"
anim_wait = 90
special_ash = true
mouse_id = "pharaoh_coffin"

// 障碍格占用记录（存活时占格，Destroy / Room End 时还原）
current_grid_type = ""
obstacle_col = -1
obstacle_row = -1
grid_claimed = false