//
//  ConfigExportView.swift
//  Cardboard
//

import SwiftUI
import UniformTypeIdentifiers

struct ConfigExportView: View {
    @State private var message = ""
    @State private var showImporter = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button("Export Config") { export() }
                } header: {
                    HeaderLabel("Export", symbol: "square.and.arrow.up")
                } footer: {
                    Text("Copies MobileGestalt and GlobalPreferences to a timestamped folder in Documents for backup/sharing.")
                }

                Section {
                    Button("Import Config") { showImporter = true }
                } header: {
                    HeaderLabel("Import", symbol: "square.and.arrow.down")
                } footer: {
                    Text("Restores from a previously exported folder.")
                }

                if !message.isEmpty {
                    Section { Text(message).font(.caption).foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Export / Import")
            .navigationBarTitleDisplayMode(.inline)
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.folder]) { result in
                handleImport(result)
            }
        }
    }

    private var exportRoot: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("CardboardExports")
    }

    private func export() {
        do {
            try fm.createDirectoryIfNeeded(at: exportRoot)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd_HHmmss"
            let name = formatter.string(from: Date())
            let dir = exportRoot.appendingPathComponent(name)
            try fm.createDirectory(at: dir, withIntermediateDirectories: true)
            if fm.fileExists(atPath: MGURL.fsGestaltURL.path) {
                try fm.copyItem(at: MGURL.fsGestaltURL, to: dir.appendingPathComponent("MobileGestalt.plist"))
            }
            if fm.fileExists(atPath: GPURL.prefs.path) {
                try fm.copyItem(at: GPURL.prefs, to: dir.appendingPathComponent("GlobalPreferences.plist"))
            }
            message = "Exported to Documents/CardboardExports/\(name)."
        } catch {
            message = "Export failed: \(error.localizedDescription)"
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            do {
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let mg = url.appendingPathComponent("MobileGestalt.plist")
                let gp = url.appendingPathComponent("GlobalPreferences.plist")
                if fm.fileExists(atPath: mg.path) {
                    if fm.fileExists(atPath: MGURL.fsGestaltURL.path) { try fm.removeItem(at: MGURL.fsGestaltURL) }
                    try fm.copyItem(at: mg, to: MGURL.fsGestaltURL)
                }
                if fm.fileExists(atPath: gp.path) {
                    if fm.fileExists(atPath: GPURL.prefs.path) { try fm.removeItem(at: GPURL.prefs) }
                    try fm.copyItem(at: gp, to: GPURL.prefs)
                }
                message = "Imported. Respring to apply."
            } catch {
                message = "Import failed: \(error.localizedDescription)"
            }
        case .failure(let e):
            message = "Import failed: \(e.localizedDescription)"
        }
    }
}
