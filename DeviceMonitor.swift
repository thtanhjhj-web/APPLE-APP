import Foundation
import UIKit
import Combine

struct DeviceIssue: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let severity: Int   // 0 = ok, 1 = warn, 2 = bad
}

final class DeviceMonitor: ObservableObject {

    @Published var thermalText: String = "Đang đọc…"
    @Published var thermalSeverity: Int = 0
    @Published var lowPower: Bool = false
    @Published var batteryPercent: Int = -1
    @Published var batteryCharging: Bool = false
    @Published var maxRefresh: Int = 60
    @Published var brightnessPercent: Int = 50
    @Published var freeGB: Double = 0
    @Published var totalGB: Double = 0
    @Published var storageUsedPercent: Int = 0
    @Published var backgroundRefresh: String = "—"
    @Published var modelName: String = "iPhone"
    @Published var modelCode: String = ""
    @Published var iosVersion: String = ""
    @Published var ramGB: Double = 0
    @Published var screenInfo: String = ""
    @Published var score: Int = 0
    @Published var issues: [DeviceIssue] = []
    @Published var lastUpdate: Date = Date()

    private var timer: Timer?

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        _ = timer
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.refresh()
        }
        NotificationCenter.default.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.refresh()
        }
        NotificationCenter.default.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            self?.refresh()
        }
    }

    deinit {
        timer?.invalidate()
    }

    func refresh() {
        let pi = ProcessInfo.processInfo

        switch pi.thermalState {
        case .nominal:
            thermalText = "Bình thường"
            thermalSeverity = 0
        case .fair:
            thermalText = "Hơi ấm"
            thermalSeverity = 1
        case .serious:
            thermalText = "Nóng – đang bóp xung"
            thermalSeverity = 2
        case .critical:
            thermalText = "Quá nhiệt – throttle nặng"
            thermalSeverity = 3
        @unknown default:
            thermalText = "Không rõ"
            thermalSeverity = 1
        }

        lowPower = pi.isLowPowerModeEnabled

        let level = UIDevice.current.batteryLevel
        batteryPercent = level < 0 ? -1 : Int((level * 100).rounded())
        let state = UIDevice.current.batteryState
        batteryCharging = (state == .charging || state == .full)

        maxRefresh = UIScreen.main.maximumFramesPerSecond
        brightnessPercent = Int((UIScreen.main.brightness * 100).rounded())

        let home = URL(fileURLWithPath: NSHomeDirectory())
        if let values = try? home.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]) {
            let free = Double(values.volumeAvailableCapacityForImportantUsage ?? 0) / 1_000_000_000.0
            let total = Double(values.volumeTotalCapacity ?? 0) / 1_000_000_000.0
            freeGB = (free * 10).rounded() / 10
            totalGB = (total * 10).rounded() / 10
            if total > 0 {
                storageUsedPercent = Int((((total - free) / total) * 100).rounded())
            }
        }

        switch UIApplication.shared.backgroundRefreshStatus {
        case .available:
            backgroundRefresh = "Đang bật"
        case .denied:
            backgroundRefresh = "Đã tắt"
        case .restricted:
            backgroundRefresh = "Bị giới hạn"
        @unknown default:
            backgroundRefresh = "—"
        }

        modelCode = DeviceMonitor.hardwareIdentifier()
        modelName = DeviceMonitor.marketingName(for: modelCode)
        iosVersion = UIDevice.current.systemVersion
        ramGB = (Double(pi.physicalMemory) / 1_073_741_824.0 * 10).rounded() / 10

        let native = UIScreen.main.nativeBounds
        screenInfo = "\(Int(native.width))×\(Int(native.height)) px • \(maxRefresh)Hz"

        computeScore()
        lastUpdate = Date()
    }

    private func computeScore() {
        var s = 100
        var list: [DeviceIssue] = []

        switch thermalSeverity {
        case 1:
            s -= 12
            list.append(DeviceIssue(title: "Máy đang ấm",
                                    detail: "Tháo ốp, đừng vừa sạc vừa chơi. Nhiệt tăng 1 bậc là FPS tụt 10–20.",
                                    severity: 1))
        case 2, 3:
            s -= (thermalSeverity == 2 ? 30 : 45)
            list.append(DeviceIssue(title: "Máy nóng tới mức iOS bóp xung",
                                    detail: "Đây là nguyên nhân số 1 gây giật. Tắt app nền, làm mát 5 phút rồi vào lại FF.",
                                    severity: 2))
        default:
            break
        }

        if lowPower {
            s -= 20
            list.append(DeviceIssue(title: "Low Power Mode đang BẬT",
                                    detail: "Nó khoá CPU/GPU, FF tụt thẳng FPS. Tắt ngay trong Cài đặt → Pin.",
                                    severity: 2))
        }

        if maxRefresh <= 60 && UIDevice.current.userInterfaceIdiom == .phone {
            s -= 8
            list.append(DeviceIssue(title: "Màn hình chỉ nhận 60Hz",
                                    detail: "Kiểm tra Cài đặt → Trợ năng → Chuyển động → 'Giới hạn tốc độ khung hình' phải TẮT.",
                                    severity: 1))
        }

        if batteryPercent >= 0 && batteryPercent < 20 {
            s -= 10
            list.append(DeviceIssue(title: "Pin dưới 20%",
                                    detail: "iOS hạ hiệu năng khi pin yếu. Cắm sạc trước khi đấu, nhưng đừng sạc trong lúc chơi.",
                                    severity: 1))
        }

        if freeGB < 10 {
            s -= (freeGB < 5 ? 12 : 6)
            list.append(DeviceIssue(title: "Dung lượng trống chỉ còn \(String(format: "%.1f", freeGB)) GB",
                                    detail: "Dưới 10% là iOS chậm toàn hệ thống. Dọn video/ảnh cũ, giữ trên 15 GB.",
                                    severity: freeGB < 5 ? 2 : 1))
        }

        if backgroundRefresh == "Đang bật" {
            s -= 6
            list.append(DeviceIssue(title: "Background App Refresh đang bật",
                                    detail: "TikTok/Facebook/Camera tải ngầm đúng lúc bạn đang chơi. Cài đặt → Cài đặt chung → tắt hết.",
                                    severity: 1))
        }

        if brightnessPercent > 85 {
            s -= 5
            list.append(DeviceIssue(title: "Độ sáng \(brightnessPercent)%",
                                    detail: "Màn sáng tối đa là nguồn nhiệt lớn. Hạ về ~60%.",
                                    severity: 1))
        }

        if list.isEmpty {
            list.append(DeviceIssue(title: "Không phát hiện điểm nghẽn nào",
                                    detail: "Máy đang ở trạng thái tốt để vào FF. Nhớ khởi động lại máy nếu đã chạy liên tục nhiều ngày.",
                                    severity: 0))
        }

        score = max(0, min(100, s))
        issues = list
    }

    static func hardwareIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        var identifier = ""
        for child in mirror.children {
            guard let value = child.value as? Int8, value != 0 else { continue }
            identifier.append(Character(UnicodeScalar(UInt8(bitPattern: value))))
        }
        return identifier
    }

    static func marketingName(for code: String) -> String {
        let map: [String: String] = [
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,5": "iPhone 13",
            "iPhone14,4": "iPhone 13 mini",
            "iPhone13,1": "iPhone 12 mini",
            "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro",
            "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone12,1": "iPhone 11",
            "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,5": "iPhone 11 Pro Max",
            "iPhone12,8": "iPhone SE (2nd)",
            "iPhone14,6": "iPhone SE (3rd)",
            "iPhone17,1": "iPhone 16 Pro",
            "iPhone17,2": "iPhone 16 Pro Max",
            "iPhone17,3": "iPhone 16",
            "iPhone17,4": "iPhone 16 Plus"
        ]
        return map[code] ?? code
    }
}
