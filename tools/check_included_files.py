# -*- coding: utf-8 -*-
"""
检查 datafiles/ 下的文件与 .yyp 的 IncludedFiles 是否一一对应。

为什么需要：
  GameMaker 只会把 **.yyp 里登记过** 的文件打进 data.win。新加一张关卡 JSON 却忘了
  在 IDE 里登记（或手改 .yyp 时漏了），构建照样成功，但游戏里读关卡会直接失败 ——
  这类问题在日志里没有任何痕迹，只能靠构建前比一遍清单。

用法（项目根目录）：
  python tools/check_included_files.py              # 有差异就退出码 1
  python tools/check_included_files.py --warn-only  # 只报告，不改变退出码

对照范围：
  · datafiles/ 下所有文件（忽略 .git 之类隐藏文件与常见的系统垃圾文件）
  · .yyp 的 IncludedFiles 条目（filePath + name，均为项目内相对路径）
"""

import argparse
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(ROOT, "datafiles")

# 这些名字不是资源，忽略掉（Explorer / 杀毒软件会顺手写）
IGNORED_NAMES = {"thumbs.db", "desktop.ini", ".ds_store"}
IGNORED_SUFFIXES = (".tmp", ".bak", ".swp", "~")


def find_yyp():
    candidates = [f for f in os.listdir(ROOT) if f.lower().endswith(".yyp")]
    if not candidates:
        sys.exit("[错误] 项目根目录下找不到 .yyp")
    if len(candidates) > 1:
        # 有多个时取最大的那个（多项目共目录的情况很少）
        candidates.sort(key=lambda f: os.path.getsize(os.path.join(ROOT, f)), reverse=True)
    return os.path.join(ROOT, candidates[0])


def load_yyp(path):
    text = open(path, encoding="utf-8-sig", errors="replace").read()
    # GameMaker 的 .yy/.yyp 是带尾逗号的类 JSON
    text = re.sub(r",(\s*[}\]])", r"\1", text)
    return json.loads(text)


def normalize(path):
    return path.replace("\\", "/").strip("/")


def included_paths(yyp):
    out = {}
    for entry in yyp.get("IncludedFiles", []):
        folder = normalize(entry.get("filePath", ""))
        name = entry.get("name", "")
        out["%s/%s" % (folder, name) if folder else name] = entry
    return out


def disk_paths():
    out = {}
    for base, dirs, files in os.walk(DATA_DIR):
        dirs[:] = [d for d in dirs if not d.startswith(".")]
        for name in files:
            low = name.lower()
            if low in IGNORED_NAMES or low.endswith(IGNORED_SUFFIXES) or name.startswith("."):
                continue
            full = os.path.join(base, name)
            rel = normalize(os.path.relpath(full, ROOT))
            out[rel] = full
    return out


def main():
    ap = argparse.ArgumentParser(description="检查 datafiles 与 .yyp IncludedFiles 是否一致")
    ap.add_argument("--warn-only", action="store_true", help="只报告，不返回失败退出码")
    args = ap.parse_args()

    yyp_path = find_yyp()
    yyp = load_yyp(yyp_path)
    registered = included_paths(yyp)
    on_disk = disk_paths()

    missing = sorted(set(on_disk) - set(registered))      # 磁盘有、yyp 没登记 → 不会进包
    ghost = sorted(set(registered) - set(on_disk))        # yyp 登记了、磁盘没有 → 打包会报错

    print("  项目：%s" % os.path.basename(yyp_path))
    print("  datafiles 文件 %d 个 / IncludedFiles 条目 %d 条" % (len(on_disk), len(registered)))

    if not missing and not ghost:
        print("  一致，无需处理。")
        return 0

    if missing:
        print("  [缺失] 这些文件没有登记到 .yyp 的 IncludedFiles，构建后不会进 data.win：")
        for path in missing[:40]:
            print("    - %s" % path)
        if len(missing) > 40:
            print("    ... 其余 %d 个略" % (len(missing) - 40))

    if ghost:
        print("  [多余] 这些条目在磁盘上找不到对应文件，Igor 打包会报错：")
        for path in ghost[:40]:
            print("    - %s" % path)
        if len(ghost) > 40:
            print("    ... 其余 %d 个略" % (len(ghost) - 40))

    print("  处理办法：在 IDE 里把文件加进「包含的文件」（Include Files），或手工补 .yyp 的 IncludedFiles。")
    return 0 if args.warn_only else 1


if __name__ == "__main__":
    sys.exit(main())
