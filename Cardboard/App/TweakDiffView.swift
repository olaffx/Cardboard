//
//  TweakDiffView.swift
//  Cardboard
//

import SwiftUI

struct TweakDiffView: View {
    @State private var diff: [String] = []

    var body: some View {
        NavigationStack {
            List {
                if diff.isEmpty {
                    Text("No differences (or no backup).").foregroundStyle(.secondary)
                } else {
                    ForEach(diff, id: \.self) { line in
                        Text(line).font(.caption).monospaced()
                    }
                }
            }
            .navigationTitle("Tweak Diff")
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
        do {
            try? fm.createDirectoryIfNeeded(at: MGURL.fsGestaltURL.deletingLastPathComponent())
            guard let current = NSMutableDictionary(contentsOf: MGURL.fsGestaltURL),
                  let saved = NSDictionary(contentsOf: MGURL.savedGestaltURL) else {
                diff = ["Could not load gestalt files."]
                return
            }
            let curExtra = (current["CacheExtra"] as? [String: Any]) ?? [:]
            let savExtra = (saved["CacheExtra"] as? [String: Any]) ?? [:]
            var lines: [String] = []
            let allKeys = Set(curExtra.keys).union(savExtra.keys)
            for key in allKeys.sorted() {
                let c = curExtra[key]
                let s = savExtra[key]
                if c == nil && s != nil {
                    lines.append("- \(key): \(s!)")
                } else if c != nil && s == nil {
                    lines.append("+ \(key): \(c!)")
                } else if "\(c!)" != "\(s!)" {
                    lines.append("~ \(key): \(s!) → \(c!)")
                }
            }
            diff = lines.isEmpty ? ["No differences."] : lines
        }
    }
}
