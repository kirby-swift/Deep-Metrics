// made by kirby_swift

import SwiftUI

struct DashboardView: View {
    @State private var battery = BatteryService()
    @State private var system = SystemInfoService()
    @State private var memory = MemoryService()
    @State private var network = NetworkService()
    @State private var lastRefresh = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    batterySection
                    memorySection
                    systemSection
                    networkSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Deep Metrics")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        refreshAll()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear { refreshAll() }
        }
    }

    private func refreshAll() {
        battery.update()
        system.update()
        memory.update()
        network.update()
        lastRefresh = Date()
    }

    private var batterySection: some View {
        SectionCard(title: "Аккумулятор", icon: "battery.100") {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Уровень")
                    Spacer()
                    Text(battery.level >= 0 ? "\(Int(battery.level * 100))%" : "—")
                        .fontWeight(.medium)
                }
                HStack {
                    Text("Состояние")
                    Spacer()
                    Text(battery.stateDescription)
                        .fontWeight(.medium)
                }
                if battery.isLowPowerMode {
                    Label("Режим экономии энергии", systemImage: "leaf.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var memorySection: some View {
        SectionCard(title: "Память (RAM)", icon: "memorychip") {
            VStack(alignment: .leading, spacing: 12) {
                MemoryBar(usedPercent: memory.usedPercent)
                HStack {
                    Text("Занято, %")
                    Spacer()
                    Text(String(format: "%.1f%%", memory.usedPercent))
                        .fontWeight(.medium)
                }
                HStack {
                    Text("Использовано")
                    Spacer()
                    Text(formatBytes(memory.usedBytes))
                        .fontWeight(.medium)
                }
                HStack {
                    Text("Свободно")
                    Spacer()
                    Text(formatBytes(memory.freeBytes))
                        .fontWeight(.medium)
                }
                HStack {
                    Text("Всего")
                    Spacer()
                    Text(formatBytes(memory.totalBytes))
                        .fontWeight(.medium)
                }
                Divider()
                HStack {
                    Text("Память приложения")
                    Spacer()
                    Text(formatBytes(memory.appMemoryBytes))
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var systemSection: some View {
        SectionCard(title: "Система / Загрузка", icon: "cpu") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(system.items) { item in
                    HStack(alignment: .top) {
                        Text(item.title)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(item.value)
                            .fontWeight(.medium)
                            .multilineTextAlignment(.trailing)
                    }
                    if item.id != system.items.last?.id {
                        Divider()
                    }
                }
            }
        }
    }

    private var networkSection: some View {
        SectionCard(title: "Сеть", icon: "wifi") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(network.items) { item in
                    HStack(alignment: .top) {
                        Text(item.title)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(item.value)
                            .fontWeight(.medium)
                            .multilineTextAlignment(.trailing)
                    }
                    if item.id != network.items.last?.id {
                        Divider()
                    }
                }
            }
        }
    }

    private func formatBytes(_ bytes: UInt64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .memory
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

struct MemoryBar: View {
    let usedPercent: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.systemFill))
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, geo.size.width * CGFloat(usedPercent / 100)))
            }
        }
        .frame(height: 8)
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: icon)
                .font(.headline)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    DashboardView()
}
