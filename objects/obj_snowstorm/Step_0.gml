if global.is_paused{
	exit
}

// ---- 后层：只负责画警示框，前层收尾时一起销毁 ----
if layer_role == 1{
	if depth != -1{
		depth = -1		// 全部卡片（-10 起）之后、obj_battle 的地面贴图（0）之前
	}
	if !instance_exists(owner_inst){
		instance_destroy()
		exit
	}
	warn_pulse ++
	exit
}

timer ++

// ---- 首帧生成后层（同一对象，深度在卡片之后）----
if timer == 1{
	warn_inst = instance_create_depth(x, y, -1, obj_snowstorm)
	warn_inst.layer_role = 1
	warn_inst.owner_inst = id
	warn_inst.grid_col = grid_col
	warn_inst.grid_row = grid_row
}

// ---- 动画推进 ----
image_index = floor((timer - 1) / anim_delay)
if image_index < sprite_get_number(sprite_index){
	exit
}

// ---- 动画播完：结算冰冻 / 减速，两层一起收尾 ----
image_index = sprite_get_number(sprite_index) - 1
apply_freeze()
show_debug_message("snowstorm: freeze around (" + string(grid_col) + "," + string(grid_row) + ")")
if instance_exists(warn_inst){
	instance_destroy(warn_inst)
}
instance_destroy()