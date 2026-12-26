//
//  FolderSizeView.swift
//  Cardboard
//

import SwiftUI

struct FolderSizeView: View {
    @State private var path = ""
    @State private var size: Int64 = 0
    @State private var count = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Folder") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Calculate") { calc() }
                }
                Section("Result") {
                    HStack { Text("Size"); Spacer(); Text(size.humanReadable).foregroundStyle(.secondary) }
                    HStack { Text("Files"); Spacer(); Text("\(count)").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Folder Size")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func calc() {
        var total: Int64 = 0
        var c = 0
        if let enumerator = fm.enumerator(atPath: path) {
            for case let file as String in enumerator {
                let full = path + "/" + file
                if let attrs = try? fm.attributesOfItem(atPath: full),
                   let type = attrs[.type] as? FileAttributeType, type == .typeRegular,
                   let s = attrs[.size] as? Int64 {
                    total += s
                    c += 1
                }
            }
        }
        size = total
        count = c
    }
}
