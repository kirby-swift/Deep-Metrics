// made by kirby_swift

import Foundation
import Darwin
import UIKit

struct SystemInfoItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
}

@Observable
final class SystemInfoService {
    var items: [SystemInfoItem] = []
    var bootTime: Date?
    var kernelVersion: String = "—"
    var osBuild: String = "—"
    var machine: String = "—"
    var model: String = "—"
    var fullModelName: String = "—"
    var identifierForVendor: String = "—"

    init() {
        update()
    }

    func update() {
        kernelVersion = sysctlString(name: "kern.osrelease") ?? "—"
        osBuild = sysctlString(name: "kern.osversion") ?? "—"
        machine = sysctlString(name: "hw.machine") ?? "—"
        model = UIDevice.current.model
        fullModelName = Self.deviceName(for: machine)

        if let uuid = UIDevice.current.identifierForVendor?.uuidString {
            identifierForVendor = uuid
        }

        var boot = timeval()
        var size = MemoryLayout<timeval>.size
        var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
        if sysctl(&mib, 2, &boot, &size, nil, 0) == 0 {
            bootTime = Date(timeIntervalSince1970: TimeInterval(boot.tv_sec) + TimeInterval(boot.tv_usec) / 1_000_000)
        } else {
            bootTime = nil
        }

        items = [
            SystemInfoItem(title: "Полная модель", value: fullModelName),
            SystemInfoItem(title: "Модель (machine)", value: machine),
            SystemInfoItem(title: "Устройство", value: model),
            SystemInfoItem(title: "ID вендора", value: identifierForVendor),
            SystemInfoItem(title: "Ядро (kernel)", value: kernelVersion),
            SystemInfoItem(title: "Сборка ОС", value: osBuild),
            SystemInfoItem(title: "Время загрузки", value: bootTime.map { formatBootTime($0) } ?? "—"),
        ]
    }

    private static func deviceName(for machine: String) -> String {
        let map: [String: String] = [
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,4": "iPhone 13 mini",
            "iPhone14,5": "iPhone 13",
            "iPhone14,6": "iPhone SE (3rd)",
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone17,1": "iPhone 16",
            "iPhone17,2": "iPhone 16 Plus",
            "iPhone17,3": "iPhone 16 Pro",
            "iPhone17,4": "iPhone 16 Pro Max",
            "iPhone18,1": "iPhone 17",
            "iPhone18,2": "iPhone 17 Plus",
            "iPhone18,3": "iPhone 17 Pro",
            "iPhone18,4": "iPhone 17 Pro Max",
            "iPad13,1": "iPad Air (5th)",
            "iPad13,2": "iPad Air (5th)",
            "iPad14,1": "iPad mini (6th)",
            "iPad14,2": "iPad mini (6th)",
            "iPad13,4": "iPad Pro 12.9\" (5th)",
            "iPad13,5": "iPad Pro 12.9\" (5th)",
            "iPad13,6": "iPad Pro 12.9\" (5th)",
            "iPad13,7": "iPad Pro 12.9\" (5th)",
            "iPad13,8": "iPad Pro 11\" (3rd)",
            "iPad13,9": "iPad Pro 11\" (3rd)",
            "iPad13,10": "iPad Pro 11\" (3rd)",
            "iPad13,11": "iPad Pro 11\" (3rd)",
            "iPad14,3": "iPad Pro 12.9\" (6th)",
            "iPad14,4": "iPad Pro 11\" (4th)",
            "iPad14,5": "iPad Air (5th)",
            "iPad14,6": "iPad (10th)",
            "iPad15,1": "iPad Air 11\" (M2)",
            "iPad15,2": "iPad Air 13\" (M2)",
            "iPad15,3": "iPad Pro 11\" (M4)",
            "iPad15,4": "iPad Pro 13\" (M4)",
            "i386": "Simulator",
            "x86_64": "Simulator",
            "arm64": "Simulator",
        ]
        return map[machine] ?? machine
    }

    private func formatBootTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }

    private func sysctlString(name: String) -> String? {
        var size = 0
        sysctlbyname(name, nil, &size, nil, 0)
        guard size > 0 else { return nil }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname(name, &buffer, &size, nil, 0) == 0 else { return nil }
        return String(cString: buffer)
    }
}
