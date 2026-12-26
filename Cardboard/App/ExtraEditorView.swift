//
//  ExtraEditorView.swift
//  Cardboard
//

import SwiftUI

struct ExtraEditorView: View {
    @EnvironmentObject var mgr: CardboardManager
    @StateObject private var store = GestaltStore.shared
    @AppStorage("autoRespring") var autoRespring = false

    @State private var loaded = false
    @State private var newKey = ""
    @State private var newValue = ""
    @State private var newValueType = 0 // 0 int, 1 string
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            List {
                if !loaded {
                    ProgressView("Loading MobileGestalt...")
                } else {
                    Section {
                        let keys = (store.cacheExtra.allKeys as? [String] ?? []).sorted()
                        if keys.isEmpty {
                            Text("No CacheExtra keys.").foregroundStyle(.secondary)
                        } else {
                            ForEach(keys, id: \.self) { k in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("\(k)").font(.headline)
                                        Text("\(store.cacheExtra[k] ?? "")").font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button(role: .destructive) {
                                        store.cacheExtra.removeObject(forKey: k)
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                }
                            }
                        }
                    } header: {
                        HeaderLabel("CacheExtra Keys", symbol: "key")
                    }

                    Section {
                        Button("Add Key") { showAdd = true }
                        Button("Apply") { apply() }
                        Button(role: .destructive) {
                            revert()
                        } label: {
                            Text("Revert to Original")
                        }
                    }
                }
            }
            .navigationTitle("Extra Editor")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { load() }
            .alert("Add Key", isPresented: $showAdd) {
                TextField("Key", text: $newKey)
                TextField("Value", text: $newValue)
                Button("Add") { addKey() }
                Button("Cancel", role: .cancel) { newKey = ""; newValue = "" }
            }
        }
    }

    private func load() {
        do {
            let url = MGURL.fsGestaltURL
            if !fm.isWritableFile(atPath: url.path) {
                let res = wq.grantAccess(path: url.deletingLastPathComponent().path)
                if !res.0 { throw "no write access" }
            }
            guard let dict = NSMutableDictionary(contentsOf: url) else { throw "load failed" }
            store.mgCurrentDict = dict
            if dict["CacheExtra"] == nil {
                dict["CacheExtra"] = NSMutableDictionary()
            }
            loaded = true
        } catch {
            print("(extra) load failed: \(error)")
            Alertinator.shared.alert(title: AppMsg.tweakFailedInitHeader, body: AppMsg.tweakFailedInit)
        }
    }

    private func addKey() {
        guard !newKey.isEmpty else { return }
        if let intVal = Int(newValue) {
            store.cacheExtra[newKey] = intVal
        } else {
            store.cacheExtra[newKey] = newValue
        }
        newKey = ""
        newValue = ""
    }

    private func apply() {
        try? fm.createDirectoryIfNeeded(at: AppURL.backups)
        fm.createFile(atPath: AppURL.backups.appendingPathComponent(".applying").path, contents: nil)
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: store.mgCurrentDict, format: .binary, options: 0)
            try data.write(to: MGURL.fsGestaltURL)
            Haptic.shared.play(.soft)
            try? fm.removeItem(at: AppURL.backups.appendingPathComponent(".applying"))
            if autoRespring { respring() } else {
                Alertinator.shared.alert(title: AppMsg.applyHeader, body: AppMsg.applied, actionLabel: "Respring", action: { respring() })
            }
        } catch {
            print("(extra) apply failed: \(error)")
            try? fm.removeItem(at: AppURL.backups.appendingPathComponent(".applying"))
            Alertinator.shared.alert(title: AppMsg.applyFailedHeader, body: AppMsg.applyFailed)
        }
    }

    private func revert() {
        do {
            guard let dict = NSMutableDictionary(contentsOf: MGURL.savedGestaltURL) else { throw "no backup" }
            let data = try PropertyListSerialization.data(fromPropertyList: dict, format: .binary, options: 0)
            try data.write(to: MGURL.fsGestaltURL)
            store.mgCurrentDict = dict
            Alertinator.shared.alert(title: AppMsg.revertHeader, body: AppMsg.respringButMaybeReboot, actionLabel: "Respring", action: { respring() })
        } catch {
            print("(extra) revert failed: \(error)")
            Alertinator.shared.alert(title: AppMsg.revertFailedHeader, body: AppMsg.applyFailed)
        }
    }
}
