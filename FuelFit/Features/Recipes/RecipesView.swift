import SwiftUI
import PhotosUI

struct RecipesView: View {
    let profile: UserProfile
    @StateObject private var vm: RecipesViewModel

    init(profile: UserProfile) {
        self.profile = profile
        _vm = StateObject(wrappedValue: RecipesViewModel(profile: profile))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("TARİFLER")
                        .labelStyle()
                        .padding(.horizontal, 20)
                    Text("AI destekli tabak önerileri")
                        .font(FuelFitFont.heading(22))
                        .foregroundColor(.creamBase)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 8)

                // Filter by timing
                timingFilter

                // Generate new recipe
                generateSection

                // Recipe List
                if vm.recipes.isEmpty && !vm.isGenerating {
                    EmptyRecipeView { Task { await vm.generateRecipe() } }
                        .padding(.horizontal, 20)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(vm.filteredRecipes) { meal in
                            RecipeRow(meal: meal, onArchive: {
                                vm.archiveMeal(meal)
                            })
                            .padding(.horizontal, 20)
                        }
                    }
                }

                Spacer(minLength: 100)
            }
        }
        .background(Color.charcoal.ignoresSafeArea())
        .task { await vm.loadSavedRecipes() }
    }

    // MARK: - Timing Filter
    private var timingFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "TÜMÜ", isSelected: vm.selectedFilter == nil) {
                    vm.selectedFilter = nil
                }
                ForEach(MealTiming.allCases, id: \.self) { timing in
                    FilterChip(
                        label: timing.label,
                        isSelected: vm.selectedFilter == timing,
                        color: Color(hex: timing.color)
                    ) {
                        vm.selectedFilter = timing
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Generate
    private var generateSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach([MealTiming.preWorkout, .postWorkout, .breakfast], id: \.self) { timing in
                    Button {
                        vm.selectedTiming = timing
                        Task { await vm.generateRecipe() }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: timing.systemIcon)
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: timing.color))
                            Text(timing.label)
                                .font(FuelFitFont.caption(9))
                                .foregroundColor(.creamBase.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.forestDark)
                        .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal, 20)

            if vm.isGenerating {
                HStack {
                    ProgressView().tint(.warmGold)
                    Text("Tarif oluşturuluyor...")
                        .font(FuelFitFont.body())
                        .foregroundColor(.creamBase.opacity(0.6))
                }
                .padding()
            }
        }
    }
}

// MARK: - Recipe Row
struct RecipeRow: View {
    let meal: Meal
    let onArchive: () -> Void
    @State private var showDetail = false

    var body: some View {
        Button { showDetail = true } label: {
            HStack(spacing: 16) {
                // Icon placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: meal.timing.color).opacity(0.15))
                        .frame(width: 72, height: 72)
                    Image(systemName: meal.timing.systemIcon)
                        .font(.system(size: 28))
                        .foregroundColor(Color(hex: meal.timing.color))
                }

                VStack(alignment: .leading, spacing: 6) {
                    TimingTag(label: meal.timing.label, color: Color(hex: meal.timing.color))
                    Text(meal.name)
                        .font(FuelFitFont.heading(17))
                        .foregroundColor(.creamBase)
                        .lineLimit(2)
                    HStack(spacing: 12) {
                        Text("\(Int(meal.calories)) kcal")
                            .font(FuelFitFont.caption())
                            .foregroundColor(.warmGold)
                        Text("P\(Int(meal.protein))g  C\(Int(meal.carbs))g  F\(Int(meal.fat))g")
                            .font(FuelFitFont.caption())
                            .foregroundColor(.creamBase.opacity(0.4))
                    }
                }

                Spacer()

                Button(action: onArchive) {
                    Image(systemName: "archivebox.fill")
                        .foregroundColor(.warmGold.opacity(0.6))
                        .font(.system(size: 18))
                        .padding(10)
                        .background(Color.charcoal.opacity(0.5))
                        .clipShape(Circle())
                }
            }
            .padding(16)
            .background(Color.forestDark)
            .cornerRadius(18)
        }
        .sheet(isPresented: $showDetail) {
            MealDetailSheet(meal: meal, profile: AppState.shared.userProfile ?? .default)
        }
    }
}

// MARK: - Supporting

private struct FilterChip: View {
    let label: String
    let isSelected: Bool
    var color: Color = .warmGold
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(FuelFitFont.label(10))
                .foregroundColor(isSelected ? .charcoal : .creamBase.opacity(0.6))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? color : Color.forestDark)
                .cornerRadius(20)
        }
    }
}

private struct EmptyRecipeView: View {
    let onGenerate: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "fork.knife")
                .font(.system(size: 44))
                .foregroundColor(.warmGold.opacity(0.4))
            Text("Henüz tarif yok")
                .font(FuelFitFont.heading(20))
                .foregroundColor(.creamBase.opacity(0.6))
            Text("AI ile kişiselleştirilmiş tarifler oluştur")
                .font(FuelFitFont.body())
                .foregroundColor(.creamBase.opacity(0.4))
            FFButton(title: "İLK TARİFİ OLUŞTUR", action: onGenerate)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(Color.forestDark)
        .cornerRadius(20)
    }
}
