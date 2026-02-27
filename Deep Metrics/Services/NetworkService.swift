// made by kirby_swift

import Foundation
import Network
import NetworkExtension

struct NetworkInfoItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
}

@Observable
final class NetworkService {
    var items: [NetworkInfoItem] = []
    var ssid: String = "—"
    var bssid: String = "—"
    var ipAddress: String = "—"
    var interfaceName: String = "—"
    var isReachable: Bool = false

    private let monitor = NWPathMonitor(requiredInterfaceType: .wifi)
    private let queue = DispatchQueue(label: "DeepMetrics.Network")

    init() {
        update()
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isReachable = path.status == .satisfied
                self?.update()
            }
        }
        monitor.start(queue: queue)
    }

    func update() {
        fetchIPAndInterface()
        fetchSSID()
        buildItems()
    }

    private func fetchIPAndInterface() {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return }
        defer { freeifaddrs(ifaddr) }

        var resultIP = "—"
        var resultInterface = "—"

        var ptr = first
        while true {
            let interface = ptr.pointee
            let name = String(cString: interface.ifa_name)
            if name == "en0" || name == "pdp_ip0" {
                let addr = interface.ifa_addr.pointee
                if addr.sa_family == UInt8(AF_INET) {
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    if getnameinfo(interface.ifa_addr, socklen_t(addr.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                        resultIP = String(cString: hostname)
                        resultInterface = name
                        break
                    }
                }
            }
            guard let next = interface.ifa_next else { break }
            ptr = next
        }

        ipAddress = resultIP
        interfaceName = resultInterface
    }

    private func fetchSSID() {
        NEHotspotNetwork.fetchCurrent { [weak self] network in
            Task { @MainActor in
                if let net = network {
                    self?.ssid = net.ssid
                    self?.bssid = net.bssid ?? "—"
                } else {
                    self?.ssid = "—"
                    self?.bssid = "—"
                }
            }
        }
    }

    private func buildItems() {
        items = [
            NetworkInfoItem(title: "SSID", value: ssid),
            NetworkInfoItem(title: "BSSID", value: bssid),
            NetworkInfoItem(title: "IP", value: ipAddress),
            NetworkInfoItem(title: "Интерфейс", value: interfaceName),
            NetworkInfoItem(title: "Доступ в сеть", value: isReachable ? "Да" : "Нет"),
        ]
    }
}
