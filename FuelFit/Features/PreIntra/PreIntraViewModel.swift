import Foundation
import SwiftUI

enum PreIntraPhase: String, CaseIterable {
    case pre = "Pre-Workout"
    case intra = "Intra"
    case post = "Post-Workout"

    var icon: String {
        switch self {
        case .pre: return "bolt.circle.fill"
        case .intra: return "flame.fill"
        case .post: return "arrow.clockwise.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .pre: return .warmGold
        case .intra: return .activeCoral
        case .post: return .recoveryLav
        }
    }

    var guideTitle: String {
        switch self {
        case .pre: return "PRE-WORKOUT KURALI"
        case .intra: return "INTRA-WORKOUT KURALI"
        case .post: return "POST-WORKOUT KURALI"
        }
    }

    var guideText: String {
        switch self {
        case .pre:
            return "Kompleks karbonhidrat + orta düzey protein. Yüksek yağ ve lif içeren gıdalardan kaçın — sindirimi yavaşlatır. Yağ yakma antrenmanında 30-45 dk öncesi daha hafif öğün tercih et."
        case .intra:
            return "60 dakika altı antrenman: sadece su. 60-90 dk arası: elektrolit + hızlı karbonhidrat (muz, tarih). 90 dakika üzeri: BCAA veya muz + hurma kombinasyonu."
        case .post:
            return "İlk 30-45 dakika kritik pencere. Hızlı protein + basit karbonhidrat. Whey + muz veya pirinç keki + yumurta idealdir. Bu pencerede yağ absorpsiyonu yavaşlatır — önce protein al."
        }
    }
}

@MainActor
class PreIntraViewModel: ObservableObject {
    @Published var selectedPhase: PreIntraPhase = .pre
    @Published var timeBeforeMinutes: Int = 90
    @Published var durationMinutes: Int = 60
    @Published var isLoading = false
    @Published var generatedMeal: Meal?
    @Published var intraText: String?

    let profile: UserProfile
    private let claude = ClaudeService()

    init(profile: UserProfile) {
        self.profile = profile
    }

    func generate() async {
        isLoading = true
        generatedMeal = nil
        intraText = nil
        defer { isLoading = false }

        do {
            switch selectedPhase {
            case .pre:
                generatedMeal = try await claude.generatePreWorkoutMeal(profile: profile, timeBeforeMinutes: timeBeforeMinutes)
            case .intra:
                intraText = try await claude.generateIntraNutrition(profile: profile, durationMinutes: durationMinutes)
            case .post:
                generatedMeal = try await claude.generatePostWorkoutMeal(profile: profile)
            }
        } catch ClaudeError.noApiKey {
            // API anahtarı yok — kütüphaneden göster
            switch selectedPhase {
            case .pre:
                let meals = NutritionLibrary.meals(for: profile, timing: .preWorkout)
                generatedMeal = meals.randomElement()
            case .post:
                let meals = NutritionLibrary.meals(for: profile, timing: .postWorkout)
                generatedMeal = meals.randomElement()
            case .intra:
                intraText = intraGuideText()
            }
        } catch {
            intraText = "Bağlantı hatası. İnternet bağlantını kontrol et."
        }
    }

    private func intraGuideText() -> String {
        let w = profile.weightKg
        let type = profile.workoutTypes.map(\.rawValue).joined(separator: "/")

        return """
        \(Int(w))kg \(type) sporcusu için antrenman anı protokolü:

        ⏱ 60 dakika altı:
        Sadece su. \(String(format: "%.0f", w * 7))–\(String(format: "%.0f", w * 10))ml/saat. Elektrolit veya besin almana gerek yok — karaciğer glikojen deposun yeterli.

        ⏱ 60–90 dakika:
        Elektrolit + hızlı karbonhidrat. Ev yapımı izotonik: 500ml su + 1 tatlı kaşığı bal + bir tutam tuz + yarım limon. 45. dakikada iç. Veya muz yarım.

        ⏱ 90 dakika üzeri:
        BCAA veya muz + hurma kombinasyonu. \(Int(w / 10)) adet hurma + yarım muz 60. dakikada. Kas yıkımını önlemek için amino asit şart. Hızlı sindirilen kaynak seç — protein tozu değil.

        🚫 Yapma:
        Yüksek yağlı veya lifli yiyecek. Mide kanlamayı artırır, performansı düşürür.

        Bu bilgiler \(Int(w))kg ağırlığın ve \(type) antrenmanın için hesaplanmış.
        """
    }
}
