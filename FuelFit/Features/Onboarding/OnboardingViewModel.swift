import Foundation
import SwiftUI

@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentStep = 0
    @Published var name = ""
    @Published var height: Double = 175
    @Published var weight: Double = 75
    @Published var age: Int = 25
    @Published var gender: UserProfile.Gender = .male
    @Published var workoutTypes: [WorkoutType] = []
    @Published var frequency: Int = 4
    @Published var goal: UserProfile.Goal = .performance

    private let storage = StorageService()

    var canProceed: Bool {
        switch currentStep {
        case 1: return name.trimmingCharacters(in: .whitespaces).count >= 2
        case 4: return !workoutTypes.isEmpty
        default: return true
        }
    }

    func next() {
        guard currentStep < 5 else { return }
        withAnimation { currentStep += 1 }
    }

    func back() {
        guard currentStep > 0 else { return }
        withAnimation { currentStep -= 1 }
    }

    func complete() {
        let profile = UserProfile(
            name: name.trimmingCharacters(in: .whitespaces),
            heightCm: height,
            weightKg: weight,
            gender: gender,
            age: age,
            workoutTypes: workoutTypes,
            weeklyFrequency: frequency,
            goal: goal,
            streakDays: 1,
            joinDate: Date()
        )
        storage.saveProfile(profile)
    }
}
