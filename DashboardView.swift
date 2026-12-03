import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var monitor: DeviceMonitor

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationView {
            ZStack {
                Palette.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        scoreCard
                        SectionTitle(text: "Trạng thái máy")
                        infoGrid
                        SectionTitle(text: "Cần xử lý")
                        issuesSection
                        Text("Mở app này khoảng 30 giây trước khi vào Free Fire để số liệu là mới nhất. App không chạm vào FF nên không ảnh hưởng tài khoản.")
                            .font(.footnote)
                            .foregroundColor(Palette.dim)
                            .padding(.horizontal, 4)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Zaka Optimize")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        monitor.refresh()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private var scoreColor: Color {
        if monitor.score >= 80 { return Palette.accent }
        if monitor.score >= 55 { return Palette.warn }
        return Palette.bad
    }

    private var scoreTitle: String {
        if monitor.score >= 80 { return "Máy sẵn sàng vào trận" }
        if monitor.score >= 55 { return "Có vài thứ đang bóp FPS" }
        return "Đang có điểm nghẽn nặng"
    }

    private var scoreCard: some View {
        Card {
            HStack(spacing: 18) {
                ZStack {
                    Circle()
                        .stroke(Palette.faint, lineWidth: 12)
                    Circle()
                        .trim(from: 0, to: CGFloat(monitor.score) / 100.0)
                        .stroke(scoreColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.5), value: monitor.score)
                    VStack(spacing: 0) {
                        Text("\(monitor.score)")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(scoreColor)
                        Text("/ 100")
                            .font(.system(size: 11))
                            .foregroundColor(Palette.dim)
                    }
                }
                .frame(width: 108, height: 108)

                VStack(alignment: .leading, spacing: 6) {
                    Text(scoreTitle)
                        .font(.system(size: 16, weight: .semibold))
                    Text(monitor.modelName)
                        .font(.subheadline)
                        .foregroundColor(Palette.dim)
                    Text("iOS \(monitor.iosVersion)")
                        .font(.caption)
                        .foregroundColor(Palette.dim)
                    Text(monitor.screenInfo)
                        .font(.caption)
                        .foregroundColor(Palette.dim)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var infoGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            StatTile(title: "Nhiệt độ",
                     value: monitor.thermalText,
                     icon: "thermometer.medium",
                     severity: monitor.thermalSeverity)
            StatTile(title: "Pin",
                     value: monitor.batteryPercent >= 0 ? "\(monitor.batteryPercent)%" : "—",
                     icon: "battery.75",
                     severity: monitor.batteryPercent >= 0 && monitor.batteryPercent < 20 ? 1 : 0)
            StatTile(title: "Low Power Mode",
                     value: monitor.lowPower ? "BẬT" : "Tắt",
                     icon: "bolt.slash",
                     severity: monitor.lowPower ? 2 : 0)
            StatTile(title: "Tần số quét",
                     value: "\(monitor.maxRefresh) Hz",
                     icon: "waveform.path",
                     severity: monitor.maxRefresh > 60 ? 0 : 1)
            StatTile(title: "Trống",
                     value: String(format: "%.1f GB", monitor.freeGB),
                     icon: "internaldrive",
                     severity: monitor.freeGB < 5 ? 2 : (monitor.freeGB < 10 ? 1 : 0))
            StatTile(title: "Refresh nền",
                     value: monitor.backgroundRefresh,
                     icon: "arrow.triangle.2.circlepath",
                     severity: monitor.backgroundRefresh == "Đang bật" ? 1 : 0)
        }
    }

    private var issuesSection: some View {
        VStack(spacing: 10) {
            ForEach(monitor.issues) { issue in
                Card {
                    HStack(alignment: .top, spacing: 12) {
                        Circle()
                            .fill(color(for: issue.severity))
                            .frame(width: 9, height: 9)
                            .padding(.top, 6)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(issue.title)
                                .font(.system(size: 15, weight: .semibold))
                            Text(issue.detail)
                                .font(.system(size: 13))
                                .foregroundColor(Palette.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    private func color(for severity: Int) -> Color {
        switch severity {
        case 2: return Palette.bad
        case 1: return Palette.warn
        default: return Palette.accent
        }
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let icon: String
    let severity: Int

    private var tint: Color {
        switch severity {
        case 2: return Palette.bad
        case 1: return Palette.warn
        default: return Palette.accent
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(tint)
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Palette.dim)
                Spacer(minLength: 0)
            }
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
