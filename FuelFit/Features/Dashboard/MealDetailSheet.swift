import SwiftUI

struct MealDetailSheet: View {
    let meal: Meal
    let profile: UserProfile
    @Environment(\.dismiss) private var dismiss
    @State private var photoBrief: String = ""
    @State private var isLoadingBrief = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        TimingTag(
                            label: meal.timing.label,
                            color: Color(hex: meal.timing.color)
                        )
                        Text(meal.name)
                            .font(FuelFitFont.heading(26))
                            .foregroundColor(.creamBase)
                    }
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.creamBase.opacity(0.4))
                    }
                }

                // Macros
                HStack(spacing: 0) {
                    MacroChip(label: "KALORİ", value: "\(Int(meal.calories))", unit: "kcal", color: .warmGold)
                    Divider().background(Color.forestDark).frame(height: 40)
                    MacroChip(label: "PROTEİN", value: "\(Int(meal.protein))", unit: "g", color: .activeCoral)
                    Divider().background(Color.forestDark).frame(height: 40)
                    MacroChip(label: "KARB", value: "\(Int(meal.carbs))", unit: "g", color: .recoveryLav)
                    Divider().background(Color.forestDark).frame(height: 40)
                    MacroChip(label: "YAĞ", value: "\(Int(meal.fat))", unit: "g", color: .warmGold.opacity(0.7))
                }
                .padding(16)
                .background(Color.forestDark)
                .cornerRadius(16)

                // Ingredients
                if !meal.ingredients.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MALZEMELER")
                            .labelStyle()
                        FlowLayout(items: meal.ingredients) { ing in
                            Text(ing)
                                .font(FuelFitFont.body(14))
                                .foregroundColor(.creamBase.opacity(0.85))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.forestDark)
                                .cornerRadius(8)
                        }
                    }
                }

                // Preparation
                if !meal.preparationSteps.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("HAZIRLIK")
                            .labelStyle()
                        ForEach(Array(meal.preparationSteps.enumerated()), id: \.offset) { i, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(i + 1)")
                                    .font(FuelFitFont.label(12))
                                    .foregroundColor(.warmGold)
                                    .frame(width: 24, height: 24)
                                    .background(Color.forestDark)
                                    .clipShape(Circle())
                                Text(step)
                                    .font(FuelFitFont.body())
                                    .foregroundColor(.creamBase.opacity(0.85))
                                    .lineSpacing(4)
                            }
                        }
                    }
                }

                // Plate description
                if !meal.plateDescription.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("TABAK BÖyle görünmeli")
                            .labelStyle()
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "camera.fill")
                                .foregroundColor(.warmGold)
                            Text(meal.plateDescription)
                                .font(FuelFitFont.body())
                                .foregroundColor(.creamBase.opacity(0.8))
                                .lineSpacing(5)
                        }
                        .padding(16)
                        .background(Color.forestDark)
                        .cornerRadius(14)
                    }
                }

                // AI Photo Brief
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("FOTOĞRAF BRİEFİ")
                            .labelStyle()
                        Spacer()
                        if isLoadingBrief {
                            ProgressView().tint(.warmGold).scaleEffect(0.8)
                        } else {
                            Button {
                                Task { await loadPhotoBrief() }
                            } label: {
                                Image(systemName: "sparkles")
                                    .foregroundColor(.warmGold)
                                    .font(.system(size: 16))
                            }
                        }
                    }

                    if !photoBrief.isEmpty {
                        Text(photoBrief)
                            .font(FuelFitFont.body())
                            .foregroundColor(.creamBase.opacity(0.8))
                            .lineSpacing(5)
                            .padding(16)
                            .background(Color.forestDark)
                            .cornerRadius(14)
                    }
                }

                // Motivation
                if !meal.motivationText.isEmpty {
                    Text("\u{201C}\(meal.motivationText)\u{201D}")
                        .font(.custom("Georgia", size: 16).italic())
                        .foregroundColor(.warmGold)
                        .multilineTextAlignment(.center)
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Color.forestDark)
                        .cornerRadius(16)
                }

                Spacer(minLength: 40)
            }
            .padding(24)
        }
        .background(Color.charcoal.ignoresSafeArea())
        .task { await loadPhotoBrief() }
    }

    private func loadPhotoBrief() async {
        isLoadingBrief = true
        defer { isLoadingBrief = false }
        let brief = try? await ClaudeService().generatePlatePhotoBrief(meal: meal, goal: profile.goal)
        photoBrief = brief ?? ""
    }
}

// MARK: - Supporting
private struct MacroChip: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 3) {
            Text(label)
                .font(FuelFitFont.caption(9))
                .foregroundColor(.creamBase.opacity(0.4))
            Text(value)
                .font(FuelFitFont.heading(18))
                .foregroundColor(color)
            Text(unit)
                .font(FuelFitFont.caption(10))
                .foregroundColor(.creamBase.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct FlowLayout<Item: Hashable, Content: View>: View {
    let items: [Item]
    let content: (Item) -> Content

    var body: some View {
        var rows: [[Item]] = [[]]
        for item in items {
            rows[rows.count - 1].append(item)
            if rows.last!.count >= 3 {
                rows.append([])
            }
        }

        return VStack(alignment: .leading, spacing: 8) {
            ForEach(rows.indices, id: \.self) { i in
                HStack(spacing: 8) {
                    ForEach(rows[i], id: \.self) { item in
                        content(item)
                    }
                    Spacer()
                }
            }
        }
    }
}
