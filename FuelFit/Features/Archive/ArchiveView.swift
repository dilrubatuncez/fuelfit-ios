import SwiftUI
import PhotosUI

struct ArchiveView: View {
    @StateObject private var vm = ArchiveViewModel()
    @State private var viewMode: ViewMode = .calendar

    enum ViewMode { case calendar, gallery }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("ARŞİV")
                    .labelStyle()
                Text("Beslenme haritanız")
                    .font(FuelFitFont.heading(22))
                    .foregroundColor(.creamBase)

                // Mode toggle
                HStack(spacing: 8) {
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach([ViewMode.calendar, .gallery], id: \.hashValue) { mode in
                            Button {
                                withAnimation { viewMode = mode }
                            } label: {
                                Image(systemName: mode == .calendar ? "calendar" : "square.grid.2x2.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(viewMode == mode ? .charcoal : .creamBase.opacity(0.5))
                                    .frame(width: 44, height: 36)
                                    .background(viewMode == mode ? Color.warmGold : .clear)
                            }
                        }
                    }
                    .background(Color.forestDark)
                    .cornerRadius(10)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)

            if viewMode == .calendar {
                calendarView
            } else {
                galleryView
            }
        }
        .background(Color.charcoal.ignoresSafeArea())
        .task { vm.load() }
    }

    // MARK: - Calendar View
    private var calendarView: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Month navigation
                HStack {
                    Button { vm.previousMonth() } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.warmGold)
                            .frame(width: 36, height: 36)
                            .background(Color.forestDark)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text(vm.monthTitle)
                        .font(FuelFitFont.heading(18))
                        .foregroundColor(.creamBase)
                    Spacer()
                    Button { vm.nextMonth() } label: {
                        Image(systemName: "chevron.right")
                            .foregroundColor(.warmGold)
                            .frame(width: 36, height: 36)
                            .background(Color.forestDark)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)

                // Day headers
                HStack {
                    ForEach(["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"], id: \.self) { day in
                        Text(day)
                            .font(FuelFitFont.caption(11))
                            .foregroundColor(.creamBase.opacity(0.4))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 20)

                // Calendar grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                    ForEach(0..<vm.calendarOffset, id: \.self) { _ in
                        Color.clear.frame(height: 48)
                    }
                    ForEach(vm.daysInMonth, id: \.self) { day in
                        CalendarDayCell(
                            day: day,
                            hasEntries: vm.hasEntries(on: day),
                            isToday: vm.isToday(day),
                            isSelected: vm.selectedDay == day,
                            entryCount: vm.entryCount(on: day)
                        )
                        .onTapGesture { vm.selectedDay = day }
                    }
                }
                .padding(.horizontal, 20)

                // Selected day entries
                if let day = vm.selectedDay {
                    let entries = vm.entries(for: day)
                    if !entries.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(vm.dayTitle(day))
                                .labelStyle()
                                .padding(.horizontal, 20)

                            ForEach(entries) { entry in
                                ArchiveEntryRow(entry: entry) {
                                    vm.deleteEntry(id: entry.id)
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    } else {
                        Text("Bu gün için kayıt yok")
                            .font(FuelFitFont.body())
                            .foregroundColor(.creamBase.opacity(0.4))
                            .padding(24)
                    }
                }

                Spacer(minLength: 100)
            }
        }
    }

    // MARK: - Gallery View
    private var galleryView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterPill(label: "TÜMÜ", isSelected: vm.galleryFilter == nil) {
                            vm.galleryFilter = nil
                        }
                        ForEach(MealTiming.allCases, id: \.self) { timing in
                            FilterPill(
                                label: timing.label,
                                isSelected: vm.galleryFilter == timing,
                                color: Color(hex: timing.color)
                            ) {
                                vm.galleryFilter = timing
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(vm.filteredGallery) { entry in
                        GalleryCard(entry: entry)
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 100)
            }
        }
    }
}

// MARK: - Calendar Cell
private struct CalendarDayCell: View {
    let day: Int
    let hasEntries: Bool
    let isToday: Bool
    let isSelected: Bool
    let entryCount: Int

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Text("\(day)")
                .font(FuelFitFont.body(15))
                .foregroundColor(isToday ? .charcoal : (hasEntries ? .creamBase : .creamBase.opacity(0.3)))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    Group {
                        if isSelected {
                            Color.warmGold
                        } else if isToday {
                            Color.activeCoral
                        } else if hasEntries {
                            Color.forestDark
                        } else {
                            Color.clear
                        }
                    }
                )
                .cornerRadius(10)

            if entryCount > 1 {
                Text("\(entryCount)")
                    .font(FuelFitFont.caption(9))
                    .foregroundColor(.charcoal)
                    .frame(width: 16, height: 16)
                    .background(Color.warmGold)
                    .clipShape(Circle())
                    .offset(x: 2, y: -2)
            }
        }
    }
}

// MARK: - Archive Entry Row
private struct ArchiveEntryRow: View {
    let entry: ArchiveEntry
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: entry.meal.timing.color).opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: entry.meal.timing.systemIcon)
                    .font(.system(size: 22))
                    .foregroundColor(Color(hex: entry.meal.timing.color))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.meal.name)
                    .font(FuelFitFont.heading(15))
                    .foregroundColor(.creamBase)
                Text("\(Int(entry.meal.calories)) kcal · \(entry.meal.timing.label)")
                    .font(FuelFitFont.caption())
                    .foregroundColor(.creamBase.opacity(0.4))
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.activeCoral.opacity(0.6))
                    .font(.system(size: 14))
            }
        }
        .padding(14)
        .background(Color.forestDark)
        .cornerRadius(14)
    }
}

// MARK: - Gallery Card
private struct GalleryCard: View {
    let entry: ArchiveEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color(hex: entry.meal.timing.color).opacity(0.1))
                    .frame(height: 120)
                Image(systemName: entry.meal.timing.systemIcon)
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: entry.meal.timing.color).opacity(0.4))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.meal.name)
                    .font(FuelFitFont.heading(14))
                    .foregroundColor(.creamBase)
                    .lineLimit(2)
                Text("\(Int(entry.meal.calories)) kcal")
                    .font(FuelFitFont.caption())
                    .foregroundColor(.warmGold)
            }
            .padding(12)
        }
        .background(Color.forestDark)
        .cornerRadius(14)
        .clipped()
    }
}

// MARK: - Filter Pill
private struct FilterPill: View {
    let label: String
    let isSelected: Bool
    var color: Color = .warmGold
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(FuelFitFont.caption(10))
                .foregroundColor(isSelected ? .charcoal : .creamBase.opacity(0.5))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? color : Color.forestDark)
                .cornerRadius(20)
        }
    }
}
