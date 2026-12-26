//
//  RepoBrowserView.swift
//  Cardboard
//

import SwiftUI

struct RepoTweak: Identifiable, Codable {
    var id = UUID()
    var name: String
    var description: String?
    var url: String?
    var category: String?
}

struct PureKFDPackage: Codable {
    var name: String
    var bundleid: String?
    var author: String?
    var description: String?
    var version: String?
    var path: String?
    var category: String?
}

struct PureKFDRepo: Codable {
    var packages: [PureKFDPackage]?
}

struct RepoBrowserView: View {
    @AppStorage("repoURLs") private var repoURLsRaw = "[\"https://raw.githubusercontent.com/PureKFD/PureKFDRepo/main/repo.json\"]"
    @State private var repos: [String] = []
    @State private var newRepo = ""
    @State private var tweaks: [RepoTweak] = []
    @State private var isLoading = false
    @State private var message = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Repositories") {
                    ForEach(repos, id: \.self) { r in
                        HStack {
                            Text(r).font(.caption).lineLimit(1)
                            Spacer()
                            Button(role: .destructive) {
                                repos.removeAll { $0 == r }
                                saveRepos()
                            } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                        }
                    }
                    HStack {
                        TextField("Repo URL (JSON)", text: $newRepo)
                            .disableAutocorrection(true)
                            .textInputAutocapitalization(.never)
                        Button("Add") { addRepo() }
                    }
                }

                Section {
                    Button("Add PureKFD Repo") {
                        let u = "https://raw.githubusercontent.com/PureKFD/PureKFDRepo/main/repo.json"
                        if !repos.contains(u) { repos.append(u); saveRepos() }
                    }
                    Button("Fetch Tweaks") { fetch() }
                }

                if isLoading { ProgressView() }

                if !message.isEmpty {
                    Section { Text(message).foregroundStyle(.secondary).font(.caption) }
                }

                Section("Tweaks (\(tweaks.count))") {
                    ForEach(tweaks) { t in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(t.name).font(.headline)
                            if let d = t.description { Text(d).font(.caption).foregroundStyle(.secondary) }
                            if let c = t.category { Text(c).font(.caption2).foregroundStyle(.tint) }
                            if let u = t.url {
                                Button("Install") { install(u, name: t.name) }
                                    .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Tweak Repos")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { loadRepos() }
        }
    }

    private func loadRepos() {
        if let data = repoURLsRaw.data(using: .utf8),
           let arr = try? JSONDecoder().decode([String].self, from: data) {
            repos = arr
        }
    }

    private func saveRepos() {
        if let data = try? JSONEncoder().encode(repos),
           let s = String(data: data, encoding: .utf8) {
            repoURLsRaw = s
        }
    }

    private func addRepo() {
        let u = newRepo.trimmingCharacters(in: .whitespaces)
        guard !u.isEmpty, !repos.contains(u) else { return }
        repos.append(u)
        saveRepos()
        newRepo = ""
    }

    private func fetch() {
        isLoading = true
        message = ""
        tweaks = []
        Task {
            for repo in repos {
                guard let url = URL(string: repo) else { continue }
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    // PureKFD format
                    if let repo = try? JSONDecoder().decode(PureKFDRepo.self, from: data),
                       let pkgs = repo.packages {
                        let base = url.deletingLastPathComponent().absoluteString
                        let converted: [RepoTweak] = pkgs.map { p in
                            RepoTweak(name: p.name,
                                     description: p.description,
                                     url: p.path.map { base + $0 },
                                     category: p.category)
                        }
                        await MainActor.run { tweaks.append(contentsOf: converted) }
                    } else if let arr = try? JSONDecoder().decode([RepoTweak].self, from: data) {
                        await MainActor.run { tweaks.append(contentsOf: arr) }
                    } else if let obj = try? JSONDecoder().decode([String: [RepoTweak]].self, from: data),
                              let first = obj.values.first {
                        await MainActor.run { tweaks.append(contentsOf: first) }
                    }
                } catch {
                    await MainActor.run { message += "Failed \(repo): \(error.localizedDescription)\n" }
                }
            }
            await MainActor.run { isLoading = false; if tweaks.isEmpty && message.isEmpty { message = "No tweaks found." } }
        }
    }

    private func download(_ urlString: String, name: String) {
        guard let url = URL(string: urlString) else { return }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let dest = URL.documentsDirectory.appendingPathComponent(name)
                try data.write(to: dest)
                await MainActor.run { message = "Downloaded \(name) to Documents." }
            } catch {
                await MainActor.run { message = "Download failed: \(error.localizedDescription)" }
            }
        }
    }

    private func install(_ urlString: String, name: String) {
        guard let url = URL(string: urlString) else { return }
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let tempZip = FileManager.default.temporaryDirectory.appendingPathComponent(name + ".zip")
                try data.write(to: tempZip)
                let extractDir = FileManager.default.temporaryDirectory.appendingPathComponent(name + "_extracted")
                try? fm.removeItem(at: extractDir)
                try fm.createDirectory(at: extractDir, withIntermediateDirectories: true)
                try Compression.shared.extract(path: tempZip, to: extractDir)

                var overwriteDir: URL?
                if let enumerator = fm.enumerator(at: extractDir, includingPropertiesForKeys: nil) {
                    for case let u as URL in enumerator {
                        if u.lastPathComponent == "Overwrite" {
                            var isDir: ObjCBool = false
                            if fm.fileExists(atPath: u.path, isDirectory: &isDir), isDir.boolValue {
                                overwriteDir = u
                                break
                            }
                        }
                    }
                }

                guard let ow = overwriteDir else {
                    await MainActor.run { message = "No Overwrite folder found in \(name)." }
                    return
                }

                var count = 0
                if let enumerator = fm.enumerator(at: ow, includingPropertiesForKeys: nil) {
                    for case let fileURL as URL in enumerator {
                        var isReg: ObjCBool = false
                        if !fm.fileExists(atPath: fileURL.path, isDirectory: &isReg) || isReg.boolValue { continue }
                        if fileURL.lastPathComponent == ".DS_Store" { continue }
                        if fileURL.path.contains("__MACOSX") { continue }
                        let rel = fileURL.path.replacingOccurrences(of: ow.path + "/", with: "")
                        let target = URL(fileURLWithPath: "/" + rel)
                        try fm.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
                        if fm.fileExists(atPath: target.path) { try fm.removeItem(at: target) }
                        if !fm.isWritableFile(atPath: target.deletingLastPathComponent().path) {
                            let _ = wq.grantAccess(path: target.deletingLastPathComponent().path)
                        }
                        try fm.copyItem(at: fileURL, to: target)
                        count += 1
                    }
                }
                await MainActor.run { message = "Installed \(name): \(count) files written. Respring to apply." }
            } catch {
                await MainActor.run { message = "Install failed: \(error.localizedDescription)" }
            }
        }
    }
}
