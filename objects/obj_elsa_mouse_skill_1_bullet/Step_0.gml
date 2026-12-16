if global.is_paused{
	exit
}

timer ++
image_index = min(9, floor(timer / 5))
if timer >= 10 * 5 - 1{
	instance_destroy()
}