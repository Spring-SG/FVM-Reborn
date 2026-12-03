#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成卡片解锁对照表（scripts/card_unlock_table/card_unlock_table.gml）。

背包里鼠标悬停在未解锁卡片上时，要显示「解锁方式：<关卡名>」。这个信息只存在
关卡 JSON 的 rewards[*].card_unlock 里，逐个文件去查太慢（300 个文件、几百 KB），
所以在这里离线扫一遍，把结果编译成 GML 常量表 —— 游戏里查表是 O(1)，不读文件、
不遍历关卡。

用法（在项目根目录执行）：
    python tools/gen_card_unlock_table.py            # 重新生成
    python tools/gen_card_unlock_table.py --check    # 只检查是否最新（CI 用）

什么时候要重跑：
    关卡 JSON 里 card_unlock 有变动，或者世界地图（scripts/maps_init）改了关卡名。

取名规则：
    * 关卡名用 scripts/maps_init 里世界地图上显示的名字（与玩家看到的一致）；
    * 同一张卡在普通/困难/勇士多个文件里重复登记时，取世界地图里排在最前的那关；
    * 只扫非 _hard 文件（困难关的解锁奖励和普通关完全一致，扫了也是重复）。
查表查不到的卡（商店出售 / 初始解锁）由 GML 侧统一按「商店购买」显示。
"""

import argparse
import glob
import io
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEVEL_DIR = os.path.join(ROOT, "datafiles", "level_data")
MAPS_INIT = os.path.join(ROOT, "scripts", "maps_init", "maps_init.gml")
OUT_GML = os.path.join(ROOT, "scripts", "card_unlock_table", "card_unlock_table.gml")

# maps_init 里每个关卡条目的字段顺序是 id → name → ... → level_file，
# 中间隔着按钮素材/坐标/音乐，用非贪婪窗口跨过去就行。
MAP_ENTRY_RE = re.compile(
    r'"id":"([^"]+)"[\s\S]{0,400}?"name":"([^"]+)"[\s\S]{0,400}?"level_file":"([^"]+)"'
)


def load_level_json(path):
    """读关卡 JSON。关卡文件末尾带 \\x00，且个别文件有尾逗号（GML 的 json_parse 容忍）。"""
    text = io.open(path, encoding="utf-8").read().rstrip("\x00")
    text = re.sub(r",(\s*[}\]])", r"\1", text)
    return json.loads(text)


def read_map_levels():
    """解析 maps_init：返回 (关卡文件 → 关卡名, 关卡文件 → 世界地图里的先后序号)。"""
    text = io.open(MAPS_INIT, encoding="utf-8").read()
    name_by_file = {}
    order_by_file = {}
    for index, (_level_id, name, level_file) in enumerate(MAP_ENTRY_RE.findall(text)):
        key = level_file.replace("\\", "/")
        name_by_file.setdefault(key, name)
        order_by_file.setdefault(key, index)
    return name_by_file, order_by_file


def collect_unlocks():
    """扫关卡文件，返回 [(关卡序号, 关卡文件, 卡片 id)]，按关卡顺序排好。"""
    name_by_file, order_by_file = read_map_levels()
    found = {}
    for path in sorted(glob.glob(os.path.join(LEVEL_DIR, "**", "*.json"), recursive=True)):
        rel = os.path.relpath(path, LEVEL_DIR).replace("\\", "/")
        if rel.endswith("_hard.json"):
            continue
        try:
            data = load_level_json(path)
        except Exception as exc:            # 坏文件不该让整张表生成失败
            sys.stderr.write("[warn] 跳过无法解析的关卡：%s（%s）\n" % (rel, exc))
            continue
        for reward in data.get("rewards") or []:
            for card_id in reward.get("card_unlock") or []:
                if card_id in found:
                    continue
                if rel not in name_by_file:
                    sys.stderr.write(
                        "[warn] 关卡 %s 不在世界地图里，卡片 %s 的解锁名退化成文件名\n" % (rel, card_id)
                    )
                found[card_id] = (
                    order_by_file.get(rel, 10 ** 6),
                    rel,
                    name_by_file.get(rel) or data.get("display_name") or rel,
                )
    rows = [(rank, rel, card_id, name) for card_id, (rank, rel, name) in found.items()]
    rows.sort(key=lambda row: (row[0], row[2]))
    return rows


def render(rows):
    lines = []
    add = lines.append
    add("/// @file card_unlock_table")
    add("/// @description 卡片 → 解锁关卡名 的对照表，供背包里未解锁卡片的「解锁方式」提示使用")
    add("///")
    add("/// ⚠️ 本文件由 tools/gen_card_unlock_table.py 生成，请勿手改。")
    add("///    关卡 JSON 的 rewards[*].card_unlock 或世界地图关卡名有变动后，重新运行：")
    add("///        python tools/gen_card_unlock_table.py")
    add("///")
    add("/// 关卡名取自 scripts/maps_init 里世界地图上显示的关卡名；同一张卡在普通/困难/勇士")
    add("/// 多个文件里重复登记时，取世界地图里排在最前的那一关。表里查不到的卡（商店出售、")
    add("/// 初始解锁）由 card_unlock_location() 统一按「商店购买」返回。")
    add("")
    add("/// @function card_unlock_table_get")
    add("/// @description 卡片 id → 关卡名。首次调用时建表，之后复用（不在悬停 / 每帧里重建）")
    add("/// @returns {Struct}")
    add("function card_unlock_table_get() {")
    add("\tif (!variable_global_exists(\"card_unlock_table\")) {")
    add("\t\tglobal.card_unlock_table = {")
    for _rank, _rel, card_id, name in rows:
        add('\t\t\t"%s": "%s",' % (card_id, name))
    add("\t\t};")
    add("\t}")
    add("\treturn global.card_unlock_table;")
    add("}")
    add("")
    add("/// @function card_unlock_location")
    add("/// @description 未解锁卡片的解锁方式：关卡名；不在关卡里解锁的返回「商店购买」")
    add("/// @param {String} _card_id 卡片 id")
    add("/// @returns {String}")
    add("function card_unlock_location(_card_id) {")
    add("\tvar _table = card_unlock_table_get();")
    add("\tif (variable_struct_exists(_table, _card_id)) {")
    add("\t\treturn _table[$ _card_id];")
    add("\t}")
    add("\treturn \"商店购买\";")
    add("}")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description="生成卡片解锁对照表（GML）")
    parser.add_argument("--check", action="store_true", help="只检查生成结果是否与现有文件一致")
    args = parser.parse_args()

    if not os.path.isfile(MAPS_INIT):
        sys.exit("找不到 %s，请在项目根目录运行" % MAPS_INIT)
    if not os.path.isdir(os.path.join(ROOT, "scripts", "card_unlock_table")):
        sys.exit("找不到 scripts/card_unlock_table 资源，先用 gamemaker-project-edit 建好这个脚本")

    rows = collect_unlocks()
    code = render(rows)

    current = ""
    if os.path.isfile(OUT_GML):
        current = io.open(OUT_GML, encoding="utf-8", newline="").read().replace("\r\n", "\n")

    if args.check:
        if current == code:
            print("[ok] card_unlock_table.gml 是最新的（%d 张卡）" % len(rows))
            return 0
        print("[stale] 需要重新生成 card_unlock_table.gml（%d 张卡）" % len(rows))
        return 1

    if current == code:
        print("[ok] 无需更新（%d 张卡）" % len(rows))
        return 0

    with io.open(OUT_GML, "w", encoding="utf-8", newline="\n") as fp:
        fp.write(code)
    print("[done] 已写入 %s（%d 张卡）" % (os.path.relpath(OUT_GML, ROOT), len(rows)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
