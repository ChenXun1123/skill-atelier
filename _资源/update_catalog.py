#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Skill Atelier · 更新图鉴（跨平台版）

等价于 _资源/更新图鉴.ps1，给 Mac / Linux 用。需要 Python 3.6+，无第三方依赖。

用法：
    python3 _资源/update_catalog.py

做的事：
  1. 校验 catalog.json 里每个技能的 entry（SKILL.md）是否存在
  2. 重算每个系列的件数
  3. 写回 catalog.json
  4. 把数据注入 index.html 的 /*DATA-START*/ ... /*DATA-END*/
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAT_PATH = os.path.join(ROOT, "catalog.json")
HTML_PATH = os.path.join(ROOT, "index.html")


def main():
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass

    print("  SKILL ATELIER · 更新图鉴")
    print("  " + "-" * 45)

    with open(CAT_PATH, encoding="utf-8") as fh:
        data = json.load(fh)

    skills = data.get("skills", [])
    collections = data.get("collections", [])

    # 1) 校验每条技能声明的 SKILL.md 是否真的存在
    missing = []
    for sk in skills:
        entry = (sk.get("entry") or "").replace("/", os.sep)
        if not entry or not os.path.isfile(os.path.join(ROOT, entry)):
            missing.append(sk.get("id") or sk.get("name") or "?")

    # 2) 重算每个系列的件数
    for col in collections:
        col["count"] = sum(1 for sk in skills if sk.get("collection") == col.get("id"))

    # 3) 写回 catalog.json
    with open(CAT_PATH, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    # 4) 注入 index.html
    payload = "const LIBRARY = " + json.dumps(data, ensure_ascii=False, separators=(",", ":")) + ";"
    with open(HTML_PATH, encoding="utf-8") as fh:
        html = fh.read()

    pattern = re.compile(r"/\*DATA-START\*/(.*?)/\*DATA-END\*/", re.S)
    injected = False
    if pattern.search(html):
        html = pattern.sub(lambda m: "/*DATA-START*/\n" + payload + "\n/*DATA-END*/", html)
        with open(HTML_PATH, "w", encoding="utf-8") as fh:
            fh.write(html)
        injected = True

    # 5) 报告
    print("  技能总数：%d" % len(skills))
    for col in collections:
        print("  %s %s：%d 件" % (col.get("no", ""), col.get("name", ""), col.get("count", 0)))
    print("  已注入 index.html" if injected else "  ! 未找到 /*DATA-START*/ 标记，页面未注入")
    if missing:
        print("  ! 以下条目的 SKILL.md 找不到：")
        for item in missing:
            print("     - " + item)
        return 1

    print("  完成。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
