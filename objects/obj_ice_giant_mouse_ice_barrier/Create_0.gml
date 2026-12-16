timer = 0
lifetime = 30 * 60

sprite_index = spr_ice_giant_mouse_ice_barrier
image_speed = 0
image_index = 0
image_alpha = 1
image_xscale = 1.8
image_yscale = 1.8

// 障碍格占用记录（不算老鼠单位，只把本格变成障碍格并在 30 秒后还原）
obstacle_col = -1
obstacle_row = -1
current_grid_type = ""
grid_claimed = false