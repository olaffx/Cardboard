//
//  EmptyFoldersView.swift
//  Cardboard
//

import SwiftUI

struct EmptyFoldersView: View {
    @State private var path = "/private/var/mobile/Containers/Data/Application"
    @State private var emptyFolders: [String] = []
    @State private var removed = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Root Path") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Scan Empty Folders") { scan() }
                    Button(role: .destructive) {
                        removeEmpty()
                    } label: {
                        Text("Remove Empty Folders (\(emptyFolders.count))")
                    }
                    .disabled(emptyFolders.isEmpty)
                }
                Section("Found (\(emptyFolders.count))") {
                    ForEach(emptyFolders, id: \.self) { f in
                        Text(f).font(.caption).lineLimit(1)
                    }
                }
            }
            .navigationTitle("Empty Folders")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func scan() {
        var result: [String] = []
        if let enumerator = fm.enumerator(atPath: path) {
            for case let dir as String in enumerator {
                let full = path + "/" + dir
                var isDir: ObjCBool = false
                if fm.fileExists(atPath: full, isDirectory: &isDir), isDir.boolValue {
                    if let contents = try? fm.contentsOfDirectory(atPath: full), contents.isEmpty {
                        result.append(full)
                    }
                }
            }
        }
        emptyFolders = result
    }

    private func removeEmpty() {
        for f in emptyFolders {
            try? fm.removeItem(atPath: f)
        }
        removed = emptyFolders.count
        emptyFolders = []
    }
}
