#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import os
BASE=os.path.join(os.path.dirname(os.path.abspath(__file__)), "launcher")

MODEL={
 "Off":"关闭","On":"开","Fixed steps":"固定步长","Variable":"可变","Game default":"游戏默认",
 "MetalFX Spatial":"MetalFX 空间",
 "Wait (no pop-in, stutters)":"等待（无突然加载，会卡顿）",
 "Skip (never stutters, pop-in)":"跳过（不卡顿，会出现突然加载）",
 "Depth of field":"景深","Motion blur":"动态模糊","Chromatic aberration":"色差",
 "Ambient occlusion (SSAO)":"环境光遮蔽（SSAO）",
 "Shadows from dynamic lights":"动态光源阴影",
 "Screen-space reflections (not in the original)":"屏幕空间反射（非原作）",
 "The game's own anti-aliasing":"游戏自带抗锯齿",
 "Skip intro videos":"跳过开场视频",
 "Free camera (Cross + L3)":"自由相机（× + L3）",
 "Debug menu (needs font files)":"调试菜单（需字体文件）",
 "Native AA":"原生 AA","Quality":"质量","Balanced":"平衡","Performance":"性能",
 "Ultra Performance":"极致性能",
 "No mods or cheats":"无模组或作弊",
}
VIEW={
 "Running…":"运行中…","Play Beta":"启动测试版","Play":"启动","Renders":"渲染尺寸",
 "Fixed steps: the game advances the same amount every frame, as on the PS4. If a scene can't hold the cap it slows down a little. Variable: keeps full speed when frames are late, but uneven frames can drop you through moving lifts and floors. Applies at the next start.":
 "固定步长：每帧推进相同的时间，与 PS4 一致。若场景撑不住帧率上限，会略微变慢。可变：掉帧时保持原速，但帧间隔不均可能让你穿过移动的电梯和地板。下次启动生效。",
}

def apply(folder, mapping):
    for f in sorted(os.listdir(folder)):
        if not f.endswith(".swift"): continue
        p=os.path.join(folder,f)
        s=open(p,encoding="utf-8").read(); o=s
        for en,zh in mapping.items():
            s=s.replace('"%s"'%en, '"%s"'%zh)
        if s!=o:
            open(p,"w",encoding="utf-8").write(s); print("  已修改", f)

apply(os.path.join(BASE,"Model"), MODEL)
apply(os.path.join(BASE,"App"), VIEW)
print("完成")
