# Deep Metrics

**made by kirby_swift**

iOS-приложение — дашборд системной информации о железе и состоянии устройства. Подходит для диагностики и проверки состояния перед покупкой б/у.

---

## О проекте

Deep Metrics показывает в реальном времени:

- **Аккумулятор** — уровень заряда (%), состояние (зарядка / от батареи / полная), режим экономии энергии.
- **Память (RAM)** — занято в %, использовано / свободно / всего, память текущего приложения.
- **Система** — полная модель устройства (по коду машины), ядро, сборка ОС, ID вендора, время последней загрузки.
- **Сеть** — SSID, BSSID, IP, интерфейс, доступ в сеть.

Используются только публичные API iOS; данные доступны на реальном устройстве (не только в симуляторе).

---

## Требования

- Xcode 26+
- iOS 26+
- Swift 5

---

## Сборка

Откройте `Deep Metrics.xcodeproj` в Xcode и соберите проект (⌘B) или запустите на устройстве/симуляторе (⌘R).

### Сборка IPA из терминала

```bash
./build-ipa.sh
```

Скрипт создаёт неподписанный IPA в `build/DeepMetrics.ipa`. Для установки на устройство потребуется повторная подпись (Xcode, AltStore и т.п.).

---

## Структура проекта

```
Deep Metrics/
├── Deep_MetricsApp.swift      # Точка входа приложения (SwiftUI App)
├── ContentView.swift         # Корневой view — отображает DashboardView
├── Views/
│   └── DashboardView.swift   # Главный экран: секции батареи, памяти, системы, сети
├── Services/
│   ├── BatteryService.swift  # Данные аккумулятора (UIDevice)
│   ├── MemoryService.swift   # Статистика RAM (Mach API)
│   ├── SystemInfoService.swift # Система, модель, загрузка (sysctl)
│   └── NetworkService.swift  # IP, Wi‑Fi, сеть (getifaddrs, NEHotspotNetwork)
├── Assets.xcassets
└── Deep Metrics.entitlements
```

---

## Документация по коду

### Точка входа

- **Deep_MetricsApp.swift** — `@main` структура `Deep_MetricsApp: App`, создаёт `WindowGroup` с `ContentView`.

### UI

- **ContentView** — обёртка над `DashboardView`.
- **DashboardView** — основной экран:
  - держит в `@State` экземпляры сервисов (`BatteryService`, `SystemInfoService`, `MemoryService`, `NetworkService`);
  - при появлении и по кнопке обновления вызывает `refreshAll()` у всех сервисов;
  - рисует четыре секции: аккумулятор, память, система, сеть.
- **SectionCard** — переиспользуемая карточка с заголовком (иконка + текст) и контентом.
- **MemoryBar** — полоска прогресса использования RAM (синий градиент).

### Сервисы (источники данных)

| Файл | Назначение | Основные API |
|------|------------|--------------|
| **BatteryService** | Уровень заряда, состояние батареи, режим экономии энергии | `UIDevice.batteryLevel/State`, `ProcessInfo.isLowPowerModeEnabled`, уведомления `batteryLevelDidChangeNotification`, `batteryStateDidChangeNotification` |
| **MemoryService** | Использование RAM системы и память приложения | `mach_host_self()`, `host_statistics64()` (HOST_VM_INFO64), размер страницы 4 KB; `task_info(TASK_VM_INFO)` для `resident_size` процесса |
| **SystemInfoService** | Модель устройства, ядро, сборка ОС, время загрузки, ID вендора | `sysctlbyname` (kern.osrelease, kern.osversion, hw.machine), `sysctl` (KERN_BOOTTIME), `UIDevice.model/identifierForVendor`; маппинг `hw.machine` → читаемое имя (iPhone 13–17, iPad, Simulator) |
| **NetworkService** | IP, интерфейс, SSID, BSSID, доступ в сеть | `getifaddrs` для IPv4 на en0/pdp_ip0, `NEHotspotNetwork.fetchCurrent`, `NWPathMonitor` (wifi) для статуса соединения |

Все сервисы помечены `@Observable` и обновляются по вызову `update()`; UI подписан на их свойства через SwiftUI.

### Модели данных

- **SystemInfoItem** — пара `title` / `value` для строк в блоке «Система».
- **NetworkInfoItem** — то же для блока «Сеть».

### Ограничения на iOS

- Температура CPU/GPU и циклы батареи в приложении не показываются — публичные API их не дают.
- SSID/BSSID через `NEHotspotNetwork` могут требовать entitlement и при необходимости доступ к геолокации; в текущей сборке entitlement Wi‑Fi Info отключён (для личного аккаунта), поэтому SSID на устройстве может быть «—».

---

## Лицензия

Проект представлен как есть. Автор кода: **kirby_swift**.
