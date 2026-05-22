import SwiftUI

// MARK: - Primary Button
struct FFButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyle = .primary

    enum ButtonStyle { case primary, secondary, ghost }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(FuelFitFont.label(14))
                .kerning(2)
                .textCase(.uppercase)
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(backgroundColor)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(borderColor, lineWidth: style == .ghost ? 1 : 0)
                )
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return .charcoal
        case .secondary: return .creamBase
        case .ghost: return .warmGold
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return .warmGold
        case .secondary: return .forestDark
        case .ghost: return .clear
        }
    }

    private var borderColor: Color {
        style == .ghost ? .warmGold.opacity(0.4) : .clear
    }
}

// MARK: - Card Container
struct FFCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(Color.forestDark)
            .cornerRadius(20)
    }
}

// MARK: - Macro Ring
struct MacroRingView: View {
    let calories: Double
    let maxCalories: Double
    let protein: Double
    let carbs: Double
    let fat: Double

    private var progress: Double { min(calories / maxCalories, 1.0) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.forestDark, lineWidth: 16)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [.warmGold, .activeCoral, .warmGold],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: progress)

            VStack(spacing: 4) {
                Text("\(Int(calories))")
                    .font(FuelFitFont.heading(32))
                    .foregroundColor(.creamBase)
                Text("kcal")
                    .font(FuelFitFont.label(11))
                    .foregroundColor(.warmGold)
            }
        }
        .frame(width: 160, height: 160)
    }
}

// MARK: - Streak Badge
struct StreakBadge: View {
    let days: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
                .foregroundColor(.activeCoral)
                .font(.system(size: 14))
            Text("\(days) GÜN")
                .font(FuelFitFont.label(12))
                .foregroundColor(.warmGold)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.forestDark)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.warmGold.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Water Tracker
struct WaterTrackerView: View {
    @Binding var current: Int
    let goal: Int = 8

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("SU TAKİBİ")
                    .labelStyle()
                Spacer()
                Text("\(current)/\(goal) bardak")
                    .font(FuelFitFont.caption())
                    .foregroundColor(.creamBase.opacity(0.6))
            }

            HStack(spacing: 6) {
                ForEach(0..<goal, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i < current ? Color.recoveryLav : Color.forestDark)
                        .frame(height: 8)
                        .onTapGesture {
                            current = i < current ? i : i + 1
                        }
                }
            }
        }
        .padding(16)
        .background(Color.charcoal.opacity(0.5))
        .cornerRadius(14)
    }
}

// MARK: - Timing Tag
struct TimingTag: View {
    let label: String
    let color: Color

    var body: some View {
        Text(label)
            .font(FuelFitFont.label(10))
            .foregroundColor(color)
            .kerning(1.5)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(color.opacity(0.12))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(color.opacity(0.35), lineWidth: 1)
            )
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .labelStyle()
            if let sub = subtitle {
                Text(sub)
                    .font(FuelFitFont.heading(20))
                    .foregroundColor(.creamBase)
            }
        }
    }
}
