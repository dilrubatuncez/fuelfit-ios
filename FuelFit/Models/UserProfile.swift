import Foundation

struct UserProfile: Codable {
    var name: String
    var heightCm: Double
    var weightKg: Double
    var gender: Gender
    var age: Int
    var workoutTypes: [WorkoutType]
    var weeklyFrequency: Int
    var goal: Goal
    var streakDays: Int
    var joinDate: Date

    enum Gender: String, Codable, CaseIterable {
        case male = "Erkek"
        case female = "Kadın"
        case other = "Diğer"
    }

    enum Goal: String, Codable, CaseIterable {
        case fatLoss = "Yağ Yakma"
        case muscleGain = "Kas Kazanma"
        case endurance = "Dayanıklılık"
        case performance = "Performans"
        case maintenance = "Forma Koruma"
    }

    var tdee: Double {
        let bmr: Double
        switch gender {
        case .male:
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * Double(age) + 5
        case .female:
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * Double(age) - 161
        case .other:
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * Double(age) - 78
        }
        let activityMultiplier = activityFactor
        return bmr * activityMultiplier
    }

    private var activityFactor: Double {
        switch weeklyFrequency {
        case 0...1: return 1.2
        case 2...3: return 1.375
        case 4...5: return 1.55
        case 6...7: return 1.725
        default: return 1.9
        }
    }

    var targetCalories: Double {
        switch goal {
        case .fatLoss: return tdee * 0.8
        case .muscleGain: return tdee * 1.1
        case .endurance: return tdee * 1.05
        case .performance: return tdee * 1.15
        case .maintenance: return tdee
        }
    }

    var proteinGrams: Double { weightKg * 2.2 }
    var carbGrams: Double {
        switch goal {
        case .fatLoss: return targetCalories * 0.35 / 4
        case .endurance: return targetCalories * 0.55 / 4
        default: return targetCalories * 0.45 / 4
        }
    }
    var fatGrams: Double { targetCalories * 0.25 / 9 }

    static let `default` = UserProfile(
        name: "Sporcu",
        heightCm: 175,
        weightKg: 75,
        gender: .male,
        age: 28,
        workoutTypes: [.strength],
        weeklyFrequency: 4,
        goal: .performance,
        streakDays: 0,
        joinDate: Date()
    )
}

enum WorkoutType: String, Codable, CaseIterable, Identifiable {
    case strength = "Güç"
    case endurance = "Dayanıklılık"
    case hiit = "HIIT"
    case yoga = "Yoga"
    case cardio = "Kardiyo"
    case mixed = "Karma"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .endurance: return "figure.run"
        case .hiit: return "bolt.fill"
        case .yoga: return "figure.mind.and.body"
        case .cardio: return "heart.fill"
        case .mixed: return "sparkles"
        }
    }

    var color: String {
        switch self {
        case .strength: return "#d4695a"
        case .endurance: return "#c8a96e"
        case .hiit: return "#7b6fa0"
        case .yoga: return "#2d3a2e"
        case .cardio: return "#d4695a"
        case .mixed: return "#c8a96e"
        }
    }
}
