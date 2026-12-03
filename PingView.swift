import SwiftUI

struct PingView: View {
    @StateObject private var tester = PingTester()

    private let endpoints: [PingEndpoint] = [
        PingEndpoint(label: "Free Fire CDN (VN)", host: "dl.dir.freefiremobile.com", port: 443,
                     note: "Máy chủ tải dữ liệu Garena khu vực VN"),
        PingEndpoint(label: "Garena", host: "ff.garena.com", port: 443,
                     note: "Hạ tầng Garena chung"),
        PingEndpoint(label: "Cloudflare (1.1.1.1)", host: "1.1.1.1", port: 443,
                     note: "Mốc so sánh – mạng nội bộ tốt thì số này thấp"),
        PingEndpoint(label: "Google DNS (8.8.8.8)", host: "8.8.8.8", port: 53,
                     note: "Mốc so sánh quốc tế")
    ]

    @State private var selected: Int = 0

    var body: some View {
        NavigationView {
            ZStack {
                Palette.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        picker
                        resultCard
                        samplesCard
                        Text("Đo bằng cách bắt tay TCP thật tới máy chủ, giống cách game kết nối. Chạy 2 lần: 1 lần trên WiFi, 1 lần trên 4G/5G để biết mạng nào ổn hơn.")
                            .font(.footnote)
                            .foregroundColor(Palette.dim)
                            .padding(.horizontal, 4)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Đo mạng")
        }
        .navigationViewStyle(.stack)
    }

    private var picker: some View {
        VStack(spacing: 10) {
            ForEach(0..<endpoints.count, id: \.self) { index in
                Button {
                    selected = index
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: selected == index ? "largecircle.fill.circle" : "circle")
                            .foregroundColor(selected == index ? Palette.accent : Palette.dim)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(endpoints[index].label)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                            Text(endpoints[index].note)
                                .font(.system(size: 12))
                                .foregroundColor(Palette.dim)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selected == index ? Palette.cardSoft : Palette.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var resultCard: some View {
        Card {
            VStack(spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text(tester.stats != nil ? String(format: "%.0f ms", tester.stats!.avg) : "—")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(qualityColor)
                    Spacer()
                    if tester.isRunning {
                        Text("\(tester.progress)/\(tester.total)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(Palette.dim)
                    }
                }

                if let s = tester.stats {
                    HStack(spacing: 8) {
                        miniStat("Min", String(format: "%.0f", s.min))
                        miniStat("Jitter", String(format: "%.0f", s.jitter))
                        miniStat("Max", String(format: "%.0f", s.max))
                    }
                    Text(tester.qualityText)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(qualityColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                ProgressView(value: tester.total == 0 ? 0 : Double(tester.progress) / Double(tester.total))
                    .tint(Palette.accent)

                Button {
                    tester.run(endpoint: endpoints[selected], count: 12)
                } label: {
                    Text(tester.isRunning ? "Đang đo…" : "Chạy 12 lần đo")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(tester.isRunning ? Palette.cardSoft : Palette.accent)
                        .foregroundColor(tester.isRunning ? Palette.dim : Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .disabled(tester.isRunning)
            }
        }
    }

    private func miniStat(_ name: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
            Text(name)
                .font(.system(size: 11))
                .foregroundColor(Palette.dim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Palette.cardSoft)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var samplesCard: some View {
        Group {
            if tester.samples.isEmpty {
                EmptyView()
            } else {
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("12 lần đo")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Palette.dim)
                        Text(tester.samples.map { String(format: "%.0f", $0) }.joined(separator: " · "))
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private var qualityColor: Color {
        switch tester.qualitySeverity {
        case 2: return Palette.bad
        case 1: return Palette.warn
        default: return Palette.accent
        }
    }
}
