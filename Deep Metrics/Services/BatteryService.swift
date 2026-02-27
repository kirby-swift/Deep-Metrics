// made by kirby_swift

import SwiftUI
import Combine

@Observable
final class BatteryService {
    var level: Float = 0
    var state: UIDevice.BatteryState = .unknown
    var isLowPowerMode: Bool = false
    var stateDescription: String { batteryStateDescription(state) }

    private var cancellables: Set<AnyCancellable> = []

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        update()
        NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .merge(with: NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.update() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.update() }
            .store(in: &cancellables)
    }

    func update() {
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
        isLowPowerMode = ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    private func batteryStateDescription(_ s: UIDevice.BatteryState) -> String {
        switch s {
        case .unknown: return "Неизвестно"
        case .unplugged: return "От батареи"
        case .charging: return "Заряжается"
        case .full: return "Заряжена"
        @unknown default: return "—"
        }
    }
}
