//
//  CrashReportsView.swift
//  Cardboard
//

import SwiftUI

struct CrashReportsView: View {
    @State private var files: [String] = []
    @State private var selectedText = ""
    @State private var showDetail = false

    let roots = [
        "/private/var/mobile/Library/Logs/CrashReporter",
        "/private/var/mobile/Library/Logs/DiagnosticReports",
    ]

    var body: some View {
        NavigationStack {
            List {
                if files.isEmpty {
                    Text("No crash/jetsam reports found.").foregroundStyle(.secondary)
                } else {
                    ForEach(files, id: \.self) { f in
                        Button(f) {
                            selectedText = (try? String(contentsOfFile: f, encoding: .utf8)) ?? ""
                            showDetail = true
                        }
                        .font(.caption)
                    }
                }
            }
            .navigationTitle("Crash Reports")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Scan") { scan() }
                }
            }
            .onAppear { scan() }
            .sheet(isPresented: $showDetail) {
                NavigationStack {
                    ScrollView {
                        Text(selectedText).font(.system(.caption, design: .monospaced)).padding()
                    }
                    .navigationTitle("Report")
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
    }

    private func scan() {
        var result: [String] = []
        for root in roots {
            if let items = try? fm.contentsOfDirectory(atPath: root) {
                for item in items {
                    result.append(root + "/" + item)
                }
            }
        }
        files = result.sorted().reversed()
    }
}
