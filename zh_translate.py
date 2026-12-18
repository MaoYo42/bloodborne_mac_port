#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""把 Wooloomooloo2 启动器的界面文本替换为简体中文（原地修改 launcher/App/*.swift）"""
import os, sys, io

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "launcher", "App")

T = {
# --- 通用 ---
"Close": "关闭",
"Cancel": "取消",
"OK": "确定",
"Done": "完成",
"Clear": "清除",
"Clear Slot": "清除按键",
"Copied": "已复制",
"Copy Report": "复制报告",
"Show in Finder": "在访达中显示",
"Show Log in Finder": "在访达中显示日志",
"Show Log": "查看日志",
"Detail": "详情",
"Conflicts": "冲突",
"Performance": "性能",
"Quality": "质量",
"Maximum": "最大",
"Scale": "强度",
"Strength": "强度",
"Threshold": "阈值",
"Enable mask": "启用遮罩",
"New shaders": "新着色器",
# --- 标签页 / 分区 ---
"General": "常规",
"Saves & Folders": "存档与文件夹",
"Advanced": "高级",
"Controls": "操作",
"Mods & Cheats…": "模组与作弊…",
"Mods": "模组",
"Cheats & Tweaks": "作弊与调整",
"Patch Files": "补丁文件",
"Folders": "文件夹",
"Display": "显示",
"Effects": "特效",
"Window": "窗口",
"Windowed": "窗口模式",
"Full screen": "全屏",
"Resolution": "分辨率",
"Output resolution": "输出分辨率",
"Upscaler": "缩放器",
"Frame rate cap": "帧率上限",
"Game timing": "游戏时序",
"Sharpening": "锐化",
"Show FPS": "显示帧率",
"Model detail": "模型细节",
"Texture compression": "纹理压缩",
"Shader compilation": "着色器编译",
"Live resolution changes": "实时分辨率",
"Skip intro videos": "跳过开场视频",
"Startup and debugging": "启动与调试",
"Metal Performance HUD": "Metal 性能面板",
"Online play (beta)": "联机游玩（测试版）",
"Online play beta (0.7)": "联机测试版（0.7）",
"Bloodborne stopped": "Bloodborne 已停止",
# --- 主界面 ---
"Show launcher every time": "每次启动都显示启动器",
"Choose the game folder…": "选择游戏文件夹…",
"Choose…": "选择…",
"Crash Report…": "崩溃报告…",
"Benchmark…": "性能测试…",
"Stop": "停止",
"Mods & Cheats…": "模组与作弊…",
"Ultrawide or 16:10": "超宽或 16:10",
"Native resolution. Uses your existing game UI; no UI files are installed.": "原生分辨率。沿用游戏自带的界面，不安装任何 UI 文件。",
"Main display": "主显示器",
"The game opens on this display, in a window or full screen. If it isn't connected, the main display is used.": "游戏在该显示器上以窗口或全屏打开。若未连接，则使用主显示器。",
"Above 60 FPS is experimental: the game was made for 30. 120 needs a 120 Hz display.": "超过 60 帧属于实验性功能：游戏原生按 30 帧设计。120 帧需要 120Hz 显示器。",
"Ultrawide runs at the selected native resolution, with upscaling off.": "超宽模式下按所选原生分辨率运行，且关闭缩放。",
"Spatial: lighter on the GPU, shimmers more in motion.": "空间缩放：GPU 负担更轻，运动时闪烁更明显。",
"MetalFX temporal: recommended for a steadier image in motion.": "MetalFX 时域缩放：推荐，运动画面更稳定。",
"Apple's Metal HUD: FPS, GPU time and frame pacing, top right": "Apple Metal 面板：帧率、GPU 耗时与帧节奏，显示在右上角",
"Close the running game. Use the game's Exit Game menu first to finish saving.": "关闭正在运行的游戏。请先在游戏内选择「退出游戏」以确保存档完成。",
"Choose an upscaler on the General tab to adjust these options.": "请先在「常规」页选择缩放器，才能调整这些选项。",
"Offsets each frame by a fraction of a pixel so the upscaler gathers more detail over time.": "每帧偏移不到一个像素，让缩放器随时间累积更多细节。",
"Subpixel jitter": "子像素抖动",
"Character motion vectors": "角色运动矢量",
"Precise vectors for animated objects: clothing and weapons break up less in motion.": "为动态物体提供精确矢量：衣物和武器在运动中更少破碎。",
"Marks transparent effects (particles, haze) so the upscaler relies less on previous frames. Less trailing behind effects, but shimmering returns beneath them.": "标记透明特效（粒子、雾气），减少缩放器对前帧的依赖。特效拖影更少，但其下方会重新出现闪烁。",
"Reactive mask": "反应遮罩",
"Distance at which characters and objects switch to simpler models.": "角色和物体切换到简化模型的距离。",
"Lets the GPU compress the game's textures and render targets without any loss of quality. They take less memory bandwidth, which is the main limit on base and Pro chips: up to 40% more FPS there, less on Max and Ultra chips. Turn it off if you see wrong colours or broken textures. Applies at the next start.": "让 GPU 无损压缩游戏纹理和渲染目标，占用更少显存带宽——这是基础款与 Pro 芯片的主要瓶颈，最高可提升 40% 帧率（Max/Ultra 提升较小）。若出现颜色异常或纹理破损请关闭。下次启动生效。",
"Shaders the game hasn't used on this Mac before compile in the background. Shaders seen before load at start either way.": "本机从未用过的着色器会在后台编译；见过的着色器在启动时直接加载。",
"On: output resolution and quality change in the game without a restart, but post-processing stays at 1080p (slower). Off: everything renders at the chosen size. Scene resolutions above 1080p always use it.": "开：游戏中可直接改输出分辨率和画质，无需重启，但后处理固定 1080p（更慢）。关：全部按所选尺寸渲染。场景分辨率高于 1080p 时总是启用。",
"For MetalFX output above 1080p. Keeps post-processing at 1080p to avoid white scenes, but can reduce performance. Requires a restart.": "用于 1080p 以上的 MetalFX 输出。把后处理保持在 1080p 以避免白屏，但可能降低性能。需要重启。",
"Avoid white scenes (MetalFX)": "避免白屏（MetalFX）",
# --- 联机 ---
"Bloodborne Beta is installed": "已安装 Bloodborne 测试版",
"Bloodborne Beta is installed next to this app": "Bloodborne 测试版已安装在本应用旁边",
"Play Beta (below) starts the online beta; Play starts this version, as before.": "「启动测试版」运行联机测试版；「启动」仍然运行当前版本。",
"Co-op with the bells, messages, bloodstains and ghosts through a community server. It installs as a second app, Bloodborne Beta: **this version stays as it is and stays playable**, and you choose which one to start. Your saves are backed up before every beta launch.": "通过社区服务器实现摇铃合作、留言、血迹与亡魂。它会作为第二个应用「Bloodborne 测试版」安装：**当前版本保持原样、照常可玩**，由你选择启动哪一个。每次启动测试版前都会自动备份存档。",
"Online play is here, as a beta": "联机功能已上线（测试版）",
"Join the Beta…": "加入测试版…",
"Download the Beta…": "下载测试版…",
"Leave the Beta": "退出测试版",
"Leave the Beta…": "退出测试版…",
"You joined the beta, but it isn't installed yet.": "你已加入测试版，但尚未安装。",
"Offer the online play beta, installed as a second app (Bloodborne Beta) next to this one: the game's own co-op and messages through a community server. Unfinished.": "提供联机测试版，作为第二个应用（Bloodborne 测试版）安装在本应用旁：通过社区服务器实现游戏自带的合作与留言。尚未完成。",
"This is the online play beta. It updates to newer betas only; the regular Bloodborne app next to it updates itself. To stop testing, turn the beta off in the regular app's update window.": "当前是联机测试版。它只会更新到更新的测试版；旁边的正式版会自行更新。如需停止测试，请在正式版的更新窗口中关闭测试版。",
# --- 操作 ---
"Mouse": "鼠标",
"Mouse camera": "鼠标控制视角",
"Click in the game window to turn the camera with the mouse; \\u{2318} gives the cursor back. Controllers always work.": "在游戏窗口中点击即可用鼠标转动视角；\\u{2318} 可找回光标。手柄始终可用。",
"Invert vertical": "反转垂直方向",
"Turning still too slow? Raise Camera speed in the game's own options too. Mouse buttons and the wheel reach the game while it holds the cursor. The in-game menu (\\u{2318},) has these sliders too, live.": "还是觉得太慢？可在游戏自带设置里同时调高「镜头速度」。游戏锁定光标时，鼠标按键和滚轮依然可用。游戏内菜单（\\u{2318},）也有同样的滑块，且实时生效。",
"Keyboard": "键盘",
"Camera keys are the d-pad with the mouse camera": "开启鼠标控制视角后，镜头键等同于十字键",
"While the mouse turns the camera, the camera keys (the arrow keys by default) scroll menus and switch weapons and items instead.": "鼠标控制视角时，镜头键（默认方向键）改为滚动菜单、切换武器与道具。",
"Controller": "手柄",
"L3 + R3 opens the in-game menu": "L3 + R3 打开游戏内菜单",
"Pressing both sticks in opens the settings menu during play. Turn it off if you press them by accident; \\u{2318}, still opens it.": "游戏中同时按下两个摇杆可打开设置菜单。若容易误触可关闭；\\u{2318}, 仍可打开。",
"Controller Buttons…": "手柄按键…",
"Controller Buttons": "手柄按键",
"Choose what each controller button does in the game.": "设置游戏中每个手柄按键的功能。",
"A key can do several things; \\u{2318} is kept for Mac shortcuts.": "一个按键可以承担多个功能；\\u{2318} 保留给 Mac 快捷键。",
"Reset to Defaults": "恢复默认",
"Reset to Default": "恢复默认",
"Also used by: ": "同时用于：",
"Press a key, click a mouse button or turn the wheel here": "在此按下按键、点击鼠标或转动滚轮",
"Now: \\(KeyLabel.text(current))": "当前：\\(KeyLabel.text(current))",
"\\(action.group): \\(action.label)": "\\(action.group)：\\(action.label)",
# --- 模组 ---
"Mods are merged when the game starts, without changing the game files. Mods lower in the list load later and win when two replace the same file. Drag to reorder.": "模组在游戏启动时合并，不会修改游戏文件。列表中越靠下的模组加载越晚，两个模组替换同一文件时以靠下的为准。可拖动排序。",
"No mods yet. Add a mod's folder or .zip, or put mod folders in the mods folder.": "还没有模组。可添加模组文件夹或 .zip，或把模组文件夹放进模组目录。",
"Add Mod…": "添加模组…",
"Remove…": "移除…",
"Load earlier": "提前加载",
"Load later (wins conflicts)": "延后加载（冲突时优先）",
"Open Mods Folder": "打开模组文件夹",
"The game is running: these apply at the next start, change them once it has ended.": "游戏正在运行：这些设置在下次启动时生效，请等游戏结束后再修改。",
"Cheats change the game's code. Your save is backed up before the first launch with a new set of mods or cheats.": "作弊会修改游戏代码。首次使用新的模组或作弊组合启动前，会自动备份存档。",
"Applies at the next start. Options that can't be combined turn each other off.": "下次启动生效。互斥的选项会互相关闭。",
"Patches from other sources' patch files, applied at the next start. Only patches for app version 01.09 (the version this port runs) are listed.": "来自其他来源补丁文件的补丁，下次启动生效。只列出适用于 01.09 版本（本移植所用版本）的补丁。",
"No patch files": "没有补丁文件",
"Put shadPS4 or GoldHEN patch files (.xml) for Bloodborne, app version 01.09, in the patches folder: their patches show up here to turn on or off. The port's own patches (graphics, frame rate and the cheats) are built in.": "把适用于 Bloodborne 01.09 的 shadPS4 或 GoldHEN 补丁文件（.xml）放进补丁文件夹，其中的补丁会显示在这里供你开关。本移植自带的补丁（画质、帧率与作弊）已内置。",
"Open Patches Folder": "打开补丁文件夹",
"Free camera: hold Cross and press L3 (keyboard: Space + Z). Debug menu: left touchpad / Tab; needs DbgFont14h.ccm and DbgFont14h.tpf in dvdroot_ps4/font from Nexus mod #253.": "自由相机：按住 × 再按 L3（键盘：空格 + Z）。调试菜单：触摸板左侧 / Tab；需要把 Nexus 模组 #253 里的 DbgFont14h.ccm 和 DbgFont14h.tpf 放进 dvdroot_ps4/font。",
# --- 存档 ---
"Beta saves": "测试版存档",
"Beta uses its own copy of the saves": "测试版使用独立的存档副本",
"Save backups": "存档备份",
"Delete…": "删除…",
"Restore…": "恢复…",
"Made automatically before every beta launch, the first launch of a new version and the first with new mods or cheats (the newest \\(SaveBackup.keep) of those stay), or with Back Up Now (kept until you delete them).": "在每次启动测试版、首次启动新版本、首次使用新模组或作弊时自动创建（保留最新 \\(SaveBackup.keep) 份），也可用「立即备份」手动创建（保留到你删除为止）。",
# --- 更新 ---
"Check for updates automatically": "自动检查更新",
"Include test builds": "包含测试版",
"Also offer pre-releases and test builds: early fixes that may not be finished.": "同时提供预发布版和测试版：包含较早的修复，可能尚未完善。",
"Checking for updates…": "正在检查更新…",
"You're up to date": "已是最新版本",
"Bloodborne \\(updater.currentText) is the newest version available.": "Bloodborne \\(updater.currentText) 已是最新版本。",
"Version \\(update.version.text) is available": "新版本 \\(update.version.text) 已发布",
"Version \\(updater.currentText)": "版本 \\(updater.currentText)",
"Update": "更新",
"Quit the game to install the update.": "请退出游戏后再安装更新。",
"Skip This Version": "跳过此版本",
"Release Page": "发布页面",
"Later": "稍后",
# --- 崩溃报告 / 基准 ---
"Collecting macOS's crash reports and the log…": "正在收集 macOS 崩溃报告与日志…",
"Diagnostics: \\(bundle.lastPathComponent)": "诊断包：\\(bundle.lastPathComponent)",
"Please report it so it can be fixed: Report on GitHub opens a new issue with this report filled in, and shows a diagnostics zip (the full log and macOS's crash reports) to drag onto it. Nothing is sent until you submit the issue. Your home folder is shown as ~; other paths (a drive under /Volumes) appear as they are.": "请提交报告以便修复：「在 GitHub 上反馈」会打开一个已填好内容的新 issue，并提供一个诊断压缩包（完整日志与 macOS 崩溃报告）供你拖入。在你提交之前不会发送任何内容。你的主目录会显示为 ~；其他路径（如 /Volumes 下的磁盘）按原样显示。",
"Report on GitHub": "在 GitHub 上反馈",
"A pass did not finish; the report shows what was measured. The game's logs are in the results folder.": "有一轮测试未完成；报告只显示已测到的数据。游戏日志在结果文件夹里。",
}

def main():
    total = 0
    missing = []
    for f in sorted(os.listdir(D)):
        if not f.endswith(".swift"):
            continue
        p = os.path.join(D, f)
        src = open(p, encoding="utf-8").read()
        orig = src
        for en, zh in T.items():
            needle = '"%s"' % en
            repl = '"%s"' % zh
            if needle in src:
                src = src.replace(needle, repl)
                total += src.count(repl) if False else 0
        if src != orig:
            open(p, "w", encoding="utf-8").write(src)
            print("  已修改", f)
    print("完成")

if __name__ == "__main__":
    main()
