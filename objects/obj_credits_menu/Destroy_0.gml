// 释放过渡用的 surface 与子对象登记表（surfaces / ds_list 不会自己回收）
panel_anim_free(id);
// 关掉菜单时刷新一次任务气泡（见 scripts/task_tip）
task_tip_check()
