// obj_plant_parent 的 Create 事件
// ========== 基础属性 ==========
name = "未命名植物"
cost = 0
description = ""
cooldown = 0
hp = 100
max_hp = 100
atk = 0
range = 0
attack_type = ATTACK_TYPE.PRODUCER
plant_type = ""
feature_type = "normal"
target_card = "none"
target_type = "normal"
shape = 0
skill = 0
invincible = false
can_shovel_remove = true
is_slowdown = false

// ========== 生产相关 ==========
state = CARD_STATE.IDLE
timer = 0
attack_timer = 0
cycle = 0
origin_cycle = 0
first_produce = 0
first_produce_delay = 0
flame_produce = 0
awake_buff_timer = 0

// ========== 位置信息 ==========
grid_col = -1
grid_row = -1
depth_value = 0
depth_group = 0  // 0=前景, 1=中景, 2=背景

// ========== 动画控制 ==========
image_speed = 0
flash_speed = 6
attack_anim = 0
banding_star_obj = noone
banding_water_obj = noone
banding_sleep_obj = noone
flash_value = 0
idle_anim = 0
ice_timer = 0
frozen_timer = 0
is_frozen = false
// 置 true 后父对象不再驱动逐帧动画，由子对象自己接管（见 obj_card_parent 的 Step）
card_anim_override = false
// ===== 美杜莎石化冰冻：被美杜莎冰冻时改用石像外观 =====
is_medusa_statue = false
medusa_statue_timer = 0
medusa_statue_anim = 0
awake_anim = 0
// ===== 海盐粉护盾：持续期间免疫冰冻 / 减速 / 石化（obj_sea_salt 写入）=====
sea_salt_shield_timer = 0

// ========== 注册信息 ==========
plant_id = ""  // 植物唯一标识符
current_level = 0  // 当前等级

// ========= 是否有梯子 ========
have_loder = false
desert_wind_protect = false
desert_wind_protect_timer = 0

