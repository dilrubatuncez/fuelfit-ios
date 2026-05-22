import SwiftUI

struct PreIntraView: View {
    let profile: UserProfile
    @StateObject private var vm: PreIntraViewModel

    init(profile: UserProfile) {
        self.profile = profile
        _vm = StateObject(wrappedValue: PreIntraViewModel(profile: profile))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("ANTRENMAN BESLENMESİ")
                        .labelStyle()
                        .padding(.horizontal, 20)
                    Text("Ne zaman ne yemeli?")
                        .font(FuelFitFont.heading(22))
                        .foregroundColor(.creamBase)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 8)

                // Timing Selector
                timingSelector

                // Duration (intra only)
                if vm.selectedPhase == .intra {
                    durationSelector
                }

                // Time Before (pre only)
                if vm.selectedPhase == .pre {
                    timeBeforeSelector
                }

                // Guide Card
                guideCard

                // Generate Button
                FFButton(title: "AI ÖNERİSİ AL", action: {
                    Task { await vm.generate() }
                })
                .padding(.horizontal, 20)

                // Result
                if vm.isLoading {
                    HStack {
                        Spacer()
                        VStack(spacing: 12) {
                            ProgressView().tint(.warmGold)
                            Text("AI hesaplıyor...")
                                .font(FuelFitFont.body())
                                .foregroundColor(.creamBase.opacity(0.6))
                        }
                        Spacer()
                    }
                    .padding(40)
                } else if let meal = vm.generatedMeal {
                    generatedMealCard(meal)
                } else if let text = vm.intraText, !text.isEmpty {
                    intraTextCard(text)
                }

                // Timing Reference
                timingReference

                Spacer(minLength: 100)
            }
        }
        .background(Color.charcoal.ignoresSafeArea())
    }

    // MARK: - Phase Selector
    private var timingSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(PreIntraPhase.allCases, id: \.self) { phase in
                    Button {
                        vm.selectedPhase = phase
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: phase.icon)
                                .font(.system(size: 20))
                                .foregroundColor(vm.selectedPhase == phase ? .charcoal : phase.color)
                            Text(phase.rawValue)
                                .font(FuelFitFont.label(11))
                                .foregroundColor(vm.selectedPhase == phase ? .charcoal : .creamBase)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(vm.selectedPhase == phase ? phase.color : Color.forestDark)
                        .cornerRadius(14)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Duration
    private var durationSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ANTRENMAN SÜRESİ")
                .labelStyle()
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach([30, 45, 60, 75, 90, 120], id: \.self) { min in
                        Button {
                            vm.durationMinutes = min
                        } label: {
                            Text("\(min) dk")
                                .font(FuelFitFont.label(12))
                                .foregroundColor(vm.durationMinutes == min ? .charcoal : .creamBase)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(vm.durationMinutes == min ? Color.warmGold : Color.forestDark)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Time Before
    private var timeBeforeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ANTRENMANA KALAN SÜRE")
                .labelStyle()
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach([30, 60, 90, 120, 180], id: \.self) { min in
                        Button {
                            vm.timeBeforeMinutes = min
                        } label: {
                            let label = min >= 60 ? "\(min / 60) sa \(min % 60 > 0 ? "\(min % 60) dk" : "")" : "\(min) dk"
                            Text(label.trimmingCharacters(in: .whitespaces))
                                .font(FuelFitFont.label(12))
                                .foregroundColor(vm.timeBeforeMinutes == min ? .charcoal : .creamBase)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(vm.timeBeforeMinutes == min ? Color.warmGold : Color.forestDark)
                                .cornerRadius(10)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - Guide Card
    private var guideCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: vm.selectedPhase.icon)
                    .foregroundColor(vm.selectedPhase.color)
                Text(vm.selectedPhase.guideTitle)
                    .labelStyle()
            }
            .padding(.horizontal, 20)

            Text(vm.selectedPhase.guideText)
                .font(FuelFitFont.body())
                .foregroundColor(.creamBase.opacity(0.8))
                .lineSpacing(6)
                .padding(16)
                .background(Color.forestDark)
                .cornerRadius(14)
                .padding(.horizontal, 20)
        }
    }

    // MARK: - Generated Meal
    private func generatedMealCard(_ meal: Meal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("ÖNERİLEN ÖĞÜN")
                .labelStyle()
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

            MealCard(meal: meal)
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)

            if !meal.motivationText.isEmpty {
                Text("\u{201C}\(meal.motivationText)\u{201D}")
                    .font(.custom("Georgia", size: 15).italic())
                    .foregroundColor(.warmGold)
                    .multilineTextAlignment(.center)
                    .padding(20)
            }
        }
    }

    // MARK: - Intra Text
    private func intraTextCard(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ANT. ESNASI REHBER")
                .labelStyle()
                .padding(.horizontal, 20)

            Text(text)
                .font(FuelFitFont.body())
                .foregroundColor(.creamBase.opacity(0.85))
                .lineSpacing(7)
                .padding(20)
                .background(Color.forestDark)
                .cornerRadius(16)
                .padding(.horizontal, 20)
        }
    }

    // MARK: - Timing Reference
    private var timingReference: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ZAMANLAMA REHBERİ")
                .labelStyle()
                .padding(.horizontal, 20)

            VStack(spacing: 10) {
                TimingReferenceRow(
                    phase: "PRE-WORKOUT",
                    time: "1.5–3 Saat Önce",
                    info: "Kompleks karbonhidrat + orta protein. Yüksek yağ ve lif yok.",
                    color: .warmGold
                )
                TimingReferenceRow(
                    phase: "INTRA-WORKOUT",
                    time: "Antrenman Anı",
                    info: "60 dk altı: sadece su. 60-90 dk: elektrolit + hızlı karb. 90 dk+: BCAA.",
                    color: .activeCoral
                )
                TimingReferenceRow(
                    phase: "POST-WORKOUT",
                    time: "İlk 30–45 dk",
                    info: "Hızlı protein + basit karbonhidrat. Whey + muz veya pirinç keki + yumurta.",
                    color: .recoveryLav
                )
            }
            .padding(.horizontal, 20)
        }
    }
}

private struct TimingReferenceRow: View {
    let phase: String
    let time: String
    let info: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Rectangle()
                .fill(color)
                .frame(width: 3)
                .cornerRadius(2)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(phase)
                        .font(FuelFitFont.label(11))
                        .foregroundColor(color)
                    Spacer()
                    Text(time)
                        .font(FuelFitFont.caption(11))
                        .foregroundColor(.creamBase.opacity(0.5))
                }
                Text(info)
                    .font(FuelFitFont.body(13))
                    .foregroundColor(.creamBase.opacity(0.75))
                    .lineSpacing(4)
            }
        }
        .padding(14)
        .background(Color.forestDark)
        .cornerRadius(12)
    }
}
