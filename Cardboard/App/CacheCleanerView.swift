//
//  CacheCleanerView.swift
//  Cardboard
//

import SwiftUI

struct CacheCleanerView: View {
    @State private var apps: [CacheApp] = []
    @State private var isLoading = false
    @State private var selected: CacheApp?

    var body: some View {
        NavigationStack {
            List {
                if isLoading {
                    ProgressView("Scanning containers...")
                } else if apps.isEmpty {
                    Text("No app containers found.").foregroundStyle(.secondary)
                } else {
                    ForEach(apps) { app in
                        Button {
                            selected = app
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(app.bundleID).font(.headline)
                                    Text(app.path).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                }
                                Spacer()
                                Text(app.cacheSize.humanReadable).font(.caption)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Cache Cleaner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Scan") { scan() }
                }
            }
            .onAppear { scan() }
            .sheet(item: $selected) { app in
                CacheAppDetailView(app: app, onCleared: { scan() })
            }
        }
    }

    private func scan() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let root = "/private/var/mobile/Containers/Data/Application"
            var result: [CacheApp] = []
            let dirs = (try? fm.contentsOfDirectory(atPath: root)) ?? []
            for dir in dirs {
                let container = root + "/" + dir
                let metaPath = container + "/.com.apple.mobile_container_manager.metadata.plist"
                let bundleID = (NSDictionary(contentsOfFile: metaPath)?["MCMMetadataIdentifier"] as? String) ?? dir
                let cachesPath = container + "/Library/Caches"
                let tmpPath = container + "/tmp"
                let size = dirSize(cachesPath) + dirSize(tmpPath)
                result.append(CacheApp(id: dir, bundleID: bundleID, path: container, cacheSize: size))
            }
            result.sort { $0.bundleID < $1.bundleID }
            DispatchQueue.main.async {
                apps = result
                isLoading = false
            }
        }
    }

    private func dirSize(_ path: String) -> Int64 {
        guard let enumerator = fm.enumerator(atPath: path) else { return 0 }
        var total: Int64 = 0
        for case let file as String in enumerator {
            let full = path + "/" + file
            if let attrs = try? fm.attributesOfItem(atPath: full),
               let size = attrs[.size] as? Int64 {
                total += size
            }
        }
        return total
    }
}

struct CacheApp: Identifiable {
    let id: String
    let bundleID: String
    let path: String
    let cacheSize: Int64
}

struct CacheAppDetailView: View {
    let app: CacheApp
    var onCleared: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var cleared = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(app.bundleID).font(.headline)
                    Text(app.path).font(.caption2).foregroundStyle(.secondary)
                }
                Section {
                    Text("Cache size: \(app.cacheSize.humanReadable)")
                }
                Section {
                    Button(role: .destructive) {
                        clearCaches()
                    } label: {
                        Label("Clear Caches & tmp", systemImage: "trash")
                    }
                } footer: {
                    Text("Only the contents of Library/Caches and tmp are removed. Documents and other Library data are never touched.")
                }
            }
            .navigationTitle("Clean")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Cleared", isPresented: $cleared) {
                Button("OK") { dismiss() }
            } message: {
                Text("Cache folders emptied.")
            }
        }
    }

    private func clearCaches() {
        let paths = [app.path + "/Library/Caches", app.path + "/tmp"]
        for p in paths {
            guard let items = try? fm.contentsOfDirectory(atPath: p) else { continue }
            for item in items {
                try? fm.removeItem(atPath: p + "/" + item)
            }
        }
        cleared = true
        onCleared()
    }
}

extension Int64 {
    var humanReadable: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: self)
    }
}
