# -*- coding: utf-8 -*-
"""把敌人精灵的「精确逐帧遮罩」批量改成「手动包围盒 + 矩形遮罩」。

为什么：逐帧精确遮罩（collisionKind 4）每次碰撞都要按帧生成/比对像素遮罩，
是子弹 place_meeting 的主要开销。改成矩形（collisionKind 1）后碰撞退化为 AABB 比较。

口径：
  - 默认用「全帧并集」包围盒（= .yy 里 bboxMode 0 自动模式存的那一套值），
    转换后框形不变、也不会小于美术范围；
  - 加 --mode frame0 改用第 0 帧的不透明包围盒（与 scripts/sprite_trim_get 同口径），
    适合想让判定盒贴紧站姿美术、再手工微调的情况。
  - 已经是手动（bboxMode 2）的精灵保留原包围盒，只改遮罩种类。

用法（在项目根目录）：
  python tools/enemy_mask_to_rect.py            # 只打印计划
  python tools/enemy_mask_to_rect.py --apply    # 写盘
  python tools/enemy_mask_to_rect.py --apply --mode frame0
  python tools/enemy_mask_to_rect.py --apply --objects obj_ufo_mouse   # 只处理指定对象用到的精灵

新增敌人美术后（新导入的精灵默认是精确遮罩）重跑一次即可。
"""

import os
import re
import sys
import argparse

try:
    from PIL import Image
except ImportError:
    sys.exit("需要 Pillow：pip install pillow")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OBJ_DIR = os.path.join(ROOT, "objects")
SPR_DIR = os.path.join(ROOT, "sprites")
ROOT_OBJECT = "obj_enemy_parent"

FIELDS = ("bboxMode", "collisionKind", "bbox_left", "bbox_top", "bbox_right", "bbox_bottom")


def read(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def obj_info(name):
    p = os.path.join(OBJ_DIR, name, name + ".yy")
    if not os.path.exists(p):
        return None
    s = read(p)
    m = re.search(r'"parentObjectId":\s*(null|\{[^}]*\})', s)
    parent = re.search(r'"name":"([^"]+)"', m.group(1)).group(1) if m and m.group(1) != "null" else None
    m = re.search(r'"spriteId":\s*(null|\{[^}]*\})', s)
    sprite = re.search(r'"name":"([^"]+)"', m.group(1)).group(1) if m and m.group(1) != "null" else None
    code = ""
    for f in os.listdir(os.path.join(OBJ_DIR, name)):
        if f.endswith(".gml"):
            code += read(os.path.join(OBJ_DIR, name, f)) + "\n"
    return {"parent": parent, "sprite": sprite,
            "in_code": set(re.findall(r"\bspr_[A-Za-z0-9_]+", code))}


def descendants(root):
    objs = {}
    for d in os.listdir(OBJ_DIR):
        if os.path.isdir(os.path.join(OBJ_DIR, d)):
            i = obj_info(d)
            if i:
                objs[d] = i
    kids = {}
    for n, i in objs.items():
        kids.setdefault(i["parent"], []).append(n)
    out, stack = set(), [root]
    while stack:
        n = stack.pop()
        if n in out:
            continue
        out.add(n)
        stack.extend(kids.get(n, []))
    return objs, out


def frame_pngs(name):
    """按 .yy 的 Keyframes 顺序返回 (第 0 帧路径, 全部帧路径, (宽, 高))。"""
    yy = os.path.join(SPR_DIR, name, name + ".yy")
    if not os.path.exists(yy):
        return None, [], None
    s = read(yy)
    size = (int(re.search(r'"width":(\d+)', s).group(1)), int(re.search(r'"height":(\d+)', s).group(1)))
    i = s.find('"$KeyframeStore<SpriteFrameKeyframe>"')
    if i < 0:
        return None, [], size
    ids = []
    for m in re.finditer(r'"Id":\{"name":"([0-9a-f-]{36})"', s[i:]):
        if m.group(1) not in ids:
            ids.append(m.group(1))
    paths = [os.path.join(SPR_DIR, name, g + ".png") for g in ids]
    paths = [p for p in paths if os.path.exists(p)]
    first = None
    for p in paths:
        if Image.open(p).convert("RGBA").getbbox():
            first = p
            break
    return first, paths, size


def alpha_bbox(png):
    bb = Image.open(png).convert("RGBA").getbbox()
    if not bb:
        return None
    return (bb[0], bb[1], bb[2] - 1, bb[3] - 1)


def get_int(t, k):
    m = re.search(r'"%s":(-?\d+)' % k, t)
    return int(m.group(1)) if m else None


def set_int(t, k, v):
    pat = re.compile(r'"%s":(-?\d+)' % k)
    if len(pat.findall(t)) != 1:
        raise RuntimeError("字段 %s 不是唯一出现" % k)
    return pat.sub('"%s":%d' % (k, v), t, count=1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true", help="真正写盘（默认只打印计划）")
    ap.add_argument("--mode", choices=("union", "frame0"), default="union",
                    help="union=全帧并集（默认，框形不变）；frame0=第 0 帧紧裁")
    ap.add_argument("--objects", nargs="*", default=None, help="只处理这些对象用到的精灵")
    args = ap.parse_args()

    objs, desc = descendants(ROOT_OBJECT)
    if args.objects:
        desc = (desc | set(args.objects)) & set(objs)

    users = {}
    for n, i in objs.items():
        for s in i["in_code"] | ({i["sprite"]} if i["sprite"] else set()):
            users.setdefault(s, set()).add(n)

    changed, kept, warns, skipped = [], [], [], []
    for s in sorted(users):
        if not (users[s] & desc):
            continue
        yy = os.path.join(SPR_DIR, s, s + ".yy")
        if not os.path.exists(yy):
            skipped.append((s, "无 .yy"))
            continue
        t = read(yy)
        kind, mode = get_int(t, "collisionKind"), get_int(t, "bboxMode")
        stored = tuple(get_int(t, k) for k in ("bbox_left", "bbox_top", "bbox_right", "bbox_bottom"))
        is_precise = kind in (0, 4)
        if not is_precise:
            # 已是矩形：只有当盒还是本工具上一轮写进去的「全帧并集」时才换口径。
            # 手工调过的盒、以及刻意设成 1px 的 appear/disappear 空盒，一律不碰。
            degenerate = not (stored[2] - stored[0] >= 2 and stored[3] - stored[1] >= 2)
            if not (kind == 1 and mode == 2 and not degenerate):
                continue

        first, paths, size = frame_pngs(s)
        if not paths or size is None:
            skipped.append((s, "取不到帧"))
            continue
        w, h = size
        uni = None
        for p in paths:
            bb = alpha_bbox(p)
            if bb is None:
                continue
            uni = bb if uni is None else (min(uni[0], bb[0]), min(uni[1], bb[1]),
                                          max(uni[2], bb[2]), max(uni[3], bb[3]))
        f0 = alpha_bbox(first) if first else None
        if uni is None:
            skipped.append((s, "全帧透明"))
            continue
        target = uni if args.mode == "union" else (f0 or uni)

        if mode == 2:
            if stored == tuple(target):
                skipped.append((s, "盒已符合口径"))
                continue
            if stored != tuple(uni):
                # 不是工具写进去的并集值 → 手工盒，保留
                kept.append(s)
                continue
            l, tp, r, b = target
        else:
            if stored != tuple(target):
                warns.append((s, "存的盒 %s ≠ 实算 %s %s" % (stored, args.mode, target)))
            l, tp, r, b = target

        l, r = max(0, min(l, w - 1)), max(0, min(r, w - 1))
        tp, b = max(0, min(tp, h - 1)), max(0, min(b, h - 1))

        t2 = t
        t2 = set_int(t2, "bboxMode", 2)
        t2 = set_int(t2, "collisionKind", 1)
        t2 = set_int(t2, "bbox_left", l)
        t2 = set_int(t2, "bbox_top", tp)
        t2 = set_int(t2, "bbox_right", r)
        t2 = set_int(t2, "bbox_bottom", b)
        if t2 == t:
            skipped.append((s, "无变化"))
            continue
        if args.apply:
            with open(yy, "w", encoding="utf-8", newline="") as f:
                f.write(t2)
        changed.append((s, kind, mode, (l, tp, r, b), len(users[s] - desc)))

    tag = "已写盘" if args.apply else "试运行"
    print("%s：%d 个精灵 %s，保留手动盒 %d，异常 %d，跳过 %d（口径 %s）" % (
        tag, len(changed), "已改" if args.apply else "待改", len(kept), len(warns), len(skipped), args.mode))
    for s, kind, mode, box, shared in changed[:10]:
        print("  %-46s kind %d→1 mode %d→2  盒=%s%s" % (s, kind, mode, box, "  [与其它对象共用]" if shared else ""))
    if len(changed) > 10:
        print("  ... 其余 %d 个" % (len(changed) - 10))
    for s, why in warns:
        print("  ! %s %s" % (s, why))
    for s, why in skipped:
        print("  - 跳过 %s（%s）" % (s, why))
    if not args.apply:
        print("\n加 --apply 才会写盘。")


if __name__ == "__main__":
    main()
