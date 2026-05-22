import Foundation

class StorageService: ObservableObject {
    private let profileKey = "fuelfit_user_profile"
    private let mealsKey = "fuelfit_meals"
    private let archiveKey = "fuelfit_archive"
    private let streakKey = "fuelfit_streak"
    private let waterKey = "fuelfit_water_today"
    private let lastOpenKey = "fuelfit_last_open"

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - User Profile
    func saveProfile(_ profile: UserProfile) {
        if let data = try? encoder.encode(profile) {
            defaults.set(data, forKey: profileKey)
        }
    }

    func loadProfile() -> UserProfile? {
        guard let data = defaults.data(forKey: profileKey) else { return nil }
        return try? decoder.decode(UserProfile.self, from: data)
    }

    // MARK: - Meal Plans
    func saveMeals(_ meals: [Meal], for date: Date = Date()) {
        let key = mealsKey + "_" + dateString(date)
        if let data = try? encoder.encode(meals) {
            defaults.set(data, forKey: key)
        }
    }

    func loadMeals(for date: Date = Date()) -> [Meal] {
        let key = mealsKey + "_" + dateString(date)
        guard let data = defaults.data(forKey: key) else { return [] }
        return (try? decoder.decode([Meal].self, from: data)) ?? []
    }

    // MARK: - Archive
    func saveArchiveEntry(_ entry: ArchiveEntry) {
        var entries = loadArchive()
        entries.append(entry)
        if let data = try? encoder.encode(entries) {
            defaults.set(data, forKey: archiveKey)
        }
    }

    func loadArchive() -> [ArchiveEntry] {
        guard let data = defaults.data(forKey: archiveKey) else { return [] }
        return (try? decoder.decode([ArchiveEntry].self, from: data)) ?? []
    }

    func deleteArchiveEntry(id: UUID) {
        var entries = loadArchive()
        entries.removeAll { $0.id == id }
        if let data = try? encoder.encode(entries) {
            defaults.set(data, forKey: archiveKey)
        }
    }

    // MARK: - Streak
    func updateStreak() -> Int {
        let today = Calendar.current.startOfDay(for: Date())
        let lastOpen = defaults.object(forKey: lastOpenKey) as? Date ?? Date.distantPast
        let lastDay = Calendar.current.startOfDay(for: lastOpen)

        var streak = defaults.integer(forKey: streakKey)

        if Calendar.current.isDateInToday(lastOpen) {
            // Already opened today
        } else if Calendar.current.isDateInYesterday(lastOpen) {
            streak += 1
        } else if today != lastDay {
            streak = 1
        }

        defaults.set(streak, forKey: streakKey)
        defaults.set(Date(), forKey: lastOpenKey)
        return streak
    }

    func getStreak() -> Int {
        defaults.integer(forKey: streakKey)
    }

    // MARK: - Water Tracking
    func saveWaterIntake(_ glasses: Int, for date: Date = Date()) {
        let key = waterKey + "_" + dateString(date)
        defaults.set(glasses, forKey: key)
    }

    func loadWaterIntake(for date: Date = Date()) -> Int {
        let key = waterKey + "_" + dateString(date)
        return defaults.integer(forKey: key)
    }

    // MARK: - Helpers
    func hasCompletedOnboarding() -> Bool {
        loadProfile() != nil
    }

    private func dateString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
