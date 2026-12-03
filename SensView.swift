import SwiftUI

struct SensView: View {
    @State private var fingers: Int = 4
    @State private var weapon: Int = 0
    @State private var scale: Double = 1.0

    private let fingerOptions = [2, 3, 4, 5]
    private let weaponOptions = ["AR / Súng trường", "SMG (MP40, UMP)", "Shotgun (M1887, M1014)", "Sniper / AWM"]

    var body: some View {
        NavigationView {
            ZStack {
                Palette.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        setupCard
                        resultCard
                        Text("Quan trọng hơn cả con số: chọn MỘT bộ rồi giữ nguyên 2–3 tuần. Đổi sens liên tục là lý do số 1 khiến tay không đều, không phải sens sai.")
                            .font(.footnote)
                            .foregroundColor(Palette.dim)
                            .padding(.horizontal, 4)
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Bộ Sens")
        }
        .navigationViewStyle(.stack)
    }

    private var setupCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bạn chơi mấy ngón")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Palette.dim)
                    HStack(spacing: 8) {
                        ForEach(fingerOptions, id: \.self) { n in
                            Button {
                                fingers = n
                            } label: {
                                Text("\(n)")
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(fingers == n ? Palette.accent : Palette.cardSoft)
                                    .foregroundColor(fingers == n ? Color.black : .white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Súng chủ lực")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Palette.dim)
                    ForEach(0..<weaponOptions.count, id: \.self) { i in
                        Button {
                            weapon = i
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: weapon == i ? "largecircle.fill.circle" : "circle")
                                    .foregroundColor(weapon == i ? Palette.accent : Palette.dim)
                                Text(weaponOptions[i])
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Tinh chỉnh")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Palette.dim)
                        Spacer()
                        Text(String(format: "%+.0f%%", (scale - 1.0) * 100))
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(Palette.accent)
                    }
                    Slider(value: $scale, in: 0.85...1.15, step: 0.01)
                        .tint(Palette.accent)
                }
            }
        }
    }

    private var resultCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Bộ số gợi ý")
                    .font(.system(size: 15, weight: .semibold))
                Text("\(fingers) ngón · \(weaponOptions[weapon])")
                    .font(.system(size: 12))
                    .foregroundColor(Palette.dim)

                row("General", value("general"))
                row("Red Dot", value("redDot"))
                row("2x Scope", value("x2"))
                row("4x Scope", value("x4"))
                row("AWM Scope", value("awm"))
                row("Free Look", value("freeLook"))
            }
        }
    }

    private func row(_ name: String, _ val: Int) -> some View {
        HStack {
            Text(name)
                .font(.system(size: 14))
                .foregroundColor(.white)
            Spacer()
            Text("\(val)")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Palette.accent)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 12)
        .background(Palette.cardSoft)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func value(_ key: String) -> Int {
        var general = 100.0 - Double(fingers - 2) * 6.0
        switch weapon {
        case 1: general += 4
        case 2: general -= 6
        case 3: general -= 2
        default: break
        }
        general *= scale

        let raw: Double
        switch key {
        case "general": raw = general
        case "redDot": raw = general + 2
        case "x2": raw = general - 12
        case "x4": raw = general - 28
        case "awm": raw = general - 50
        default: raw = general - 20
        }
        return max(5, min(100, Int(raw.rounded())))
    }
}
