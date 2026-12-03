import SwiftUI
import UIKit
import Combine

struct TrainView: View {
    struct Phase {
        let name: String
        let seconds: Int
        let hint: String
    }

    private let phases: [Phase] = [
        Phase(name: "Khởi động tay", seconds: 60,
              hint: "Xoay cổ tay, gập duỗi ngón 30 giây mỗi bên. Đừng vào trận với tay nguội."),
        Phase(name: "Tap đầu", seconds: 240,
              hint: "Vào training, đứng xa 15–20m. Chỉ tap đầu, không spray. Bắn chậm mà đúng, đừng bắn nhanh mà trượt."),
        Phase(name: "Pre-aim", seconds: 180,
              hint: "Giữ tâm ngang tầm đầu khi di chuyển, đừng dí tâm xuống đất. Tưởng tượng đường ngang cổ đối thủ."),
        Phase(name: "Nghỉ + giãn tay", seconds: 120,
              hint: "Buông máy, giãn ngón cái và ngón trỏ. Nghỉ đúng 2 phút thì set sau tay mới còn nhanh.")
    ]

    @State private var index: Int = 0
    @State private var left: Int = 60
    @State private var running: Bool = false
    @State private var finished: Bool = false

    private let ticker = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationView {
            ZStack {
                Palette.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        timerCard
                        phasesCard
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Luyện 10 phút")
            .onReceive(ticker) { _ in
                guard running else { return }
                if left > 1 {
                    left -= 1
                } else {
                    advance()
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private var timerCard: some View {
        Card {
            VStack(spacing: 16) {
                Text(finished ? "Xong bài hôm nay" : phases[index].name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(finished ? Palette.accent : .white)

                Text(timeString(left))
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(left <= 10 && running ? Palette.warn : .white)
                    .monospacedDigit()

                Text(finished ? "Nghỉ tay, mai làm lại. Đều đặn 10 phút/ngày ăn hơn cày 3 tiếng một lần." : phases[index].hint)
                    .font(.system(size: 13))
                    .foregroundColor(Palette.dim)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)

                HStack(spacing: 10) {
                    Button {
                        toggle()
                    } label: {
                        Text(running ? "Tạm dừng" : (finished ? "Làm lại" : "Bắt đầu"))
                            .font(.system(size: 15, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Palette.accent)
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Button {
                        reset()
                    } label: {
                        Text("Reset")
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 90)
                            .padding(.vertical, 12)
                            .background(Palette.cardSoft)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
    }

    private var phasesCard: some View {
        VStack(spacing: 10) {
            ForEach(0..<phases.count, id: \.self) { i in
                Card {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(i == index && !finished ? Palette.accent : Palette.cardSoft)
                                .frame(width: 26, height: 26)
                            Text("\(i + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(i == index && !finished ? .black : Palette.dim)
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(phases[i].name)
                                .font(.system(size: 14, weight: .semibold))
                            Text("\(phases[i].seconds / 60) phút")
                                .font(.system(size: 12))
                                .foregroundColor(Palette.dim)
                        }
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func toggle() {
        if finished {
            reset()
            running = true
            return
        }
        running.toggle()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func reset() {
        running = false
        finished = false
        index = 0
        left = phases[0].seconds
    }

    private func advance() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        if index + 1 < phases.count {
            index += 1
            left = phases[index].seconds
        } else {
            running = false
            finished = true
            left = 0
        }
    }
}
