#!/usr/bin/env python3
"""Custom avatar for 键盘皮肤替换 (liquid-glass cat keyboard on emerald gradient, chosen by Lp).

assets/keyboard.png is the master artwork: the same image is the store
icon, the Settings entry icon and the settings panel header avatar.
This script only derives the PreferenceLoader icon sizes from it.
"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
master = Image.open(os.path.join(ROOT, "assets", "keyboard.png")).convert("RGBA")
res = os.path.join(ROOT, "KeyboardSkinReplacePreferences", "Resources")
os.makedirs(res, exist_ok=True)
for name, size in [("icon.png", 29), ("icon@2x.png", 58), ("icon@3x.png", 87)]:
    master.resize((size, size), Image.LANCZOS).save(os.path.join(res, name))
print("icon written")
