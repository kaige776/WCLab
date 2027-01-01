// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 huamidev
import SwiftUI

private enum BackupAlert: Identifiable {
    case restore(BackupItem)
    case deleteAll
    case delete(BackupItem)

    var id: String {
        switch self {
        case .restore(let item): return "restore-\(item.name)"
        case .deleteAll: return "deleteAll"
        case .delete(let item): return "delete-\(item.name)"
        }
    }
}

struct BackupsView: View {
    @EnvironmentObject private var store: WCLabStore
    @State private var alert: BackupAlert?

    var body: some View {
        List {
            Section {
                Button {
                    store.createManualBackup()
                } label: {
                    Label("Create Backup", systemImage: "plus.circle.fill")
                }
                .disabled(!store.sandboxReady)
            } footer: {
                Text("A backup is created automatically before each change to the experiment cache. The latest 15 are kept.")
            }

            if store.backups.isEmpty {
                EmptyStatePlaceholder(
                    "No Backups",
                    systemImage: "externaldrive.badge.timemachine",
                    description: Text("The original files are backed up automatically before writing to the experiment cache.")
                )
            }

            ForEach(store.backups) { item in
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "archivebox")
                                .foregroundStyle(.tint)
                            Text(item.name)
                                .font(.system(.subheadline, design: .monospaced))
                                .fontWeight(.medium)
                            Spacer()
                        }
                        Text([item.accountLabel.map { String(localized: "Account \($0)") }, String(localized: "\(item.fileCount) files"), item.sizeText]
                                .compactMap { $0 }.joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Button("Restore This Backup") {
                                alert = .restore(item)
                            }
                            .disabled(!store.sandboxReady)
                            Spacer()
                        }
                        .font(.subheadline)
                        .buttonStyle(.borderless)
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 4)
                }
                .swipeActions(allowsFullSwipe: false) {
                    Button("Delete") { alert = .delete(item) }
                        .tint(.red)
                }
            }
        }
        .navigationTitle("Backups")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Clear", role: .destructive) { alert = .deleteAll }
                    .tint(.red)
                    .disabled(store.backups.isEmpty)
            }
        }
        .disabled(store.isBusy)
        .refreshable { store.refreshBackups() }
        .alert("Backups", isPresented: Binding(
            get: { alert != nil },
            set: { if !$0 { alert = nil } }
        )) {
            Button("Cancel", role: .cancel) { alert = nil }
            switch alert {
            case .restore(let item):
                Button("Restore", role: .destructive) {
                    store.restoreBackup(item)
                    alert = nil
                }
            case .deleteAll:
                Button("Clear", role: .destructive) {
                    store.deleteAllBackups()
                    alert = nil
                }
            case .delete(let item):
                Button("Delete", role: .destructive) {
                    store.deleteBackup(item)
                    alert = nil
                }
            case nil:
                EmptyView()
            }
        } message: {
            switch alert {
            case .restore(let item):
                Text(item.accountLabel.map { String(localized: "The cache files in this backup will be written back to the WeChat mmexpt directory of account \($0). Make sure WeChat is fully closed.") }
                     ?? String(localized: "The cache files in this backup will be written back to the WeChat mmexpt directory. Make sure WeChat is fully closed."))
            case .deleteAll:
                Text("This deletes \(store.backups.count) local backups. The WeChat cache isn't changed.")
            case .delete:
                Text("Only the local backup files are removed. The WeChat cache isn't changed.")
            case nil:
                EmptyView()
            }
        }
    }
}
