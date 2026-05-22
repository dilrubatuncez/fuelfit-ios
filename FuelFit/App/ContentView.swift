import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: Int = 0

    var body: some View {
        if !appState.isOnboardingComplete {
            OnboardingView(isComplete: Binding(
                get: { appState.isOnboardingComplete },
                set: { if $0 { appState.completeOnboarding() } }
            ))
        } else if let profile = appState.userProfile {
            mainTabView(profile: profile)
        }
    }

    private func mainTabView(profile: UserProfile) -> some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView(profile: profile)
                    .tag(0)

                PreIntraView(profile: profile)
                    .tag(1)

                RecipesView(profile: profile)
                    .tag(2)

                ArchiveView()
                    .tag(3)

                SettingsView()
                    .tag(4)
            }

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Int

    private let items: [(icon: String, label: String)] = [
        ("house.fill", "Plan"),
        ("bolt.fill", "Antrenman"),
        ("fork.knife", "Tarifler"),
        ("archivebox.fill", "Arşiv"),
        ("person.fill", "Profil")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedTab = i }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: items[i].icon)
                            .font(.system(size: selectedTab == i ? 22 : 18, weight: selectedTab == i ? .bold : .regular))
                            .foregroundColor(selectedTab == i ? .warmGold : .creamBase.opacity(0.35))

                        Text(items[i].label)
                            .font(FuelFitFont.caption(9))
                            .foregroundColor(selectedTab == i ? .warmGold : .creamBase.opacity(0.3))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .scaleEffect(selectedTab == i ? 1.08 : 1.0)
                .animation(.spring(response: 0.3), value: selectedTab)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
        .background(
            Color.forestDark
                .cornerRadius(24, corners: [.topLeft, .topRight])
                .shadow(color: .black.opacity(0.3), radius: 20, y: -4)
        )
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
