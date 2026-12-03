import Foundation
import Network
import Combine

struct PingEndpoint: Identifiable, Hashable {
    let id = UUID()
    let label: String
    let host: String
    let port: UInt16
    let note: String
}

enum PingEngine {
    /// Đo 1 lần bắt tay TCP, trả về ms (nil = timeout/fail)
    static func once(host: String, port: UInt16, timeout: TimeInterval, completion: @escaping (Double?) -> Void) {
        guard let nwPort = NWEndpoint.Port(rawValue: port) else {
            completion(nil)
            return
        }
        let queue = DispatchQueue(label: "zaka.ping." + UUID().uuidString)
        let conn = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .tcp)
        let start = DispatchTime.now().uptimeNanoseconds
        var finished = false

        func finish(_ value: Double?) {
            if finished { return }
            finished = true
            conn.cancel()
            DispatchQueue.main.async { completion(value) }
        }

        conn.stateUpdateHandler = { state in
            switch state {
            case .ready:
                let elapsed = Double(DispatchTime.now().uptimeNanoseconds - start) / 1_000_000.0
                finish(elapsed)
            case .failed, .cancelled:
                finish(nil)
            default:
                break
            }
        }

        conn.start(queue: queue)
        queue.asyncAfter(deadline: .now() + timeout) { finish(nil) }
    }
}

final class PingTester: ObservableObject {
    @Published var isRunning: Bool = false
    @Published var progress: Int = 0
    @Published var total: Int = 10
    @Published var samples: [Double] = []
    @Published var activeLabel: String = ""
    @Published var lastRun: Date = Date()

    var stats: (min: Double, avg: Double, max: Double, jitter: Double)? {
        guard !samples.isEmpty else { return nil }
        let mn = samples.min() ?? 0
        let mx = samples.max() ?? 0
        let avg = samples.reduce(0, +) / Double(samples.count)
        let variance = samples.reduce(0) { $0 + ($1 - avg) * ($1 - avg) } / Double(samples.count)
        return (mn, avg, mx, sqrt(variance))
    }

    var qualityText: String {
        guard let s = stats else { return "—" }
        if s.avg < 60 && s.jitter < 15 { return "Rất tốt – chơi ổn" }
        if s.avg < 90 && s.jitter < 25 { return "Khá – chấp nhận được" }
        if s.avg < 130 { return "Trung bình – dễ trượt" }
        return "Kém – lag là do mạng, không phải máy"
    }

    var qualitySeverity: Int {
        guard let s = stats else { return 1 }
        if s.avg < 60 && s.jitter < 15 { return 0 }
        if s.avg < 90 && s.jitter < 25 { return 1 }
        return 2
    }

    func run(endpoint: PingEndpoint, count: Int) {
        guard !isRunning else { return }
        isRunning = true
        samples = []
        progress = 0
        total = count
        activeLabel = endpoint.label
        lastRun = Date()
        step(endpoint: endpoint, count: count)
    }

    private func step(endpoint: PingEndpoint, count: Int) {
        if progress >= count {
            isRunning = false
            return
        }
        PingEngine.once(host: endpoint.host, port: endpoint.port, timeout: 2.5) { [weak self] ms in
            guard let self = self else { return }
            if let ms = ms {
                self.samples.append((ms * 10).rounded() / 10)
            }
            self.progress += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.step(endpoint: endpoint, count: count)
            }
        }
    }
}
