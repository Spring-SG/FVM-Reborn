/// @file card_unlock_table
/// @description 卡片 → 解锁关卡名 的对照表，供背包里未解锁卡片的「解锁方式」提示使用
///
/// ⚠️ 本文件由 tools/gen_card_unlock_table.py 生成，请勿手改。
///    关卡 JSON 的 rewards[*].card_unlock 或世界地图关卡名有变动后，重新运行：
///        python tools/gen_card_unlock_table.py
///
/// 关卡名取自 scripts/maps_init 里世界地图上显示的关卡名；同一张卡在普通/困难/勇士
/// 多个文件里重复登记时，取世界地图里排在最前的那一关。表里查不到的卡（商店出售、
/// 初始解锁）由 card_unlock_location() 统一按「商店购买」返回。

/// @function card_unlock_table_get
/// @description 卡片 id → 关卡名。首次调用时建表，之后复用（不在悬停 / 每帧里重建）
/// @returns {Struct}
function card_unlock_table_get() {
	if (!variable_global_exists("card_unlock_table")) {
		global.card_unlock_table = {
			"ice_long_bao": "色拉岛（陆）",
			"wooden_plate": "色拉岛（陆）",
			"coffee_cup": "色拉岛（水）",
			"goblet_lamp": "色拉岛（水）",
			"salad_pult": "色拉岛（水）",
			"coke_bomb": "曲奇岛",
			"double_long_bao": "曲奇岛",
			"mouse_clip": "曲奇岛",
			"chocolate_bread": "慕斯岛",
			"coffee_pot": "慕斯岛",
			"ice_bucket_bomb": "香槟岛（陆）",
			"stinky_tofu_pult": "香槟岛（陆）",
			"water_tea_cup": "香槟岛（陆）",
			"brazier": "香槟岛（水）",
			"cat_box": "香槟岛（水）",
			"kettle_bomb": "香槟岛（水）",
			"triple_wine_rack": "香槟岛（水）",
			"coffee_grounds": "神殿",
			"wine_bottle_bomb": "神殿",
			"wooden_cork": "神殿",
			"double_water_pipe": "布丁岛（日）",
			"melon_shield": "布丁岛（日）",
			"sausage": "布丁岛（夜）",
			"steel_wool": "布丁岛（夜）",
			"fishbone": "可可岛（日）",
			"hamburger": "可可岛（日）",
			"oil_lamp": "可可岛（夜）",
			"ventilation_fan": "咖喱岛（日）",
			"egg_boiler_pult": "咖喱岛（夜）",
			"chocolate_pult": "深渊岛",
			"sugar_ball_pult": "星渊岛",
			"double_ice_long_bao": "芥末小屋（日）",
			"cat_chest": "芥末小屋（夜）",
			"cherry_pudding": "薄荷海滩（日）",
			"skewer_bomb": "芝士城堡",
			"triple_ice_long_bao": "炭烧雨林（日）",
			"triple_long_bao": "炭烧雨林（日）",
			"hotdog_cannon": "炭烧雨林（夜）",
			"oden_pot": "抹茶庄园（日）",
			"whisky_bomb": "抹茶庄园（夜）",
			"cotton_candy": "玛奇朵港",
			"pizza_oven": "吉拉朵港",
			"pineapple_explosive_bread": "棉花糖天空（日）",
			"ice_cream": "棉花糖天空（夜）",
			"lightning_baguette": "雪顶火山",
			"xinjiang_fried_noodles": "茴香竹筏（日）",
			"king_long_bao": "茴香竹筏（夜）",
			"king_triple_long_bao": "孜然断桥（日）",
			"chili_powder": "月桂天空（日）",
			"tang_hu_lu": "月桂天空（夜）",
			"beef_hotpot": "花椒浮岛（日）",
			"spicy_pot": "花椒浮岛（夜）",
			"pan_fried_bun": "丁香彩虹（日）",
			"soda_bubble": "金枪鱼洋流",
			"coal_starfish": "珊瑚洋流（夜）",
			"horseshoe_crab_bread": "北极贝湍流",
			"curry_lobster_cannon": "海葵洋流（日）",
			"sugar_roxburghii": "戚风营地（日）",
			"nut_frier": "冰啤酒吧（日）",
			"parsnip_salad": "芦荟沙丘（日）",
			"fruit_tart": "沙棘绿洲",
			"cactus_sashimi": "仙人掌盆地（夜）",
			"roast_lizard_pult": "鱼骨沙漠（日）",
		};
	}
	return global.card_unlock_table;
}

/// @function card_unlock_location
/// @description 未解锁卡片的解锁方式：关卡名；不在关卡里解锁的返回「商店购买」
/// @param {String} _card_id 卡片 id
/// @returns {String}
function card_unlock_location(_card_id) {
	var _table = card_unlock_table_get();
	if (variable_struct_exists(_table, _card_id)) {
		return _table[$ _card_id];
	}
	return "商店购买";
}
