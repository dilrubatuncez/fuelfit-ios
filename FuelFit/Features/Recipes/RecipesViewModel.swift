import Foundation

@MainActor
class RecipesViewModel: ObservableObject {
    @Published var recipes: [Meal] = []
    @Published var isGenerating = false
    @Published var selectedFilter: MealTiming?
    @Published var selectedTiming: MealTiming = .preWorkout

    let profile: UserProfile
    private let claude = ClaudeService()
    private let storage = StorageService()

    var filteredRecipes: [Meal] {
        guard let filter = selectedFilter else { return recipes }
        return recipes.filter { $0.timing == filter }
    }

    init(profile: UserProfile) {
        self.profile = profile
    }

    func loadSavedRecipes() async {
        // Önce kütüphaneden tüm öğün türlerini yükle
        var all: [Meal] = []
        for timing in MealTiming.allCases {
            all.append(contentsOf: NutritionLibrary.meals(for: profile, timing: timing))
        }
        // Arşivlenmiş tarifleri de ekle
        let archived = storage.loadArchive().map(\.meal)
        recipes = all + archived
    }

    func generateRecipe() async {
        isGenerating = true
        defer { isGenerating = false }

        do {
            let meal: Meal
            switch selectedTiming {
            case .preWorkout:
                meal = try await claude.generatePreWorkoutMeal(profile: profile, timeBeforeMinutes: 90)
            case .postWorkout:
                meal = try await claude.generatePostWorkoutMeal(profile: profile)
            case .breakfast:
                meal = try await claude.generatePreWorkoutMeal(profile: profile, timeBeforeMinutes: 120)
            default:
                meal = try await claude.generatePreWorkoutMeal(profile: profile, timeBeforeMinutes: 90)
            }
            recipes.insert(meal, at: 0)
        } catch ClaudeError.noApiKey {
            // Kütüphaneden farklı bir tarif ekle
            let existing = NutritionLibrary.meals(for: profile, timing: selectedTiming)
            if let random = existing.randomElement() {
                recipes.insert(random, at: 0)
            }
        } catch {
            // Zaten listelenmiş tarifler var
        }
    }

    func archiveMeal(_ meal: Meal) {
        let entry = ArchiveEntry(meal: meal)
        storage.saveArchiveEntry(entry)
    }
}
