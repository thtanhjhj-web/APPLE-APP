import SwiftUI

struct CheckItem: Identifiable {
    let id: String
    let text: String
    let detail: String
}

struct CheckGroup: Identifiable {
    let id: String
    let title: String
    let icon: String
    let items: [CheckItem]
}

struct ChecklistView: View {
    @State private var checks: [String: Bool] = [:]

    private let groups: [CheckGroup] = [
        CheckGroup(id: "ios", title: "Cài đặt iOS", icon: "gearshape", items: [
            CheckItem(id: "lowpower", text: "Tắt Low Power Mode", detail: "Cài đặt → Pin → Low Power Mode = Tắt"),
            CheckItem(id: "framelimit", text: "Tắt Giới hạn tốc độ khung hình", detail: "Cài đặt → Trợ năng → Chuyển động → gạt TẮT"),
            CheckItem(id: "motion", text: "Bật Giảm chuyển động", detail: "Cài đặt → Trợ năng → Chuyển động → Giảm chuyển động = Bật"),
            CheckItem(id: "transparency", text: "Bật Giảm độ trong suốt", detail: "Cài đặt → Trợ năng → Hiển thị & cỡ chữ → Giảm độ trong suốt"),
            CheckItem(id: "bgrefresh", text: "Tắt Background App Refresh", detail: "Cài đặt → Cài đặt chung → làm mới app chạy nền = Tắt"),
            CheckItem(id: "autoupdate", text: "Tắt tự động cập nhật app", detail: "Cài đặt → App Store → Tự động tải về = Tắt"),
            CheckItem(id: "haptic", text: "Haptic Touch = Nhanh", detail: "Cài đặt → Trợ năng → Chạm → Haptic Touch → Nhanh"),
            CheckItem(id: "backtap", text: "Tắt Back Tap và Shake to Undo", detail: "Tránh chạm nhầm khi đang kéo tâm"),
            CheckItem(id: "storage", text: "Giữ trống trên 15 GB", detail: "Cài đặt → Cài đặt chung → Dung lượng iPhone")
        ]),
        CheckGroup(id: "game", title: "Trong Free Fire", icon: "gamecontroller", items: [
            CheckItem(id: "smooth", text: "Graphics = Smooth / Mượt", detail: "Đừng để High/Ultra, đổi lấy FPS"),
            CheckItem(id: "fps", text: "FPS = High hoặc Ultra", detail: "FPS quan trọng hơn đồ hoạ đẹp"),
            CheckItem(id: "shadows", text: "Tắt bóng đổ + khử răng cưa", detail: "Mỗi thứ bật thêm là một ít FPS mất đi"),
            CheckItem(id: "autoaim", text: "Tắt Auto Aim", detail: "Nó kéo tâm vào thân, vừa lệch đầu vừa tốn xử lý"),
            CheckItem(id: "aimprecision", text: "Bật Aim Precision", detail: "Giúp kéo tâm ổn định hơn khi tap đầu"),
            CheckItem(id: "hud", text: "HUD 4 ngón: trỏ trái bắn, trỏ phải kéo tâm", detail: "Kéo tâm bằng ngón trỏ ăn đầu nhiều hơn ngón cái"),
            CheckItem(id: "sens", text: "Đã chốt một bộ sens và không đổi", detail: "Đổi liên tục là lý do tay không đều"),
            CheckItem(id: "ping", text: "Đã kiểm tra ping trong tab Ping", detail: "Ping nhảy loạn = lỗi mạng, không phải máy")
        ]),
        CheckGroup(id: "device", title: "Thiết bị & nhiệt", icon: "thermometer.medium", items: [
            CheckItem(id: "case", text: "Tháo ốp lưng khi chơi", detail: "Ốp giữ nhiệt, nhiệt lên là throttle"),
            CheckItem(id: "charge", text: "Không vừa sạc vừa chơi", detail: "Sạc + game = nhiệt gấp đôi"),
            CheckItem(id: "restart", text: "Khởi động lại máy trước khi đấu giải", detail: "Máy chạy liên tục nhiều ngày là RAM đầy"),
            CheckItem(id: "brightness", text: "Độ sáng khoảng 60%", detail: "Màn sáng max là nguồn nhiệt lớn"),
            CheckItem(id: "cool", text: "Chơi ở chỗ mát / có quạt", detail: "Ngoài nắng thì không phần mềm nào cứu được")
        ])
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Palette.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(groups) { group in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: group.icon)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Palette.accent)
                                    Text(group.title)
                                        .font(.system(size: 14, weight: .semibold))
                                    Spacer()
                                    Text("\(doneCount(group))/\(group.items.count)")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(Palette.dim)
                                }
                                .padding(.horizontal, 4)

                                VStack(spacing: 8) {
                                    ForEach(group.items) { item in
                                        CheckRow(item: item,
                                                 isOn: Binding(
                                                    get: { checks[item.id] ?? false },
                                                    set: { newValue in
                                                        checks[item.id] = newValue
                                                        UserDefaults.standard.set(newValue, forKey: "chk." + item.id)
                                                    }
                                                 ))
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Checklist")
            .onAppear(perform: loadChecks)
        }
        .navigationViewStyle(.stack)
    }

    private func loadChecks() {
        var result: [String: Bool] = [:]
        for group in groups {
            for item in group.items {
                result[item.id] = UserDefaults.standard.bool(forKey: "chk." + item.id)
            }
        }
        checks = result
    }

    private func doneCount(_ group: CheckGroup) -> Int {
        group.items.reduce(0) { partial, item in
            partial + ((checks[item.id] ?? false) ? 1 : 0)
        }
    }
}

struct CheckRow: View {
    let item: CheckItem
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isOn ? Palette.accent : Palette.dim)
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.text)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(isOn ? Palette.dim : .white)
                        .multilineTextAlignment(.leading)
                    Text(item.detail)
                        .font(.system(size: 12))
                        .foregroundColor(Palette.dim)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
