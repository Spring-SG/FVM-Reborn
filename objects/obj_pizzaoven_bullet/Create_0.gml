/// 披萨炉子弹：飞到 target_x 后转为原地扫射，伤害由 Step 内 place_meeting 判定
event_inherited();

damage_type = "air";
target_type = "air";
target_x = 0;
target_enemy = noone;
state = "move";

// 飞行阶段撞击：距目标点 charge_range 像素以外，接触到的敌人立刻吃一次 charge_mult 倍攻击力
charge_range = 200;      // 距目标点 200 像素以内不结算飞行伤害
charge_mult = 15;        // 飞行伤害 = 攻击力 × 15
charge_hit_list = [];    // 已经吃过飞行伤害的敌人实例，保证每个敌人每发子弹只吃一次

// 不用通用碰撞流程，避免和 Step 内的范围判定重复结算
bullet_collides_enemy = false;