import Foundation

struct MealPlan: Identifiable, Codable {
    let id: UUID
    var date: Date
    var meals: [Meal]
    var totalCalories: Double { meals.reduce(0) { $0 + $1.calories } }
    var totalProtein: Double { meals.reduce(0) { $0 + $1.protein } }
    var totalCarbs: Double { meals.reduce(0) { $0 + $1.carbs } }
    var totalFat: Double { meals.reduce(0) { $0 + $1.fat } }

    init(id: UUID = UUID(), date: Date = Date(), meals: [Meal] = []) {
        self.id = id
        self.date = date
        self.meals = meals
    }
}

struct Meal: Identifiable, Codable {
    let id: UUID
    var timing: MealTiming
    var name: String
    var description: String
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var ingredients: [String]
    var preparationSteps: [String]
    var motivationText: String
    var plateDescription: String
    var imageURL: String?
    var archivedAt: Date?
    var isArchived: Bool

    init(
        id: UUID = UUID(),
        timing: MealTiming,
        name: String,
        description: String = "",
        calories: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        ingredients: [String] = [],
        preparationSteps: [String] = [],
        motivationText: String = "",
        plateDescription: String = "",
        imageURL: String? = nil,
        isArchived: Bool = false
    ) {
        self.id = id
        self.timing = timing
        self.name = name
        self.description = description
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.ingredients = ingredients
        self.preparationSteps = preparationSteps
        self.motivationText = motivationText
        self.plateDescription = plateDescription
        self.imageURL = imageURL
        self.archivedAt = nil
        self.isArchived = isArchived
    }
}

enum MealTiming: String, Codable, CaseIterable {
    case preWorkout = "Pre-Workout"
    case intraWorkout = "Intra-Workout"
    case postWorkout = "Post-Workout"
    case breakfast = "Kahvaltı"
    case lunch = "Öğle"
    case dinner = "Akşam"
    case snack = "Ara Öğün"

    var label: String { rawValue }

    var timeDescription: String {
        switch self {
        case .preWorkout: return "1.5–3 Saat Önce"
        case .intraWorkout: return "Antrenman Anı"
        case .postWorkout: return "İlk 30–45 dk"
        case .breakfast: return "Sabah"
        case .lunch: return "Öğle"
        case .dinner: return "Akşam"
        case .snack: return "Ara"
        }
    }

    var color: String {
        switch self {
        case .preWorkout: return "#c8a96e"
        case .intraWorkout: return "#d4695a"
        case .postWorkout: return "#7b6fa0"
        case .breakfast: return "#c8a96e"
        case .lunch: return "#2d3a2e"
        case .dinner: return "#7b6fa0"
        case .snack: return "#d4695a"
        }
    }

    var systemIcon: String {
        switch self {
        case .preWorkout: return "bolt.circle.fill"
        case .intraWorkout: return "flame.fill"
        case .postWorkout: return "arrow.clockwise.circle.fill"
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}
