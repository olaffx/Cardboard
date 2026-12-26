//
//  SettingsView.swift
//  Cardboard
//
//  Created by lunginspector on 8/20/26.
//

import SwiftUI

struct InodeOption: Identifiable, Hashable {
    var id: String { String(value) }
    var label: String
    var value: Int
}

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var mgr: CardboardManager
    @ObservedObject var updateChecker = UpdateChecker.shared
    @AppStorage("autoUpdateChecker") var autoUpdateChecker = false
    @AppStorage("autoRespring") var autoRespring = false
    @AppStorage("autoApplyOnLaunch") var autoApplyOnLaunch = false
    @AppStorage("hapticFeedback") var hapticFeedback = true
    @AppStorage("soundEffects") var soundEffects = true
    
    @State private var selection: Double = 0
    @State private var leakedPaths = [String]()
    
    @State private var inode: Int = 100000
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text("Active Exploit")
                        Spacer()
                        Text(preferredExploit()).foregroundStyle(.secondary).font(.caption)
                    }
                    HStack {
                        Text("Device Supported")
                        Spacer()
                        Text(isSupported() ? "Yes" : "No").foregroundStyle(.secondary).font(.caption)
                    }
                    HStack {
                        Text("hotd0g")
                        Spacer()
                        Text(hotd0gSupported() ? "Available" : "Unavailable").foregroundStyle(.secondary).font(.caption)
                    }
                } header: {
                    HeaderLabel("Exploit", symbol: "lock.shield")
                }

                Section {
                    Toggle("Automatic Update Checker", isOn: $autoUpdateChecker)
                    Toggle("Auto-Respring", isOn: $autoRespring)
                    Toggle("Auto-Apply Tweaks on Launch", isOn: $autoApplyOnLaunch)
                    Toggle("Haptic Feedback", isOn: $hapticFeedback)
                    Toggle("Sound Effects", isOn: $soundEffects)
                } header: {
                    HeaderLabel("App Settings", symbol: "gearshape")
                } footer: {
                    Text("Automatically resprings your device after applying a tweak.")
                }
                
                Section {
                    Button(role: .destructive) {
                        Alertinator.shared.alert(title: AppMsg.confirmRevert, actionLabel: "Revert All", action: {
                            do { try GPStore.shared.revert() } catch { print("(settings) gp revert failed: \(error)") }
                            do { try ResHandler.shared.revert() } catch { print("(settings) res revert failed: \(error)") }
                            Alertinator.shared.alert(title: AppMsg.revertHeader, body: AppMsg.respring, actionLabel: "Respring", action: { respring() })
                        })
                    } label: {
                        Label("Revert All Tweaks", systemImage: "gobackward")
                    }
                    NavigationLink("Diagnostics", destination: DiagnosticsView())
                    NavigationLink("Help & FAQ", destination: HelpView())
                    NavigationLink("Tweak Profiles", destination: ProfilesView())
                } header: {
                    HeaderLabel("Recovery", symbol: "arrow.uturn.backward")
                }

                if let update = updateChecker.availableUpdate {
                    UpdateAvailableSection(update: update)
                }
                
                Section {
                    AppInfoCell(build: build)
                    NavigationLink("Acknowledgements", destination: AcknowledgementsView())
                    Button(UpdateChecker.shared.status.buttonText) {
                        Task(priority: .userInitiated) {
                            await UpdateChecker.shared.getLatestUpdate(force: true)
                        }
                    }
                    .disabled(UpdateChecker.shared.status == .failed || UpdateChecker.shared.status == .upToDate)
                } header: {
                    HeaderLabel("About", symbol: "info.circle")
                } footer: {
                    Text("Made with love by bearbeing.\nJoin our [Discord!](https://jailbreak.party/discord)")
                }
                
                Section {
                    LinkCreditCell(image: Image("lunginspector"), name: "lunginspector", description: "Primary developer, tweaks, UI, and file browser.", url: "https://github.com/lunginspector")
                    LinkCreditCell(image: Image("skadz108"), name: "Skadz", description: "Project maintainer and developer, various fixes and backend work.", url: "https://github.com/skadz108")
                    LinkCreditCell(image: Image("forcequit"), name: "forcequit", description: "worse_query sandbox escape and container enumeration strategy.", url: "https://github.com/forcequitOS")
                    LinkCreditCell(image: Image("0xjohnny"), name: "0xjohnny", description: "worse_query sandbox escape.", url: "https://github.com/0xjohnnydev")
                    LinkCreditCell(image: Image("rooootdev"), name: "rooootdev", description: "blobswap, various backend components.", url: "https://github.com/rooootdev")
                    LinkCreditCell(image: Image("lostfnm"), name: "lostfnm", description: "Discovered the blobswap sandbox escape.", url: "https://github.com/lostfnm")
                    LinkCreditCell(image: Image("neonmodder123"), name: "neonmodder123", description: "Developed WebView respring method.", url: "https://github.com/neonmodder123")
                } header: {
                    HeaderLabel("Credits", symbol: "star")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        ToolbarLabel("Close", symbol: "xmark")
                    }
                }
            }
        }
    }
}

struct AcknowledgementsView: View {
    var body: some View {
        List {
            NavigationLink("worse_query") {
                AckDetailView(label: "worse_query", fileName: "worse_query_LICENSE")
            }
            NavigationLink("blobswap") {
                AckDetailView(label: "blobswap", fileName: "worse_query_LICENSE")
            }
            NavigationLink("PrivateKits") {
                AckDetailView(label: "PrivateKits", fileName: "PrivateKits_LICENSE")
            }
        }
        .navigationTitle("Acknowledgements")
        .navigationBarTitleDisplayMode(.inline)
        .adaptiveListMargin()
    }
    
    private struct AckDetailView: View {
        var label: String
        var fileName: String
        
        var body: some View {
            ScrollView {
                VStack {
                    Text(loadLicense(fileName) ?? "")
                        .multilineTextAlignment(.leading)
                        .font(.system(size: 14))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(label)
        }
        
        func loadLicense(_ fileName: String) -> String? {
            if let licenseTxt = try? String(contentsOf: Bundle.main.url(forResource: fileName, withExtension: "txt") ?? URL(fileURLWithPath: "/"), encoding: .utf8) {
                return licenseTxt
            }
            return nil
        }
    }
}

#Preview {
    SettingsView()
}
