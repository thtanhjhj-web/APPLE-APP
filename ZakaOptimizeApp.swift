import SwiftUI
import UIKit

@main
struct ZakaOptimizeApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @StateObject private var monitor = DeviceMonitor()

    var body: some View {
        TabView {
            DashboardView()
                .environmentObject(monitor)
                .tabItem { Label("Máy", systemImage: "speedometer") }

            PingView()
                .tabItem { Label("Ping", systemImage: "wifi") }

            SensView()
                .tabItem { Label("Sens", systemImage: "slider.horizontal.3") }

            TrainView()
                .tabItem { Label("Luyện", systemImage: "timer") }

            ChecklistView()
                .tabItem { Label("Checklist", systemImage: "checklist") }
        }
        .tint(Palette.accent)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Palette.card)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

enum Palette {
    static let bg = Color(red: 0.035, green: 0.045, blue: 0.070)
    static let card = Color(red: 0.090, green: 0.105, blue: 0.145)
    static let cardSoft = Color(red: 0.130, green: 0.150, blue: 0.200)
    static let accent = Color(red: 0.35, green: 0.86, blue: 0.66)
    static let warn = Color(red: 1.00, green: 0.74, blue: 0.30)
    static let bad = Color(red: 1.00, green: 0.38, blue: 0.38)
    static let dim = Color.white.opacity(0.55)
    static let faint = Color.white.opacity(0.08)
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(Palette.dim)
            .padding(.horizontal, 4)
    }
}
