import Foundation
import SwiftUI

@MainActor
class AppState: ObservableObject {
    static let shared = AppState()

    @Published var userProfile: UserProfile?
    @Published var isOnboardingComplete: Bool = false
    @Published var apiKey: String = ""
    @Published var streakDays: Int = 0

    private let storage = StorageService()

    init() {
        load()
    }

    func load() {
        if let profile = storage.loadProfile() {
            userProfile = profile
            isOnboardingComplete = true
            streakDays = storage.getStreak()
        }
        apiKey = UserDefaults.standard.string(forKey: "fuelfit_api_key") ?? ""
    }

    func saveApiKey(_ key: String) {
        apiKey = key
        UserDefaults.standard.set(key, forKey: "fuelfit_api_key")
    }

    func completeOnboarding() {
        isOnboardingComplete = true
        load()
    }

    func resetApp() {
        UserDefaults.standard.removeObject(forKey: "fuelfit_user_profile")
        UserDefaults.standard.removeObject(forKey: "fuelfit_streak")
        userProfile = nil
        isOnboardingComplete = false
    }
}
