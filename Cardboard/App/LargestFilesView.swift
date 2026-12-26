//
//  LargestFilesView.swift
//  Cardboard
//

import SwiftUI

struct LargestFilesView: View {
    @State private var path = "/private/var/mobile/Containers/Data/Application"
    @State private var files: [(String, Int64)] = []
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Root Path") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Scan Largest Files") { scan() }
                }
                if isLoading {
                    ProgressView()
                } else {
                    Section("Results (top 30)") {
                        ForEach(files, id: \.0) { item in
                            HStack {
                                Text(item.0).font(.caption).lineLimit(1)
                                Spacer()
                                Text(item.1.humanReadable).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Largest Files")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func scan() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            var collected: [(String, Int64)] = []
            if let enumerator = fm.enumerator(atPath: path) {
                for case let file as String in enumerator {
                    let full = path + "/" + file
                    if let attrs = try? fm.attributesOfItem(atPath: full),
                       let type = attrs[.type] as? FileAttributeType, type == .typeRegular,
                       let size = attrs[.size] as? Int64 {
                        collected.append((full, size))
                    }
                }
            }
            collected.sort { $0.1 > $1.1 }
            let top = Array(collected.prefix(30))
            DispatchQueue.main.async {
                files = top
                isLoading = false
            }
        }
    }
}
