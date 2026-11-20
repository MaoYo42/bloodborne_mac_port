// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

/// The footer's version, or the newer release when there is one (opens the update window).
struct UpdateBadge: View {
    @ObservedObject var updater: Updater

    var body: some View {
        if let update = updater.available {
            Button("新版本 \(update.version.text) 已发布") { updater.showing = true }
                .buttonStyle(.link)
                .font(.caption)
        } else {
            Text("版本 \(updater.currentText)").font(.caption).foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
    }
}

/// The update window: what is new, and download and install (a sheet on the launcher window).
struct UpdateView: View {
    @ObservedObject var model: LauncherModel
    @ObservedObject var updater: Updater

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content
            Divider()
            Toggle("自动检查更新", isOn: Binding(
                get: { model.config.checkUpdates == true }, set: { model.setUpdatePreference(automatic: $0) }))
            Toggle("包含测试版", isOn: Binding(
                get: { model.config.testBuilds }, set: { model.setUpdatePreference(testBuilds: $0) }))
                .help("同时提供预发布版和测试版：包含较早的修复，可能尚未完善。")
            if model.isBetaApp {
                Text("当前是联机测试版。它只会更新到更新的测试版；旁边的正式版会自行更新。如需停止测试，请在正式版的更新窗口中关闭测试版。")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Toggle("联机测试版（0.7）", isOn: Binding(
                    get: { model.onlineBeta }, set: { model.setOnlineBeta($0) }))
                    .disabled(updater.busy)
                    .help("提供联机测试版，作为第二个应用（Bloodborne 测试版）安装在本应用旁：通过社区服务器实现游戏自带的合作与留言。尚未完成。")
            }
            buttons
        }
        .padding(20)
        .frame(width: 560)
    }

    @ViewBuilder private var content: some View {
        switch updater.status {
        case .idle, .checking:
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text("正在检查更新…")
            }
        case .upToDate:
            Text("已是最新版本").font(.headline)
            Text("Bloodborne \(updater.currentText) 已是最新版本。")
                .foregroundStyle(.secondary)
        case let .failed(message):
            Text("更新").font(.headline)
            Text(message).foregroundStyle(.red).textSelection(.enabled)
        case let .installed(message):
            Text("已安装 Bloodborne 测试版").font(.headline)
            Text(message).foregroundStyle(.secondary).textSelection(.enabled)
        case let .available(update), let .downloading(update, _), let .installing(update):
            let besides = update.isBeta && !updater.isBetaApp
            Text(besides ? "The online play beta is available" : "A new version of Bloodborne is available").font(.headline)
            Text(besides ? "Version \(update.version.text) installs as Bloodborne Beta next to this app; this version (\(updater.currentText)) stays."
                 : "Version \(update.version.text) is available; you have \(updater.currentText).")
                .foregroundStyle(.secondary)
            ScrollView {
                Text(notes(update))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(8)
            }
            .frame(height: 220)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 6))
            if case let .downloading(_, fraction) = updater.status {
                ProgressView("Downloading…", value: fraction)
            } else if case .installing = updater.status {
                ProgressView("Installing…").progressViewStyle(.linear)
            } else if let problem = model.updateInstallProblem {
                Text(problem).font(.caption).foregroundStyle(.secondary)
            } else if model.running {
                Text("请退出游戏后再安装更新。").font(.caption).foregroundStyle(.secondary)
            } else {
                Text(update.isBeta && !updater.isBetaApp
                     ? "Bloodborne Beta is put next to this app; nothing here changes. Your saves and settings stay where they are."
                     : "The app is replaced and opens again; your saves and settings stay where they are.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var buttons: some View {
        HStack {
            if let update = updater.available {
                Button("跳过此版本", action: model.skipUpdate).disabled(updater.busy)
                Button("发布页面") { NSWorkspace.shared.open(update.page) }
                Spacer()
                Button("稍后") { updater.dismiss() }.keyboardShortcut(.cancelAction).disabled(updater.busy)
                if model.updateInstallProblem == nil {
                    Button(update.isBeta && !updater.isBetaApp ? "Install Beta" : "Install Update",
                           action: model.installUpdate)
                        .keyboardShortcut(.defaultAction)
                        .disabled(updater.busy || model.running)
                }
            } else {
                Spacer()
                Button("确定") { updater.dismiss() }.keyboardShortcut(.defaultAction)
            }
        }
    }

    /// The release notes are Markdown: inline styles and links render, the rest stays as written.
    private func notes(_ update: ReleaseUpdate) -> AttributedString {
        let text = update.notes.isEmpty ? update.title : update.notes
        return (try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(text)
    }
}
