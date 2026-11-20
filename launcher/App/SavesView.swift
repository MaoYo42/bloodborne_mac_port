// SPDX-FileCopyrightText: Copyright 2026 Mark Hall
// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

/// The Saves & Folders page: where the game, saves and backups are, and the save backups
/// (launcher/Model/SaveBackup.swift): made automatically before beta launches, new versions and
/// new mods or cheats, or with Back Up Now; restore, show, delete.
struct SavesView: View {
    @ObservedObject var model: LauncherModel
    @State private var selection: SaveBackupEntry.ID?

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Form {
                Section("文件夹") {
                    FolderRow(title: "Game folder", path: model.config.gameDir?.path ?? "Not chosen",
                              problem: model.checkingGame ? nil : model.gameProblem,
                              choose: model.chooseGameFolder, reset: model.resetGameFolder)
                    FolderRow(title: "Save folder", path: model.saveDir.path, problem: model.saveProblem,
                              choose: model.chooseSaveFolder, reset: model.resetSaveFolder)
                    FolderRow(title: "Backup folder", path: model.backupDir.path, problem: model.backupProblem,
                              choose: model.chooseBackupFolder, reset: model.resetBackupFolder)
                }
                if model.isBetaApp {
                    Section("测试版存档") {
                        Toggle("测试版使用独立的存档副本", isOn: Binding(
                            get: { model.betaOwnSaves }, set: { model.setBetaOwnSaves($0) }))
                        Text(model.betaOwnSaves
                             ? "The beta plays its own copy: progress here (co-op too) doesn't reach the regular version, and the beta can't harm its saves."
                             : "Shared with the regular version: progress carries over both ways. Your saves are backed up before every beta launch.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .formStyle(.grouped)
            Form {
                Section("存档备份") {
                    HStack {
                        Button(model.backingUp ? "Backing Up…" : "Back Up Now", action: model.backUpNow)
                            .disabled(model.backingUp)
                        if model.backingUp { ProgressView().controlSize(.small) }
                        Spacer()
                        Button("在访达中显示") {
                            if let entry = selected { NSWorkspace.shared.activateFileViewerSelecting([entry.folder]) }
                            else { NSWorkspace.shared.open(model.backupDir) }
                        }
                    }
                    if let message = model.backupMessage {
                        Text(message).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
                    }
                    Table(model.saveBackups, selection: $selection) {
                        TableColumn("Date") { Text($0.date.map { $0.formatted(date: .abbreviated, time: .omitted) } ?? $0.name) }
                            .width(min: 100, ideal: 110)
                        TableColumn("Time") { Text($0.date.map { $0.formatted(date: .omitted, time: .standard) } ?? "") }
                            .width(min: 90, ideal: 100)
                        // (Room for long versions: 0.7.0-beta12, 0.5.16-4-g0b26f7e.)
                        TableColumn("Version") { Text($0.info?.version ?? "").help($0.reason.label) }
                            .width(min: 140, ideal: 180)
                    }
                    .frame(minHeight: 220)
                    HStack {
                        Button("删除…") { if let entry = selected { model.deleteBackup(entry) } }
                            .disabled(selected == nil)
                        Spacer()
                        Button("恢复…") { if let entry = selected { model.restoreBackup(entry) } }
                            .disabled(selected == nil)
                    }
                    Text("在每次启动测试版、首次启动新版本、首次使用新模组或作弊时自动创建（保留最新 \(SaveBackup.keep) 份），也可用「立即备份」手动创建（保留到你删除为止）。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
        }
        .onAppear(perform: model.refreshBackups)
    }

    private var selected: SaveBackupEntry? { model.saveBackups.first { $0.id == selection } }
}
