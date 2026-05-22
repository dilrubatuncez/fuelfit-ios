import SwiftUI

struct OnboardingView: View {
    @StateObject private var vm = OnboardingViewModel()
    @Binding var isComplete: Bool

    var body: some View {
        ZStack {
            Color.charcoal.ignoresSafeArea()

            TabView(selection: $vm.currentStep) {
                WelcomeStep()
                    .tag(0)

                NameStep(name: $vm.name)
                    .tag(1)

                BodyMetricsStep(height: $vm.height, weight: $vm.weight, age: $vm.age)
                    .tag(2)

                GenderStep(gender: $vm.gender)
                    .tag(3)

                WorkoutStep(selectedTypes: $vm.workoutTypes, frequency: $vm.frequency)
                    .tag(4)

                GoalStep(goal: $vm.goal)
                    .tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: vm.currentStep)

            VStack {
                Spacer()

                VStack(spacing: 16) {
                    // Progress
                    HStack(spacing: 6) {
                        ForEach(0..<6) { i in
                            Capsule()
                                .fill(i <= vm.currentStep ? Color.warmGold : Color.forestDark)
                                .frame(width: i == vm.currentStep ? 24 : 8, height: 4)
                                .animation(.spring(), value: vm.currentStep)
                        }
                    }

                    HStack(spacing: 12) {
                        if vm.currentStep > 0 {
                            Button {
                                vm.back()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .foregroundColor(.warmGold)
                                    .frame(width: 52, height: 52)
                                    .background(Color.forestDark)
                                    .clipShape(Circle())
                            }
                        }

                        FFButton(
                            title: vm.currentStep == 5 ? "BAŞLAYALIM" : "DEVAM",
                            action: {
                                if vm.currentStep == 5 {
                                    vm.complete()
                                    isComplete = true
                                } else {
                                    vm.next()
                                }
                            }
                        )
                        .disabled(!vm.canProceed)
                        .opacity(vm.canProceed ? 1 : 0.5)
                    }
                }
                .padding(24)
            }
        }
    }
}

// MARK: - Welcome
private struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            VStack(spacing: 8) {
                Text("Fuel")
                    .font(.custom("Georgia", size: 72).italic())
                    .foregroundColor(.warmGold)
                Text("Fit")
                    .font(.custom("Georgia", size: 72).italic())
                    .foregroundColor(.activeCoral)
            }

            Text("Beslenme & Motivasyon")
                .font(FuelFitFont.label(14))
                .foregroundColor(.creamBase.opacity(0.6))
                .kerning(3)

            Spacer()

            Text("Sporcunun günlük ritmine entegre olan,\nonu motive eden, beslenmeyi sezgisel kılan\nbir yaşam koçu.")
                .font(FuelFitFont.body(16))
                .foregroundColor(.creamBase.opacity(0.75))
                .multilineTextAlignment(.center)
                .lineSpacing(6)

            Spacer()
        }
        .padding(32)
    }
}

// MARK: - Name
private struct NameStep: View {
    @Binding var name: String
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer()

            SectionHeader("ADINI SÖYLE", subtitle: "Seni nasıl çağıralım?")

            TextField("", text: $name, prompt: Text("Örn: Berk").foregroundColor(.creamBase.opacity(0.3)))
                .font(FuelFitFont.heading(28))
                .foregroundColor(.creamBase)
                .padding(.bottom, 12)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(focused ? Color.warmGold : Color.forestDark)
                        .frame(height: 1)
                }
                .focused($focused)

            Spacer()
            Spacer()
        }
        .padding(32)
        .onAppear { focused = true }
    }
}

// MARK: - Body Metrics
private struct BodyMetricsStep: View {
    @Binding var height: Double
    @Binding var weight: Double
    @Binding var age: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer()

            SectionHeader("VÜCUT ÖLÇÜLERİN", subtitle: "Kişisel planın için")

            VStack(spacing: 28) {
                MetricSlider(label: "BOY", value: $height, range: 140...220, unit: "cm", decimals: 0)
                MetricSlider(label: "KİLO", value: $weight, range: 40...150, unit: "kg", decimals: 1)

                VStack(alignment: .leading, spacing: 8) {
                    Text("YAŞ")
                        .labelStyle()
                    HStack(spacing: 0) {
                        Text("\(age)")
                            .font(FuelFitFont.heading(28))
                            .foregroundColor(.creamBase)
                        Text(" yaşında")
                            .font(FuelFitFont.body())
                            .foregroundColor(.creamBase.opacity(0.5))
                    }
                    Slider(value: Binding(get: { Double(age) }, set: { age = Int($0) }), in: 16...70, step: 1)
                        .accentColor(.warmGold)
                }
            }

            Spacer()
        }
        .padding(32)
    }
}

private struct MetricSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let unit: String
    let decimals: Int

    var formattedValue: String {
        decimals == 0 ? "\(Int(value))" : String(format: "%.1f", value)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).labelStyle()
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(formattedValue)
                    .font(FuelFitFont.heading(28))
                    .foregroundColor(.creamBase)
                Text(unit)
                    .font(FuelFitFont.body())
                    .foregroundColor(.creamBase.opacity(0.5))
            }
            Slider(value: $value, in: range)
                .accentColor(.warmGold)
        }
    }
}

// MARK: - Gender
private struct GenderStep: View {
    @Binding var gender: UserProfile.Gender

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Spacer()
            SectionHeader("CİNSİYET", subtitle: "Kalori hesabı için")

            VStack(spacing: 12) {
                ForEach(UserProfile.Gender.allCases, id: \.self) { g in
                    Button {
                        gender = g
                    } label: {
                        HStack {
                            Text(g.rawValue)
                                .font(FuelFitFont.heading(18))
                                .foregroundColor(gender == g ? .charcoal : .creamBase)
                            Spacer()
                            if gender == g {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.charcoal)
                                    .fontWeight(.bold)
                            }
                        }
                        .padding(20)
                        .background(gender == g ? Color.warmGold : Color.forestDark)
                        .cornerRadius(14)
                    }
                }
            }

            Spacer()
        }
        .padding(32)
    }
}

// MARK: - Workout
private struct WorkoutStep: View {
    @Binding var selectedTypes: [WorkoutType]
    @Binding var frequency: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            Spacer()
            SectionHeader("ANTRENMAN", subtitle: "Ne yapıyorsun?")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(WorkoutType.allCases) { type in
                    let selected = selectedTypes.contains(type)
                    Button {
                        if selected {
                            selectedTypes.removeAll { $0 == type }
                        } else {
                            selectedTypes.append(type)
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: type.icon)
                                .font(.system(size: 22))
                                .foregroundColor(selected ? .charcoal : .warmGold)
                            Text(type.rawValue)
                                .font(FuelFitFont.label(11))
                                .foregroundColor(selected ? .charcoal : .creamBase)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(selected ? Color.warmGold : Color.forestDark)
                        .cornerRadius(14)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("HAFTALIK SIKLIK")
                    .labelStyle()
                HStack {
                    Text("\(frequency) gün")
                        .font(FuelFitFont.heading(22))
                        .foregroundColor(.creamBase)
                    Spacer()
                }
                Slider(value: Binding(get: { Double(frequency) }, set: { frequency = Int($0) }), in: 1...7, step: 1)
                    .accentColor(.warmGold)
            }

            Spacer()
        }
        .padding(32)
    }
}

// MARK: - Goal
private struct GoalStep: View {
    @Binding var goal: UserProfile.Goal

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            Spacer()
            SectionHeader("HEDEFİN", subtitle: "Seni ne motive ediyor?")

            VStack(spacing: 10) {
                ForEach(UserProfile.Goal.allCases, id: \.self) { g in
                    Button {
                        goal = g
                    } label: {
                        HStack {
                            Text(g.rawValue)
                                .font(FuelFitFont.heading(17))
                                .foregroundColor(goal == g ? .charcoal : .creamBase)
                            Spacer()
                            if goal == g {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.charcoal)
                            }
                        }
                        .padding(18)
                        .background(goal == g ? Color.warmGold : Color.forestDark)
                        .cornerRadius(14)
                    }
                }
            }

            Spacer()
        }
        .padding(32)
    }
}
