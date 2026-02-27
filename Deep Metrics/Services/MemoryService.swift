// made by kirby_swift

import Foundation
import Darwin

@Observable
final class MemoryService {
    var usedBytes: UInt64 = 0
    var freeBytes: UInt64 = 0
    var totalBytes: UInt64 = 0
    var usedPercent: Double = 0
    var appMemoryBytes: UInt64 = 0

    private let pageSize: UInt64 = 4096

    init() {
        update()
    }

    func update() {
        var size = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.size / MemoryLayout<integer_t>.size)
        let host = mach_host_self()
        var stats = vm_statistics64_data_t()

        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                host_statistics64(host, HOST_VM_INFO64, $0, &size)
            }
        }

        guard result == KERN_SUCCESS else {
            return
        }

        let free = UInt64(stats.free_count) * pageSize
        let active = UInt64(stats.active_count) * pageSize
        let inactive = UInt64(stats.inactive_count) * pageSize
        let wired = UInt64(stats.wire_count) * pageSize
        let compressed = UInt64(stats.compressor_page_count) * pageSize

        freeBytes = free
        usedBytes = active + inactive + wired + compressed
        totalBytes = usedBytes + freeBytes
        if totalBytes > 0 {
            usedPercent = Double(usedBytes) / Double(totalBytes) * 100
        }

        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let r = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        if r == KERN_SUCCESS {
            appMemoryBytes = UInt64(info.resident_size)
        }
    }
}
