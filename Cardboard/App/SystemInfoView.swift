//
//  SystemInfoView.swift
//  Cardboard
//

import SwiftUI
import Darwin

struct SystemInfoView: View {
    var body: some View {
        NavigationStack {
            List {
                infoRow("Kernel", kernelVersion())
                infoRow("Machine", machineName())
                infoRow("OS", UIDevice.current.systemVersion)
                infoRow("Build", buildNumber())
                infoRow("Processors", "\(ProcessInfo.processInfo.processorCount)")
                infoRow("Memory", ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .file))
                infoRow("Uptime", "\(Int(ProcessInfo.processInfo.systemUptime))s")
            }
            .navigationTitle("System Info")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func infoRow(_ k: String, _ v: String) -> some View {
        HStack { Text(k); Spacer(); Text(v).foregroundStyle(.secondary).font(.caption) }
    }

    private func kernelVersion() -> String {
        var buf = [CChar](repeating: 0, count: 256)
        var size = buf.count
        sysctlbyname("kern.version", &buf, &size, nil, 0)
        return String(cString: buf)
    }
}
