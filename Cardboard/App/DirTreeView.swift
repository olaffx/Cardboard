//
//  DirTreeView.swift
//  Cardboard
//

import SwiftUI

struct DirTreeView: View {
    @State private var path = "/"
    @State private var output = ""
    @State private var depth = 3

    var body: some View {
        NavigationStack {
            Form {
                Section("Root") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section("Depth") {
                    Stepper("\(depth)", value: $depth, in: 1...6)
                }
                Section {
                    Button("Build Tree") { build() }
                }
                Section("Tree") {
                    ScrollView {
                        Text(output).font(.system(.caption, design: .monospaced)).frame(maxWidth: .infinity, alignment: .leading)
                    }.frame(height: 300)
                }
            }
            .navigationTitle("Directory Tree")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func build() {
        var lines: [String] = []
        func walk(_ p: String, _ prefix: String, _ level: Int) {
            guard level <= depth else { return }
            guard let items = try? fm.contentsOfDirectory(atPath: p) else { return }
            for (i, item) in items.sorted().enumerated() {
                let isLast = i == items.count - 1
                let branch = isLast ? "└── " : "├── "
                lines.append(prefix + branch + item)
                var isDir: ObjCBool = false
                let full = p + "/" + item
                if fm.fileExists(atPath: full, isDirectory: &isDir), isDir.boolValue {
                    let childPrefix = prefix + (isLast ? "    " : "│   ")
                    walk(full, childPrefix, level + 1)
                }
            }
        }
        lines.append(path)
        walk(path, "", 1)
        output = lines.joined(separator: "\n")
    }
}
