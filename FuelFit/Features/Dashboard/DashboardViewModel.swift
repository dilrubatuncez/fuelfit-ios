import Foundation
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var todayMeals: [Meal] = []
    @Published var todayCard: MotivationCard?
    @Published var waterGlasses: Int = 0
    @Published var isLoadingMeals = false
    @Published var selectedMeal: Meal?
    @Published var consumedCalories: Double = 0
    @Published var consumedProtein: Double = 0
    @Published var consumedCarbs: Double = 0
    @Published var consumedFat: Double = 0
    @Published var steps: Int = 0
    @Published var activeCalories: Double = 0
    @Published var sleepHours: Double = 0
    @Published var healthDataAvailable = false
    @Published var streak: Int = 0

    let profile: UserProfile

    private let claude = ClaudeService()
    private let storage = StorageService()
    private let health = HealthKitService()

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 6..<12: return "GÜNAYDIIN"
        case 12..<18: return "İYİ ÖĞLELER"
        case 18..<22: return "İYİ AKŞAMLAR"
        default: return "İYİ GECELER"
        }
    }

    init(profile: UserProfile) {
        self.profile = profile
    }

    func loadDashboard() async {
        streak = storage.updateStreak()
        waterGlasses = storage.loadWaterIntake()
        loadCachedMeals()
        loadMotivationCard()
        await loadHealthData()
    }

    private func loadCachedMeals() {
        let meals = storage.loadMeals()
        todayMeals = meals
        recalculateTotals()
    }

    private func loadMotivationCard() {
        todayCard = MotivationCard.samples.randomElement()
        Task {
            if let quote = try? await claude.generateMotivationQuote(profile: profile) {
                todayCard = MotivationCard(quote: quote)
            }
        }
    }

    func generateDailyPlan() async {
        isLoadingMeals = true
        defer { isLoadingMeals = false }

        do {
            let meals = try await claude.generateDailyPlan(profile: profile, workoutTime: "18:00")
            todayMeals = meals
            storage.saveMeals(meals)
            recalculateTotals()
        } catch {
            // API yoksa kütüphaneden kişiselleştirilmiş öğünler çek
            todayMeals = libraryMeals()
            storage.saveMeals(todayMeals)
            recalculateTotals()
        }
    }

    private func recalculateTotals() {
        consumedCalories = todayMeals.reduce(0) { $0 + $1.calories }
        consumedProtein = todayMeals.reduce(0) { $0 + $1.protein }
        consumedCarbs = todayMeals.reduce(0) { $0 + $1.carbs }
        consumedFat = todayMeals.reduce(0) { $0 + $1.fat }
    }

    private func loadHealthData() async {
        healthDataAvailable = await health.requestPermission()
        if healthDataAvailable {
            await health.fetchTodayData()
            steps = health.stepsToday
            activeCalories = health.activeCaloriesToday
            sleepHours = health.sleepHoursLast
        }
    }

    private func libraryMeals() -> [Meal] {
        var meals: [Meal] = []

        // Profil bazlı gerçek kütüphaneden çek
        if let breakfast = NutritionLibrary.meals(for: profile, timing: .breakfast).first {
            meals.append(breakfast)
        }
        if let pre = NutritionLibrary.meals(for: profile, timing: .preWorkout).first {
            meals.append(pre)
        }
        if let intra = NutritionLibrary.meals(for: profile, timing: .intraWorkout).first {
            meals.append(intra)
        }
        if let post = NutritionLibrary.meals(for: profile, timing: .postWorkout).first {
            meals.append(post)
        }
        if let snack = NutritionLibrary.meals(for: profile, timing: .snack).first {
            meals.append(snack)
        }

        return meals
    }
}
