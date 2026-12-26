//
//  SnapshotsView.swift
//  Cardboard
//

import SwiftUI

struct SnapshotsView: View {
    @AppStorage("maxSnapshots") private var maxSnapshots = 10
    @State private var snapshots: [String] = []
    @State private var message = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Create Snapshot") { create() }
                    Stepper("Max Snapshots: \(maxSnapshots)", value: $maxSnapshots, in: 1...50)
                } header: {
                    HeaderLabel("Snapshots", symbol: "camera")
                } footer: {
                    Text("Snapshots copy MobileGestalt and GlobalPreferences to a timestamped folder for full restore.")
                }

                Section {
                    if snapshots.isEmpty {
                        Text("No snapshots.").foregroundStyle(.secondary)
                    } else {
                        ForEach(snapshots, id: \.self) { name in
                            HStack {
                                Text(name).font(.caption)
                                Spacer()
                                Button("Restore") { restore(name) }
                                    .buttonStyle(.bordered)
                                Button(role: .destructive) {
                                    delete(name)
                                } label: { Image(systemName: "trash") }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                } header: {
                    HeaderLabel("Saved", symbol: "externaldrive")
                }

                if !message.isEmpty {
                    Section { Text(message).font(.caption).foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Snapshots")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { refresh() }
        }
    }

    private var snapRoot: URL {
        AppURL.backups.appendingPathComponent("Snapshots")
    }

    private func refresh() {
        try? fm.createDirectoryIfNeeded(at: snapRoot)
        let items = (try? fm.contentsOfDirectory(atPath: snapRoot.path)) ?? []
        snapshots = items.sorted().reversed()
    }

    private func create() {
        do {
            try fm.createDirectoryIfNeeded(at: snapRoot)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd_HHmmss"
            let name = formatter.string(from: Date())
            let dir = snapRoot.appendingPathComponent(name)
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
            // MobileGestalt
            if fm.fileExists(atPath: MGURL.fsGestaltURL.path) {
                try fm.copyItem(at: MGURL.fsGestaltURL, to: dir.appendingPathComponent("MobileGestalt.plist"))
            }
            // GlobalPreferences
            if fm.fileExists(atPath: GPURL.prefs.path) {
                try fm.copyItem(at: GPURL.prefs, to: dir.appendingPathComponent("GlobalPreferences.plist"))
            }
            message = "Snapshot \(name) created."
            prune()
            refresh()
        } catch {
            message = "Failed: \(error.localizedDescription)"
        }
    }

    private func restore(_ name: String) {
        do {
            let dir = snapRoot.appendingPathComponent(name)
            let mg = dir.appendingPathComponent("MobileGestalt.plist")
            let gp = dir.appendingPathComponent("GlobalPreferences.plist")
            if fm.fileExists(atPath: mg.path) {
                if fm.fileExists(atPath: MGURL.fsGestaltURL.path) {
                    try fm.removeItem(at: MGURL.fsGestaltURL)
                }
                try fm.copyItem(at: mg, to: MGURL.fsGestaltURL)
            }
            if fm.fileExists(atPath: gp.path) {
                if fm.fileExists(atPath: GPURL.prefs.path) {
                    try fm.removeItem(at: GPURL.prefs)
                }
                try fm.copyItem(at: gp, to: GPURL.prefs)
            }
            message = "Restored \(name). Respring to apply."
        } catch {
            message = "Restore failed: \(error.localizedDescription)"
        }
    }

    private func delete(_ name: String) {
        try? fm.removeItem(at: snapRoot.appendingPathComponent(name))
        refresh()
    }

    private func prune() {
        let items = (try? fm.contentsOfDirectory(atPath: snapRoot.path)) ?? []
        let sorted = items.sorted()
        if sorted.count > maxSnapshots {
            let toRemove = sorted.prefix(sorted.count - maxSnapshots)
            for name in toRemove {
                try? fm.removeItem(at: snapRoot.appendingPathComponent(name))
            }
        }
    }
}
