//
//  SplorkView.swift
//  Cardboard
//
//  splork: hotd0g + unified MobileGestalt cache read/write (iOS 27.0.1 & 27.3+).
//

import SwiftUI

struct SplorkView: View {
    @EnvironmentObject var mgr: CardboardManager
    @State private var path = "/private/var/mobile/Media"
    @State private var connected = false
    @State private var regionCode = "LL"

    var body: some View {
        NavigationStack {
            Form {
                Section("Target Path") {
                    TextField("Target", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }

                Section("Connect") {
                    Button("Connect to VoiceShortcuts.xpc") { connect() }
                }

                Section("Reach") {
                    Button("Reach app containers (other apps' data)") { reachContainers() }
                    Button("Reach via Photos (Media)") { reachPhotos() }
                        .disabled(path.isEmpty)
                    Button("Reach via fid= (Library inode)") { reachFid() }
                        .disabled(path.isEmpty)
                }

                Section("Identity") {
                    Button("Show app identity (unentitled)") { showIdentity() }
                }

                Section {
                    Button("Read cache info") { runCache(hd_cache_read_info()) }
                    Button("Test cache R/W (reversible)") { runCache(hd_cache_rw_test()) }
                    TextField("Region code", text: $regionCode)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                    Button("Write region code (persistent, backup original)") {
                        runCache(hd_cache_write_region(regionCode))
                    }
                    Button("Restore original cache backup") {
                        runCache(hd_cache_restore_backup())
                    }
                } header: {
                    Text("MobileGestalt cache (hotd0g + unified token)")
                } footer: {
                    Text("iOS 27.2 and earlier uses the legacy Library/Caches query. iOS 27.3+ uses the hotd0g parent grant + race on a non-active empty App Group.")
                }

                Section("Log") {
                    ScrollViewReader { proxy in
                        ScrollView {
                            Text(mgr.logOutput)
                                .font(.system(.footnote, design: .monospaced))
                                .textSelection(.enabled)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("bottom")
                        }
                        .frame(height: 280)
                        .onChange(of: mgr.logOutput) { _ in
                            withAnimation { proxy.scrollTo("bottom", anchor: .bottom) }
                        }
                    }
                }
            }
            .navigationTitle("Splork")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                hd_set_logger { line in
                    let text = line ?? ""
                    DispatchQueue.main.async { mgr.logOutput += text + "\n" }
                }
            }
        }
    }

    private func dict(_ v: Any?) -> [AnyHashable: Any] { v as? [AnyHashable: Any] ?? [:] }

    func connect() {
        let r = dict(hd_connect())
        connected = r["ok"] as? Bool ?? false
        mgr.logOutput += "connect: ok=\(connected) control=\(r["control"] ?? "?")\n"
    }

    func reachPhotos() {
        if !connected { connect() }
        report(route: "photos", grant: dict(hd_photos_grant(path)), resolvedKey: "url")
    }

    func reachFid() {
        if !connected { connect() }
        report(route: "fid=", grant: dict(hd_fid_grant(path)), resolvedKey: "resolved")
    }

    func reachContainers() {
        if !connected { connect() }
        report(route: "containers", grant: dict(hd_photos_grant("/private/var/mobile/Containers/Data/Application")), resolvedKey: "url")
    }

    func showIdentity() {
        let r = dict(hd_identity())
        mgr.logOutput += "identity: bundle=\(r["bundleID"] ?? "?") os=\(r["os"] ?? "?") build=\(r["build"] ?? "?") uid=\(r["uid"] ?? "?")\n"
    }

    func runCache(_ result: Any?) {
        let r = dict(result)
        let lines = r["lines"] as? [String] ?? []
        if lines.isEmpty { mgr.logOutput += "Cache: no output\n" }
        for line in lines { mgr.logOutput += "[cache] " + line + "\n" }
        mgr.logOutput += "Cache result: ok=\(r["ok"] ?? false) mode=\(r["mode"] ?? "-") raceWin=\(r["raceWin"] ?? false) legacyWin=\(r["legacyWin"] ?? false) attempts=\(r["attempts"] ?? "-") parentGrant=\(r["parentGrant"] ?? "-") openRW=\(r["openRW"] ?? "-") writeSame=\(r["writeSameOK"] ?? false) mutate=\(r["mutateOK"] ?? false) restore=\(r["restoreOK"] ?? false)\n"
    }

    private func report(route: String, grant: [AnyHashable: Any], resolvedKey: String) {
        let ok = grant["ok"] as? Bool ?? false
        let resolved = grant[resolvedKey] as? String ?? ""
        let tokenClass = grant["tokenClass"] as? String ?? "none"
        mgr.logOutput += "[\(route)] ok=\(ok) resolved=\(resolved.isEmpty ? "?" : resolved) token=\(tokenClass)\n"
        guard ok, !resolved.isEmpty else {
            mgr.logOutput += "[\(route)] not reached: \(grant["error"] ?? grant["detail"] ?? "?")\n"
            return
        }
        let status = dict(hd_status(resolved))
        let writable = status["writable"] as? Bool ?? false
        mgr.logOutput += "[\(route)] W_OK=\(writable) (token class '\(tokenClass)')\n"
        let entries = dict(hd_list(resolved))["entries"] as? [[AnyHashable: Any]] ?? []
        mgr.logOutput += "[\(route)] listed \(entries.count) entries\n"
        for e in entries.prefix(8) {
            mgr.logOutput += "    \(e["isDir"] as? Bool == true ? "d" : "-") \(e["name"] ?? "")\n"
        }
    }
}
