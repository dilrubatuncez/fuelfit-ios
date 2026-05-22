import SwiftUI

struct DashboardView: View {
    @StateObject private var vm: DashboardViewModel
    @EnvironmentObject var appState: AppState

    init(profile: UserProfile) {
        _vm = StateObject(wrappedValue: DashboardViewModel(profile: profile))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Motivation Card
                if let card = vm.todayCard {
                    MotivationCardWidget(card: card)
                }

                // Macros Ring
                macroSection

                // Today's Meals
                mealsSection

                // Water
                WaterTrackerView(current: $vm.waterGlasses)
                    .padding(.horizontal, 20)

                // HealthKit Stats
                if vm.healthDataAvailable {
                    healthSection
                }

                Spacer(minLength: 100)
            }
        }
        .background(Color.charcoal.ignoresSafeArea())
        .task { await vm.loadDashboard() }
        .refreshable { await vm.loadDashboard() }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vm.greeting)
                    .font(FuelFitFont.label(12))
                    .foregroundColor(.warmGold)
                Text(vm.profile.name)
                    .font(FuelFitFont.heading(26))
                    .foregroundColor(.creamBase)
            }
            Spacer()
            StreakBadge(days: vm.streak)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    // MARK: - Macro Ring
    private var macroSection: some View {
        FFCard {
            HStack(spacing: 24) {
                MacroRingView(
                    calories: vm.consumedCalories,
                    maxCalories: vm.profile.targetCalories,
                    protein: vm.profile.proteinGrams,
                    carbs: vm.profile.carbGrams,
                    fat: vm.profile.fatGrams
                )

                VStack(alignment: .leading, spacing: 14) {
                    MacroRow(label: "PROTEİN", value: vm.consumedProtein, target: vm.profile.proteinGrams, unit: "g", color: .activeCoral)
                    MacroRow(label: "KARB", value: vm.consumedCarbs, target: vm.profile.carbGrams, unit: "g", color: .warmGold)
                    MacroRow(label: "YAĞ", value: vm.consumedFat, target: vm.profile.fatGrams, unit: "g", color: .recoveryLav)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Meals
    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("BUGÜNÜN PLANI", subtitle: "Öğünler")
                .padding(.horizontal, 20)

            if vm.isLoadingMeals {
                LoadingCard()
                    .padding(.horizontal, 20)
            } else if vm.todayMeals.isEmpty {
                EmptyMealsCard {
                    Task { await vm.generateDailyPlan() }
                }
                .padding(.horizontal, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(vm.todayMeals) { meal in
                            MealCard(meal: meal)
                                .onTapGesture {
                                    vm.selectedMeal = meal
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .sheet(item: $vm.selectedMeal) { meal in
            MealDetailSheet(meal: meal, profile: vm.profile)
        }
    }

    // MARK: - Health
    private var healthSection: some View {
        HStack(spacing: 12) {
            HealthStat(icon: "figure.walk", label: "ADIM", value: "\(vm.steps)")
            HealthStat(icon: "flame.fill", label: "AKTİF KAL", value: "\(Int(vm.activeCalories))")
            HealthStat(icon: "moon.zzz.fill", label: "UYKU", value: String(format: "%.1f sa", vm.sleepHours))
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Supporting Views

private struct MacroRow: View {
    let label: String
    let value: Double
    let target: Double
    let unit: String
    let color: Color

    private var progress: Double { min(value / max(target, 1), 1.0) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(FuelFitFont.caption(10))
                    .foregroundColor(.creamBase.opacity(0.5))
                Spacer()
                Text("\(Int(value))/\(Int(target))\(unit)")
                    .font(FuelFitFont.caption(10))
                    .foregroundColor(.creamBase.opacity(0.7))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.charcoal.opacity(0.5)).frame(height: 4)
                    Capsule().fill(color).frame(width: geo.size.width * progress, height: 4)
                        .animation(.easeInOut, value: progress)
                }
            }
            .frame(height: 4)
        }
    }
}

struct MealCard: View {
    let meal: Meal

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: meal.timing.systemIcon)
                    .foregroundColor(Color(hex: meal.timing.color))
                    .font(.system(size: 16))
                Spacer()
                TimingTag(label: meal.timing.timeDescription, color: Color(hex: meal.timing.color))
            }

            Spacer()

            Text(meal.name)
                .font(FuelFitFont.heading(16))
                .foregroundColor(.creamBase)
                .lineLimit(2)

            HStack {
                Text("\(Int(meal.calories)) kcal")
                    .font(FuelFitFont.label(11))
                    .foregroundColor(.warmGold)
                Spacer()
                Text("P:\(Int(meal.protein))g")
                    .font(FuelFitFont.caption(10))
                    .foregroundColor(.activeCoral.opacity(0.8))
            }
        }
        .padding(16)
        .frame(width: 170, height: 160)
        .background(Color.forestDark)
        .cornerRadius(18)
    }
}

private struct MotivationCardWidget: View {
    let card: MotivationCard

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color.forestDark, Color.charcoal],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.warmGold.opacity(0.15), lineWidth: 1)
                )

            VStack(spacing: 12) {
                Text("\u{201C}")
                    .font(.custom("Georgia", size: 48).italic())
                    .foregroundColor(.warmGold.opacity(0.4))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, -24)

                Text(card.quote)
                    .font(.custom("Georgia", size: 18).italic())
                    .foregroundColor(.creamBase)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, 8)

                Text("— \(card.author)")
                    .font(FuelFitFont.label(11))
                    .foregroundColor(.warmGold.opacity(0.7))
            }
            .padding(24)
        }
        .padding(.horizontal, 20)
    }
}

private struct LoadingCard: View {
    var body: some View {
        HStack(spacing: 12) {
            ProgressView().tint(.warmGold)
            Text("Plan hazırlanıyor...")
                .font(FuelFitFont.body())
                .foregroundColor(.creamBase.opacity(0.6))
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.forestDark)
        .cornerRadius(18)
    }
}

private struct EmptyMealsCard: View {
    let onGenerate: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 36))
                .foregroundColor(.warmGold.opacity(0.5))
            Text("Bugün için plan oluşturulsun mu?")
                .font(FuelFitFont.body())
                .foregroundColor(.creamBase.opacity(0.7))
            FFButton(title: "AI İLE PLAN OLUŞTUR", action: onGenerate)
        }
        .padding(24)
        .background(Color.forestDark)
        .cornerRadius(18)
    }
}

private struct HealthStat: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(.warmGold)
                .font(.system(size: 18))
            Text(value)
                .font(FuelFitFont.heading(16))
                .foregroundColor(.creamBase)
            Text(label)
                .font(FuelFitFont.caption(9))
                .foregroundColor(.creamBase.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.forestDark)
        .cornerRadius(14)
    }
}
