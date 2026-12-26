//
//  DiagnosticsView.swift
//  Cardboard
//

import SwiftUI
import UIKit

struct DiagnosticsView: View {
    @EnvironmentObject var mgr: CardboardManager
    @State private var showShare = false
    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    diagRow("App", "\(AppInfo.appName) \(AppInfo.appVersion) (\(AppInfo.appBuild))")
                    diagRow("Device", UIDevice.current.name)
                    diagRow("System", UIDevice.current.systemVersion)
                    diagRow("Model", UIDevice.current.model)
                } header: {
                    HeaderLabel("Device", symbol: "iphone")
                }

                Section {
                    diagRow("worse_query", wqSupported() ? "Available" : "Unavailable")
                    diagRow("Library tweaks", librarySupported() ? "Available" : "Unavailable")
                    diagRow("PosterBoard container", pbContainerHashStatus)
                    diagRow("MobileGestalt container", mpContainerHashStatus)
                } header: {
                    HeaderLabel("Exploits", symbol: "lock.shield")
                }

                Section {
                    Button("Export Diagnostics") {
                        exportDiagnostics()
                    }
                    Button("Copy Log to Clipboard") {
                        UIPasteboard.general.string = mgr.logOutput
                    }
                } header: {
                    HeaderLabel("Actions", symbol: "square.and.arrow.up")
                }
            }
            .navigationTitle("Diagnostics")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showShare) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }

    private var pbContainerHashStatus: String {
        let h = UserDefaults.standard.string(forKey: "pbContainerHash") ?? ""
        return h.isEmpty ? "Not detected" : "Detected"
    }
    private var mpContainerHashStatus: String {
        let h = UserDefaults.standard.string(forKey: "mpContainerHash") ?? ""
        return h.isEmpty ? "Not detected" : "Detected"
    }

    private func diagRow(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
            Spacer()
            Text(value).foregroundStyle(.secondary).font(.caption)
        }
    }

    private func exportDiagnostics() {
        do {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM-dd-yyyy-HHmmss"
            let date = formatter.string(from: Date())
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Cardboard-Diagnostics-\(date)").appendingPathExtension("txt")
            var text = "Cardboard Diagnostics\n"
            text += "App: \(AppInfo.appName) \(AppInfo.appVersion) (\(AppInfo.appBuild))\n"
            text += "Device: \(UIDevice.current.name) (\(UIDevice.current.model))\n"
            text += "System: \(UIDevice.current.systemVersion)\n"
            text += "worse_query: \(wqSupported())\n"
            text += "Library: \(librarySupported())\n\n"
            text += "---- LOG ----\n\(mgr.logOutput)\n"
            try text.write(to: url, atomically: true, encoding: .utf8)
            exportURL = url
            showShare = true
        } catch {
            print("(diag) failed: \(error)")
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
