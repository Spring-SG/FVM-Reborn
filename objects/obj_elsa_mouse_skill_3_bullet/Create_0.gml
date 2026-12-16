/// 爱莎鼠技能3：冰龙卷子弹（移动与摧毁逻辑参考 obj_machine_shark_2_wind）
image_speed = 0
image_index = 0
image_alpha = 0
image_xscale = 1.8
image_yscale = 1.8

// 由 obj_elsa_mouse 创建后写入：col_f / row_f 为浮点格子坐标，target_row = 第4行（0 基 3）
col_f = 7
row_f = 0
target_row = 3
move_dir = -1	// -1 = 向左上，1 = 向左下

state = "appear"
timer = 0
anim_timer = 0
anim_delay = 5
move_phase = 0		// 0 = 纵向移动到第4行，1 = 斜向移动

vertical_speed = 1 / 20				// 每帧 0.05 行（3 行约 60 帧）
diag_col_speed = 6 / global.grid_cell_size_x
diag_row_speed = 3 / global.grid_cell_size_y