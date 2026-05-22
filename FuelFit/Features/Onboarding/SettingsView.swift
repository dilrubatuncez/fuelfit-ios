import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var apiKeyInput: String = ""
    @State private var showReset = false
    @State private var showApiKeySaved = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("PROFİL & AYARLAR")
                        .labelStyle()
                    Text(appState.userProfile?.name ?? "Sporcu")
                        .font(FuelFitFont.heading(28))
                        .foregroundColor(.creamBase)
                }
                .padding(.top, 8)

                // Profile Stats
                if let profile = appState.userProfile {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(label: "BOY", value: "\(Int(profile.heightCm)) cm")
                        StatCard(label: "KİLO", value: "\(Int(profile.weightKg)) kg")
                        StatCard(label: "HEDEF KAL", value: "\(Int(profile.targetCalories))")
                        StatCard(label: "STREAK", value: "\(appState.streakDays) gün")
                    }

                    // Goal & Workout
                    FFCard {
                        VStack(alignment: .leading, spacing: 14) {
                            LabelValueRow(label: "HEDEF", value: profile.goal.rawValue)
                            Divider().background(Color.charcoal)
                            LabelValueRow(label: "CİNSİYET", value: profile.gender.rawValue)
                            Divider().background(Color.charcoal)
                            LabelValueRow(label: "HAFTALIK", value: "\(profile.weeklyFrequency) gün antrenman")
                            Divider().background(Color.charcoal)
                            LabelValueRow(
                                label: "ANTRENMAN",
                                value: profile.workoutTypes.map(\.rawValue).joined(separator: ", ")
                            )
                        }
                    }
                }

                // Claude API Key
                VStack(alignment: .leading, spacing: 14) {
                    Text("CLAUDE API")
                        .labelStyle()

                    VStack(alignment: .leading, spacing: 10) {
                        SecureField(
                            "",
                            text: $apiKeyInput,
                            prompt: Text("sk-ant-...").foregroundColor(.creamBase.opacity(0.3))
                        )
                        .font(FuelFitFont.body())
                        .foregroundColor(.creamBase)
                        .padding(14)
                        .background(Color.forestDark)
                        .cornerRadius(12)

                        Text("AI beslenme planı, tarif ve motivasyon için Claude API anahtarı gereklidir.")
                            .font(FuelFitFont.caption(11))
                            .foregroundColor(.creamBase.opacity(0.4))
                            .lineSpacing(4)

                        if showApiKeySaved {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.warmGold)
                                Text("API anahtarı kaydedildi")
                                    .font(FuelFitFont.body(14))
                                    .foregroundColor(.warmGold)
                            }
                        }

                        FFButton(title: "KAYDET", action: {
                            appState.saveApiKey(apiKeyInput)
                            showApiKeySaved = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                showApiKeySaved = false
                            }
                        })
                        .disabled(apiKeyInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                // Macros breakdown
                if let profile = appState.userProfile {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("MAKRO HEDEFLERİ")
                            .labelStyle()

                        FFCard {
                            VStack(spacing: 14) {
                                MacroProgressRow(label: "PROTEİN", grams: profile.proteinGrams, color: .activeCoral)
                                MacroProgressRow(label: "KARBONHİDRAT", grams: profile.carbGrams, color: .warmGold)
                                MacroProgressRow(label: "YAĞ", grams: profile.fatGrams, color: .recoveryLav)
                            }
                        }
                    }
                }

                // Reset
                FFButton(title: "YENİDEN BAŞLAT", action: { showReset = true }, style: .ghost)
                    .padding(.top, 8)

                Spacer(minLength: 100)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.charcoal.ignoresSafeArea())
        .onAppear {
            apiKeyInput = appState.apiKey
        }
        .alert("Uyarı", isPresented: $showReset) {
            Button("İptal", role: .cancel) {}
            Button("Sıfırla", role: .destructive) {
                appState.resetApp()
            }
        } message: {
            Text("Tüm veriler silinecek ve onboarding yeniden başlayacak.")
        }
    }
}

private struct StatCard: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(FuelFitFont.heading(22))
                .foregroundColor(.creamBase)
            Text(label)
                .font(FuelFitFont.caption(10))
                .foregroundColor(.creamBase.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.forestDark)
        .cornerRadius(14)
    }
}

private struct LabelValueRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(FuelFitFont.caption(10))
                .foregroundColor(.creamBase.opacity(0.4))
            Spacer()
            Text(value)
                .font(FuelFitFont.body(14))
                .foregroundColor(.creamBase)
                .multilineTextAlignment(.trailing)
        }
    }
}

private struct MacroProgressRow: View {
    let label: String
    let grams: Double
    let color: Color

    var body: some View {
        HStack {
            Text(label)
                .font(FuelFitFont.caption(10))
                .foregroundColor(.creamBase.opacity(0.5))
                .frame(width: 100, alignment: .leading)
            Spacer()
            Text("\(Int(grams))g")
                .font(FuelFitFont.heading(16))
                .foregroundColor(color)
        }
    }
}
