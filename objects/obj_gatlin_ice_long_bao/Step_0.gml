if global.is_paused{
	exit
}
event_inherited(); 
if state == CARD_STATE.SLEEP{
	exit
}
var current_flash_speed = flash_speed
if is_slowdown{
	current_flash_speed *= 2
}
//检测自身右方是否有敌人（查索敌表，不遍历敌人）
var has_enemy = tg_normal_has(grid_row, grid_col)
//攻击逻辑
if (has_enemy) {
    if (attack_timer <= cycle - attack_anim * current_flash_speed) {
        attack_timer++;
    } else if (attack_timer <= cycle) {
        attack_timer++;
        state = CARD_STATE.ATTACK;
    } else {
        event_user(1); // 发射子弹
        attack_timer = 0;
        state = CARD_STATE.IDLE;
    }
	if shape < 2{
		if (attack_timer == cycle - 2*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 4*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 6*flash_speed){
			event_user(1);
		}
	}
	else{
		if (attack_timer == cycle - 1*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 2*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 3*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 4*flash_speed){
			event_user(1);
		}
		if (attack_timer == cycle - 5*flash_speed){
			event_user(1);
		}
	}
} else {
    // 没有符合条件的敌人，重置状态
    attack_timer = 0;
    state = CARD_STATE.IDLE;
}


