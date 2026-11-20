// SPDX-FileCopyrightText: Copyright 2026 Mark Hall
// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

struct LauncherView: View {
    /// The window's content size (main.swift).
    static let size = CGSize(width: 920, height: 730)

    @ObservedObject var model: LauncherModel

    private enum Page: Hashable { case general, saves, advanced, controls }
    @State private var page = Page.general

    var body: some View {
        VStack(spacing: 0) {
            // Two pages of two columns each so the whole window fits a 13" MacBook Air (1440 x 900
            // points, Dock shown) without scrolling, even with every optional row showing.
            // Not a TabView: on macOS 26.0.1 switching back to a tab re-inserts its cached view
            // graph and SwiftUI's accessibility nodes loop on a dependency cycle, printing it
            // forever with the window frozen (#47, sampled by the reporter).
            Picker("", selection: $page) {
                Text("常规").tag(Page.general)
                Text("存档与文件夹").tag(Page.saves)
                Text("高级").tag(Page.advanced)
                Text("操作").tag(Page.controls)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            .padding(.top, 10)
            Group {
                switch page {
                case .general: general
                case .saves: SavesView(model: model)
                case .advanced: advanced
                case .controls: ControlsView(model: model)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .disabled(model.running)
            Divider()
            HStack(spacing: 12) {
                Button("模组与作弊…") { ModsWindow.show(launcher: model) }
                Text(model.modsSummary).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                Toggle("每次启动都显示启动器", isOn: $model.config.showLauncher)
                    .disabled(model.running)
                UpdateBadge(updater: model.updater)
                Spacer()
                // (Folders live on their own page: say why Play is off from any page.)
                if page != .saves, !model.running, !model.checkingGame, model.gameProblem != nil || model.config.gameDir == nil {
                    Button("选择游戏文件夹…") { page = .saves }
                        .buttonStyle(.link)
                        .foregroundStyle(.red)
                }
                if let progress = model.benchmark.progress {
                    Text(progress).foregroundStyle(.secondary).lineLimit(1)
                } else if let message = model.exitMessage {
                    Text(message).foregroundStyle(.red).lineLimit(2)
                    if model.crashReport != nil {
                        Button("崩溃报告…") { model.showingCrashReport = true }
                    } else {
                        Button("查看日志", action: model.showLog)
                    }
                }
                if model.running && model.canStop {
                    Text(model.stopping ? "Stopping…" : "Game running")
                        .foregroundStyle(.secondary)
                    Button(action: { model.stop() }) {
                        Label("停止", systemImage: "stop.fill").frame(minWidth: 80)
                    }
                    .controlSize(.large)
                    .disabled(model.stopping)
                    .help("关闭正在运行的游戏。请先在游戏内选择「退出游戏」以确保存档完成。")
                } else {
                    Button("性能测试…") { model.startBenchmark() }
                        .controlSize(.large)
                        .disabled(!model.canPlay)
                        .help(model.benchmarkProblem ?? "Measures how the game runs on this Mac: about 6 minutes, with its own save and settings")
                    if model.otherApp != nil {
                        Button(model.isBetaApp ? "Play Regular Version" : "启动测试版", action: model.playOtherApp)
                            .controlSize(.large)
                            .disabled(model.running)
                            .help(model.isBetaApp ? "Start the regular Bloodborne app's version instead (this window closes)."
                                  : "Start the online play beta (Bloodborne Beta, next to this app) instead; this window closes.")
                    }
                    Button(action: model.play) {
                        Text(model.running ? "运行中…" : model.isBetaApp ? "启动测试版" : "启动").frame(minWidth: 80)
                    }
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
                    .disabled(!model.canPlay)
                }
            }
            .padding()
        }
        .frame(width: LauncherView.size.width, height: LauncherView.size.height)
        .sheet(isPresented: $model.showingCrashReport) {
            if let report = model.crashReport {
                CrashReportView(report: report, model: model)
            }
        }
        // (A second .sheet on the same view would never show: SwiftUI presents one per view.)
        .background {
            Color.clear.sheet(isPresented: Binding(get: { model.updater.showing }, set: { if !$0 { model.updater.dismiss() } })) {
                UpdateView(model: model, updater: model.updater)
            }
        }
        .background {
            Color.clear.sheet(isPresented: Binding(get: { model.benchmark.showingResult }, set: { model.benchmark.showingResult = $0 })) {
                if let result = model.benchmark.result {
                    BenchmarkResultView(result: result, runner: model.benchmark)
                }
            }
        }
    }

    private var general: some View {
        HStack(alignment: .top, spacing: 0) {
            Form {
                Section("显示") {
                    Toggle("超宽或 16:10", isOn: $model.settings.ultrawide)
                    if model.settings.ultrawide {
                        Picker("分辨率", selection: $model.settings.wideOutput) {
                            ForEach(Resolution.ultrawideOutputs, id: \.self) { Text(Resolution.wideLabel($0)).tag($0) }
                        }
                        if let warning = Resolution.ultrawideMemoryWarning(model.settings.wideOutput,
                            memoryBytes: ProcessInfo.processInfo.physicalMemory) {
                            Text(warning).font(.caption).foregroundStyle(.orange)
                        }
                        Text("原生分辨率。沿用游戏自带的界面，不安装任何 UI 文件。")
                            .font(.caption).foregroundStyle(.secondary)
                    } else {
                        Picker("输出分辨率", selection: $model.settings.output) {
                            ForEach(model.outputChoices, id: \.self) { Text($0.description).tag($0) }
                        }
                    }
                    Picker("窗口", selection: $model.settings.fullscreen) {
                        Text("窗口模式").tag(false)
                        Text("全屏").tag(true)
                    }
                    .pickerStyle(.segmented)
                    if model.showsDisplayChoice {
                        Picker("显示", selection: $model.settings.display) {
                            Text("主显示器").tag(String?.none)
                            ForEach(model.displayChoices) { Text($0.name).tag(Optional($0.uuid)) }
                        }
                        Text("游戏在该显示器上以窗口或全屏打开。若未连接，则使用主显示器。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Picker("帧率上限", selection: $model.settings.frameCap) {
                        ForEach(FrameCap.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if model.settings.frameCap.rawValue > 60 {
                        Text("超过 60 帧属于实验性功能：游戏原生按 30 帧设计。120 帧需要 120Hz 显示器。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Picker("游戏时序", selection: $model.settings.gameTiming) {
                        ForEach(GameTiming.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .disabled(!model.settings.frameCap.hasFixedSteps)
                    Text(model.settings.frameCap.hasFixedSteps
                         ? "固定步长：每帧推进相同的时间，与 PS4 一致。若场景撑不住帧率上限，会略微变慢。可变：掉帧时保持原速，但帧间隔不均可能让你穿过移动的电梯和地板。下次启动生效。"
                         : "\(model.settings.frameCap.label) FPS always uses variable timing: there is no fixed-step patch for it. Uneven frames can drop you through moving lifts.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("缩放器") {
                    if model.settings.ultrawide {
                        Text("超宽模式下按所选原生分辨率运行，且关闭缩放。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Picker("缩放器", selection: $model.settings.upscaler) {
                        ForEach(model.upscalerChoices) { Text($0.label).tag($0) }
                    }
                    .disabled(model.settings.ultrawide)
                    if model.settings.upscaler == .metalfx_spatial {
                        Text("空间缩放：GPU 负担更轻，运动时闪烁更明显。")
                            .font(.caption).foregroundStyle(.secondary)
                    } else if model.settings.upscaler == .metalfx {
                        Text("MetalFX 时域缩放：推荐，运动画面更稳定。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Picker("质量", selection: $model.settings.preset) {
                        ForEach(Resolution.presetNames.indices, id: \.self) { Text(Resolution.presetNames[$0]).tag($0) }
                    }
                    .disabled(model.settings.ultrawide || !model.settings.upscaler.usesPreset)
                    LabeledContent("渲染尺寸", value: "\(model.settings.renderSize) → \(model.settings.displayOutput)")
                    if model.settings.upscaler != .off {
                        Toggle("锐化", isOn: $model.settings.sharpen)
                        if model.settings.sharpen {
                            Slider(value: $model.settings.sharpness, in: 0...2) { Text("强度") }
                        }
                    }
                }
            }
            .formStyle(.grouped)
            Form {
                if !model.isBetaApp {
                    onlineBetaInvite
                }
                Section("特效") {
                    ForEach(GameSettings.visualEffects) { effect in
                        Toggle(effect.label, isOn: effectBinding(effect.key))
                    }
                    Toggle("显示帧率", isOn: $model.settings.showFPS)
                }
            }
            .formStyle(.grouped)
        }
    }

    /// The regular app's invitation to the online play beta (Bloodborne Beta.app next to it).
    @ViewBuilder private var onlineBetaInvite: some View {
        Section("联机游玩（测试版）") {
            if model.otherApp != nil {
                Label("Bloodborne 测试版已安装在本应用旁边", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("「启动测试版」运行联机测试版；「启动」仍然运行当前版本。")
                    .font(.caption).foregroundStyle(.secondary)
                Button("退出测试版…") { model.setOnlineBeta(false) }
            } else if model.onlineBeta {
                Text("你已加入测试版，但尚未安装。")
                Button("下载测试版…", action: model.checkForUpdatesNow)
                    .buttonStyle(.borderedProminent)
                Button("退出测试版") { model.setOnlineBeta(false) }
                    .buttonStyle(.link)
            } else {
                Label("联机功能已上线（测试版）", systemImage: "globe")
                    .font(.headline)
                Text("通过社区服务器实现摇铃合作、留言、血迹与亡魂。它会作为第二个应用「Bloodborne 测试版」安装：**当前版本保持原样、照常可玩**，由你选择启动哪一个。每次启动测试版前都会自动备份存档。")
                    .font(.callout)
                Button("加入测试版…") { model.setOnlineBeta(true) }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.running)
            }
        }
    }

    /// The in-game menu's Graphics and Advanced options (gpu/shim/bbport_overlay.cpp), same wording.
    private var advanced: some View {
        let upscaler = model.settings.upscaler
        let temporal = upscaler != .off && upscaler != .taa // FSR and MetalFX use the reactive mask
        return HStack(alignment: .top, spacing: 0) {
            Form {
                Section("详情") {
                    Picker("模型细节", selection: $model.settings.modelDetail) {
                        ForEach(ModelDetail.allCases) { Text($0.label).tag($0) }
                    }
                    Text("角色和物体切换到简化模型的距离。")
                        .font(.caption).foregroundStyle(.secondary)
                    Picker("实时分辨率", selection: $model.settings.liveResolution) {
                        ForEach(LiveResolution.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Text("开：游戏中可直接改输出分辨率和画质，无需重启，但后处理固定 1080p（更慢）。关：全部按所选尺寸渲染。场景分辨率高于 1080p 时总是启用。")
                        .font(.caption).foregroundStyle(.secondary)
                    Toggle("避免白屏（MetalFX）", isOn: $model.settings.metalfxWhiteSceneFix)
                    Text("用于 1080p 以上的 MetalFX 输出。把后处理保持在 1080p 以避免白屏，但可能降低性能。需要重启。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("着色器编译") {
                    Picker("新着色器", selection: $model.settings.shaderCompile) {
                        ForEach(ShaderCompile.allCases) { Text($0.label).tag($0) }
                    }
                    Text("本机从未用过的着色器会在后台编译；见过的着色器在启动时直接加载。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("性能") {
                    Toggle("纹理压缩", isOn: $model.settings.textureCompression)
                    Text("让 GPU 无损压缩游戏纹理和渲染目标，占用更少显存带宽——这是基础款与 Pro 芯片的主要瓶颈，最高可提升 40% 帧率（Max/Ultra 提升较小）。若出现颜色异常或纹理破损请关闭。下次启动生效。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("启动与调试") {
                    Toggle("跳过开场视频", isOn: effectBinding("skip_intro"))
                    Toggle("Metal 性能面板", isOn: $model.settings.metalHUD)
                        .help("Apple Metal 面板：帧率、GPU 耗时与帧节奏，显示在右上角")
                    ForEach(GameSettings.debugEffects) { effect in
                        Toggle(effect.label, isOn: effectBinding(effect.key))
                    }
                    Text("自由相机：按住 × 再按 L3（键盘：空格 + Z）。调试菜单：触摸板左侧 / Tab；需要把 Nexus 模组 #253 里的 DbgFont14h.ccm 和 DbgFont14h.tpf 放进 dvdroot_ps4/font。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            Form {
                Section("缩放器") {
                    if upscaler == .off {
                        Text("请先在「常规」页选择缩放器，才能调整这些选项。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Group {
                        Toggle("子像素抖动", isOn: $model.settings.jitter)
                            .help("每帧偏移不到一个像素，让缩放器随时间累积更多细节。")
                        Toggle("角色运动矢量", isOn: $model.settings.objectMotion)
                            .help("为动态物体提供精确矢量：衣物和武器在运动中更少破碎。")
                    }
                    .disabled(upscaler == .off)
                }
                Section("反应遮罩") {
                    if !temporal {
                        Text(upscaler == .taa ? "TAA doesn't use a reactive mask. Choose FSR or MetalFX to adjust it."
                                              : "Choose FSR or MetalFX on the General tab to adjust these options.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Group {
                        Toggle("启用遮罩", isOn: $model.settings.reactive)
                        Text("标记透明特效（粒子、雾气），减少缩放器对前帧的依赖。特效拖影更少，但其下方会重新出现闪烁。")
                            .font(.caption).foregroundStyle(.secondary)
                        Group {
                            Slider(value: $model.settings.reactiveScale, in: 0...4) { Text("强度") }
                            Slider(value: $model.settings.reactiveThreshold, in: 0...1) { Text("阈值") }
                            Slider(value: $model.settings.reactiveMax, in: 0...1) { Text("最大") }
                        }
                        .disabled(!model.settings.reactive)
                    }
                    .disabled(!temporal)
                }
            }
            .formStyle(.grouped)
        }
    }

    private func effectBinding(_ key: String) -> Binding<Bool> {
        Binding(get: { model.effect(key) }, set: { model.setEffect(key, $0) })
    }
}

struct FolderRow: View {
    let title: String
    let path: String
    let problem: String?
    let choose: () -> Void
    let reset: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Button("选择…", action: choose)
                Button("恢复默认", action: reset)
            }
            Text(path).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                .lineLimit(1).truncationMode(.middle).help(path)
            if let problem {
                Text(problem).font(.caption).foregroundStyle(.red)
            }
        }
    }
}

/// The game stopped with an error: what happened, and a report ready to paste into an issue.
private struct CrashReportView: View {
    let report: CrashReport
    @ObservedObject var model: LauncherModel
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Bloodborne 已停止").font(.title2.bold())
            Text(report.summary)
            Text("请提交报告以便修复：「在 GitHub 上反馈」会打开一个已填好内容的新 issue，并提供一个诊断压缩包（完整日志与 macOS 崩溃报告）供你拖入。在你提交之前不会发送任何内容。你的主目录会显示为 ~；其他路径（如 /Volumes 下的磁盘）按原样显示。")
                .font(.callout).foregroundStyle(.secondary)
            ScrollView {
                Text(report.report)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .background(Color(nsColor: .textBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            HStack(spacing: 8) {
                if model.preparingCrashBundle {
                    ProgressView().controlSize(.small)
                    Text("正在收集 macOS 崩溃报告与日志…").font(.caption).foregroundStyle(.secondary)
                } else if let bundle = model.crashBundle {
                    Image(systemName: "doc.zipper").foregroundStyle(.secondary)
                    Text("诊断包：\(bundle.lastPathComponent)").font(.caption).foregroundStyle(.secondary)
                        .textSelection(.enabled)
                    Button("在访达中显示") { model.showCrashBundle(bundle) }.controlSize(.small)
                }
            }
            HStack {
                Button("在访达中显示日志", action: model.showLog)
                Spacer()
                if copied {
                    Text("已复制").foregroundStyle(.secondary)
                }
                Button("复制报告") {
                    model.copyCrashReport()
                    copied = true
                }
                Button("在 GitHub 上反馈") {
                    model.reportOnGitHub()
                    copied = true
                }
                .disabled(model.preparingCrashBundle) // (a few seconds: the zip goes with the issue)
                Button("关闭") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 760, height: 560)
    }
}
