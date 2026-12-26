//
//  AppListerView.swift
//  Cardboard
//

import SwiftUI

struct AppListerView: View {
    @State private var apps: [String] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(apps, id: \.self) { bid in
                    Text(bid).font(.caption)
                }
            }
            .navigationTitle("Installed Apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Scan") { scan() }
                }
            }
            .onAppear { scan() }
        }
    }

    private func scan() {
        let ws = LSApplicationWorkspace.default()
        // allApplications is not in our minimal interface; use installedApplications via KVC-ish not available.
        // Fallback: enumerate /var/containers/Bundle/Application for .app bundles.
        var result: [String] = []
        let root = "/private/var/containers/Bundle/Application"
        if let dirs = try? fm.contentsOfDirectory(atPath: root) {
            for dir in dirs {
                let full = root + "/" + dir
                if let sub = try? fm.contentsOfDirectory(atPath: full) {
                    for item in sub where item.hasSuffix(".app") {
                        result.append(item.replacingOccurrences(of: ".app", with: ""))
                    }
                }
            }
        }
        apps = result.sorted()
    }
}
