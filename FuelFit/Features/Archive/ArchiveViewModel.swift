import Foundation
import SwiftUI

@MainActor
class ArchiveViewModel: ObservableObject {
    @Published var allEntries: [ArchiveEntry] = []
    @Published var selectedDay: Int?
    @Published var galleryFilter: MealTiming?
    @Published var currentDate: Date = Date()

    private let storage = StorageService()
    private let calendar = Calendar.current

    // MARK: - Calendar Properties
    var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentDate).capitalized
    }

    var daysInMonth: [Int] {
        let range = calendar.range(of: .day, in: .month, for: currentDate) ?? (1..<31)
        return Array(range)
    }

    var calendarOffset: Int {
        var components = calendar.dateComponents([.year, .month], from: currentDate)
        components.day = 1
        let firstDay = calendar.date(from: components)!
        let weekday = calendar.component(.weekday, from: firstDay)
        return (weekday + 5) % 7 // Monday = 0
    }

    var filteredGallery: [ArchiveEntry] {
        guard let filter = galleryFilter else { return allEntries }
        return allEntries.filter { $0.meal.timing == filter }
    }

    // MARK: - Load
    func load() {
        allEntries = storage.loadArchive().sorted { $0.date > $1.date }
    }

    // MARK: - Calendar Helpers
    func hasEntries(on day: Int) -> Bool {
        !entries(for: day).isEmpty
    }

    func entryCount(on day: Int) -> Int {
        entries(for: day).count
    }

    func entries(for day: Int) -> [ArchiveEntry] {
        allEntries.filter { entry in
            let entryDay = calendar.component(.day, from: entry.date)
            let entryMonth = calendar.component(.month, from: entry.date)
            let entryYear = calendar.component(.year, from: entry.date)
            let currentMonth = calendar.component(.month, from: currentDate)
            let currentYear = calendar.component(.year, from: currentDate)
            return entryDay == day && entryMonth == currentMonth && entryYear == currentYear
        }
    }

    func isToday(_ day: Int) -> Bool {
        let today = calendar.component(.day, from: Date())
        let todayMonth = calendar.component(.month, from: Date())
        let currentMonth = calendar.component(.month, from: currentDate)
        return day == today && todayMonth == currentMonth
    }

    func dayTitle(_ day: Int) -> String {
        var comps = calendar.dateComponents([.year, .month], from: currentDate)
        comps.day = day
        guard let date = calendar.date(from: comps) else { return "" }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM, EEEE"
        return formatter.string(from: date).uppercased()
    }

    // MARK: - Navigation
    func previousMonth() {
        currentDate = calendar.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
        selectedDay = nil
    }

    func nextMonth() {
        currentDate = calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
        selectedDay = nil
    }

    // MARK: - Actions
    func deleteEntry(id: UUID) {
        storage.deleteArchiveEntry(id: id)
        allEntries.removeAll { $0.id == id }
    }
}
