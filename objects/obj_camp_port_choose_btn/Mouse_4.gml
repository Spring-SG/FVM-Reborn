if unlocked{
	global.audio.play(snd_button,0,0)
	close_count = 2
}
else{
	if level_require > 80{
		show_notice("暂未开放，敬请期待！",60)
	}
	else{
		show_notice("达到"+string(level_require)+"级以解锁此地图",60)
	}
}