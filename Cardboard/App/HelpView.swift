//
//  HelpView.swift
//  Cardboard
//

import SwiftUI

struct HelpView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Cardboard is an iOS customization toolbox built on the worse_query and blobswap sandbox escapes. Use it at your own risk — always keep a backup of your device.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } header: {
                    HeaderLabel("About", symbol: "info.circle")
                }

                Section {
                    NavigationLink("Supported Versions & Tweaks", destination: VersionMatrixView())
                    NavigationLink("Frequently Asked Questions", destination: FAQView())
                    NavigationLink("Revert & Recovery", destination: RecoveryView())
                } header: {
                    HeaderLabel("Help", symbol: "questionmark.circle")
                }

                Section {
                    Link("Discord", destination: URL(string: "https://jailbreak.party/discord")!)
                    Link("jailbreak.party", destination: URL(string: "https://jailbreak.party")!)
                    Link("Wallpapers & Themes", destination: URL(string: "https://cowabun.ga/wallpapers")!)
                } header: {
                    HeaderLabel("Links", symbol: "link")
                }
            }
            .navigationTitle("Help")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct VersionMatrixView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("OS Version").font(.headline)
                    matrixRow("iOS 15.0 – 17.x", "via hotd0g", "via hotd0g", "via hotd0g")
                    matrixRow("iOS 18.0 – 18.7.12", "No", "No", "Yes")
                    matrixRow("iOS 26.0 – 26.7.4", "No", "Yes", "Yes")
                    matrixRow("iOS 27.0 – 27.2.1 / 27.3 db1", "Yes", "Yes", "Yes")
                    matrixRow("iOS 27.3 & 27.3.1", "No", "Yes", "Yes")
                }
                Text("Columns: MobileGestalt/Config · Library · PosterBoard/Dialer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                HeaderLabel("Support Matrix", symbol: "tablecells")
            }
        }
        .navigationTitle("Versions")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func matrixRow(_ version: String, _ mg: String, _ lib: String, _ pb: String) -> some View {
        HStack {
            Text(version).font(.caption)
            Spacer()
            Text("MG: \(mg)").font(.caption2)
            Text("Lib: \(lib)").font(.caption2)
            Text("PB: \(pb)").font(.caption2)
        }
    }
}

struct FAQView: View {
    let items: [(String, String)] = [
        ("I've used other customization toolboxes (e.g. Nugget) before.", "Revert your previous tweaks before using Cardboard."),
        ("Why is worse_query failing?", "You sideloaded Cardboard incorrectly. Use an Apple ID sideloading method or a certificate that supports App Groups properly."),
        ("Where can I get dialer themes and wallpapers?", "Check cowabun.ga/wallpapers."),
        ("How do I revert a tweak?", "Use the Revert button on each tweak screen, or 'Revert All Tweaks' in Settings."),
        ("My device won't turn back on after respringing.", "Force-reboot your iPhone, then open Cardboard immediately and revert the tweak."),
    ]

    var body: some View {
        List {
            ForEach(items, id: \.0) { q, a in
                Section {
                    Text(a).font(.subheadline)
                } header: {
                    Text(q).font(.caption.weight(.semibold))
                }
            }
        }
        .navigationTitle("FAQ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RecoveryView: View {
    var body: some View {
        List {
            Section {
                Text("Cardboard keeps backups in its App Group container. Use 'Revert All Tweaks' in Settings to restore original files, then respring.")
                    .font(.subheadline)
            } header: {
                HeaderLabel("Recovery", symbol: "arrow.uturn.backward")
            }
            Section {
                Text("If a tweak leaves your device unresponsive, force-reboot. Tweaks revert automatically after reboot for most categories (e.g. resolution).")
                    .font(.subheadline)
            } header: {
                HeaderLabel("Emergency", symbol: "exclamationmark.triangle")
            }
        }
        .navigationTitle("Recovery")
        .navigationBarTitleDisplayMode(.inline)
    }
}
