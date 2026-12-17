// obj_small_furnace 的 Create 事件
//plant_id = "small_fire";  // 唯一标识符
event_inherited();  // 继承父对象属性
plant_id = "ventilation_fan"; 
// 设置对象类型和精灵

event_user(0)
sprite_index = spr_ventilation_fan
if shape == 1{
	sprite_index = spr_ventilation_fan_1
}
else if shape == 2{
	sprite_index = spr_ventilation_fan_2
}
// ========== 特定属性默认值 ==========
if shape >= 1{
	hp *= 5
	max_hp *= 5
}
attack_anim = 26;
idle_anim = 12
flash_speed = 5
invincible = true
plant_type = "normal"
is_slowdown = false

effect_timer = 0

ignore_list = ["mario_mouse","mario_pipeline","arno","pharaoh_coffin","temple_pharaoh","ice_residue","rumble","abyss_pharaoh",
				"pink_paul","paul_tentacle","blonde_mary","pete","pete_claw","pete_spike","bat_mouse","barrier","hells_messenger","messenger_mace","messenger_poop",
				"needle_baron","baron_bats","irritable_jack","irritable_jack_rock","hot_vajra","hot_vajra_spike","paratrooper_mouse_shield",
				"fog_julie","lieutenant_buzz","huang_xiaoming","angelababy","angelababy_diamond","mouse_train_1","aircraft_carrier","captain_america_mouse",
				"captain_rainbow","iron_man_mouse","mouse_train_2","iron_man","machine_bomb_mouse","spider_man_mouse","hulk_mouse","mouse_train_3",
				"mermaid_mary","mermaid_wave","machine_shark_1","undersea_submarine","lobster_knight","electric_jellyfish","jellyfish_bullet","war_god",
				"war_god_duck","war_god_wood","hercules","thor","travel_record","beverage_machine","beverage_bullet","travel_record_moon","face_cookie",
				"witch_shaman_mouse","hermit_crab_mouse","medusa","tribal_chief_mouse","awaken_medusa","ufo_mouse","anubis_mouse",
				"olaf_mouse","ice_giant_mouse","elsa_mouse","ice_giant_mouse_ice_spike"
]
