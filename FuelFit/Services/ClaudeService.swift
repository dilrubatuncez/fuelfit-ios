import Foundation

@MainActor
class ClaudeService: ObservableObject {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-sonnet-4-6"

    init(apiKey: String = UserDefaults.standard.string(forKey: "fuelfit_api_key") ?? "") {
        self.apiKey = apiKey
    }

    // MARK: - Core Request
    private func sendMessage(systemPrompt: String, userMessage: String) async throws -> String {
        guard !apiKey.isEmpty else {
            throw ClaudeError.noApiKey
        }

        var request = URLRequest(url: URL(string: baseURL)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 1500,
            "system": systemPrompt,
            "messages": [["role": "user", "content": userMessage]]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw ClaudeError.apiError
        }
        let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        return decoded.content.first?.text ?? ""
    }

    // MARK: - System Prompt
    private func buildSystemPrompt(for profile: UserProfile) -> String {
        let targets = NutritionLibrary.DailyTargets.calculate(for: profile)
        return """
        Sen FuelFit'in beslenme koçu ve motivasyon uzmanısın.

        DİL VE TON:
        - Bilimsel ama sokak dili gibi samimi. "Biliyor musun?" değil "Şunu bil:"
        - Motivasyon cümlelerin klişe OLMAYACAK. "Başarabilirsin" yok. Sporcuyu gerçekten titreten, düşündüren, harekete geçiren cümleler.
        - Kısa cümleler. Akış. Nefes aldıran ritim.
        - Türkçe. Her zaman.

        KULLANICI PROFİLİ:
        İsim: \(profile.name)
        Boy: \(Int(profile.heightCm)) cm | Kilo: \(Int(profile.weightKg)) kg | Cinsiyet: \(profile.gender.rawValue) | Yaş: \(profile.age)
        Antrenman: \(profile.workoutTypes.map(\.rawValue).joined(separator: ", "))
        Haftalık: \(profile.weeklyFrequency) gün
        Hedef: \(profile.goal.rawValue)

        KİŞİSEL HEDEFLER:
        Günlük kalori: \(Int(targets.calories)) kcal
        Protein: \(Int(targets.protein))g | Karb: \(Int(targets.carbs))g | Yağ: \(Int(targets.fat))g
        Günlük su: \(String(format: "%.1f", targets.waterLiters))L

        BİLİMSEL TEMEL:
        - Protein sentezi için kg başına 2-2.2g protein
        - Pre-workout: kompleks karb + orta protein. Yüksek yağ ve lif sindirim yavaşlatır.
        - Post-workout ilk 45 dk: hızlı protein + basit karb. Bu pencere kapanır.
        - Intra: 60 dk altı su yeterli. 90 dk+ BCAA veya muz+hurma.
        - TDEE = Mifflin-St Jeor formülü × aktivite faktörü.
        """
    }

    // MARK: - Pre-Workout Meal
    func generatePreWorkoutMeal(profile: UserProfile, timeBeforeMinutes: Int) async throws -> Meal {
        let timeLabel = timeBeforeMinutes >= 60
            ? "\(timeBeforeMinutes / 60) saat \(timeBeforeMinutes % 60 > 0 ? "\(timeBeforeMinutes % 60) dakika" : "") önce"
            : "\(timeBeforeMinutes) dakika önce"

        let urgency = timeBeforeMinutes <= 45 ? "Hafif tut — mide yüklenmemeli." : "Tam öğün olabilir."

        let system = buildSystemPrompt(for: profile)
        let user = """
        \(profile.name) antrenmana \(timeLabel) giriyor.
        Antrenman türü: \(profile.workoutTypes.map(\.rawValue).joined(separator: ", "))
        Hedef: \(profile.goal.rawValue)
        \(urgency)

        Tam bir pre-workout öğünü öner. Şu formatta yaz:

        YEMEK_ADI: [2-4 kelime, akılda kalır isim]
        KALORI: [sadece sayı]
        PROTEIN: [gram, sadece sayı]
        KARBONHIDRAT: [gram, sadece sayı]
        YAĞ: [gram, sadece sayı]
        NEDEN: [1 cümle, bilimsel gerekçe — ama basit dil]
        MALZEMELER: [virgülle ayrılmış, gramajlı]
        HAZIRLIK: [2-3 adım, hızlı ve net]
        TABAK: [food photography brief — ışık, renk, kompozisyon, zemin, duygu]
        MOTİVASYON: [Bu cümle klişe olmayacak. Antrenmanın kapısından geçmesini sağlayacak. Güçlü. Kısa.]
        """

        let response = try await sendMessage(systemPrompt: system, userMessage: user)
        return parseMealResponse(response, timing: .preWorkout)
    }

    // MARK: - Post-Workout Meal
    func generatePostWorkoutMeal(profile: UserProfile) async throws -> Meal {
        let system = buildSystemPrompt(for: profile)
        let user = """
        \(profile.name) antrenmanı şu an bitti. 45 dakikalık protein penceresi açık.
        Hedef: \(profile.goal.rawValue)
        Antrenman: \(profile.workoutTypes.map(\.rawValue).joined(separator: ", "))

        Hızlı emilim için protein + basit karb kombinasyonu öner.

        YEMEK_ADI: [2-4 kelime]
        KALORI: [sayı]
        PROTEIN: [gram]
        KARBONHIDRAT: [gram]
        YAĞ: [gram — düşük tut, absorpsiyonu yavaşlatır]
        NEDEN: [1 cümle — kas sentezi mekanizması]
        MALZEMELER: [gramajlı liste]
        HAZIRLIK: [maksimum 3 adım — antrenman sonrası enerjin yok, basit olsun]
        TABAK: [görsel brief]
        MOTİVASYON: [Antrenman bitti ama savaş bitmedi. Bu cümle o hissi versin.]
        """

        let response = try await sendMessage(systemPrompt: system, userMessage: user)
        return parseMealResponse(response, timing: .postWorkout)
    }

    // MARK: - Intra Nutrition
    func generateIntraNutrition(profile: UserProfile, durationMinutes: Int) async throws -> String {
        let system = buildSystemPrompt(for: profile)
        let user = """
        \(profile.name) \(durationMinutes) dakikalık \(profile.workoutTypes.map(\.rawValue).joined(separator: "/")) antrenmanı yapıyor.

        Antrenman anı beslenme protokolü ver. Sadece süreye göre ne alması gerektiğini açıkla.
        60 dk altı / 60-90 dk / 90 dk+ ayrımını yap.
        Pratik ol. "Tavsiye ediyorum" değil, "Şunu al:" de.
        Kısa paragraflar. Bilimsel ama sokak dilinde.
        """

        return try await sendMessage(systemPrompt: system, userMessage: user)
    }

    // MARK: - Daily Plan
    func generateDailyPlan(profile: UserProfile, workoutTime: String) async throws -> [Meal] {
        let targets = NutritionLibrary.DailyTargets.calculate(for: profile)
        let system = buildSystemPrompt(for: profile)
        let user = """
        \(profile.name) için bugünün tam beslenme planını oluştur.
        Antrenman saati: \(workoutTime)
        Hedef: \(Int(targets.calories)) kcal / P:\(Int(targets.protein))g / K:\(Int(targets.carbs))g / Y:\(Int(targets.fat))g

        Her öğün için şu formatta yaz (öğünleri --- ile ayır):

        ÖĞÜN_TIPI: [Pre-Workout / Post-Workout / Kahvaltı / Öğle / Akşam / Ara Öğün]
        YEMEK_ADI: [isim]
        KALORI: [sayı]
        PROTEIN: [sayı]
        KARBONHIDRAT: [sayı]
        YAĞ: [sayı]
        MALZEMELER: [virgülle ayrılmış]
        HAZIRLIK: [kısa]
        MOTİVASYON: [güçlü cümle]
        ---
        """

        let response = try await sendMessage(systemPrompt: system, userMessage: user)
        return parseDailyPlan(response)
    }

    // MARK: - Motivation Quote
    func generateMotivationQuote(profile: UserProfile) async throws -> String {
        let system = """
        Sen motivasyon yazarısın. Ama klişelerden nefret edersin.
        "Başarabilirsin", "Vazgeçme", "Her şey mümkün" — bunlar sende yok.
        Sporcuyu titreten, düşündüren, gerçekten harekete geçiren cümleler yazarsın.
        Türkçe. 1-2 cümle maksimum.
        """
        let user = """
        \(profile.name) için bugünü başlatacak motivasyon cümlesi yaz.
        Profil: \(profile.weightKg)kg, \(profile.goal.rawValue) hedefi, \(profile.workoutTypes.map(\.rawValue).joined(separator: "/")) antrenmanı.

        Klişe değil. Gerçek. Zor. Güçlü.
        """
        return try await sendMessage(systemPrompt: system, userMessage: user)
    }

    // MARK: - Plate Photography Brief
    func generatePlatePhotoBrief(meal: Meal, goal: UserProfile.Goal) async throws -> String {
        let system = "Sen bir food photography direktörsün. Instagram'da viral olacak spor yemeği görselleri çekiyorsun. Net, somut, uygulanabilir brief'ler yazarsın."
        let user = """
        Yemek: \(meal.name)
        Spor hedefi: \(goal.rawValue)
        Kalori: \(Int(meal.calories)) kcal | P:\(Int(meal.protein))g

        Photography brief yaz:
        - Tabak kompozisyonu (ne nerede)
        - Renk paleti (3-4 renk)
        - Işık yönü ve türü
        - Arka plan / zemin
        - Prop önerileri (maksimum 2)
        - Duygu tonu (tek kelime)
        - Çekim açısı

        Paragraf halinde, akıcı. Direktör gibi konuş.
        """
        return try await sendMessage(systemPrompt: system, userMessage: user)
    }

    // MARK: - Parsers
    private func parseMealResponse(_ text: String, timing: MealTiming) -> Meal {
        func extract(_ key: String) -> String {
            let lines = text.components(separatedBy: "\n")
            let line = lines.first { $0.uppercased().hasPrefix(key.uppercased()) } ?? ""
            return line
                .components(separatedBy: ":")
                .dropFirst()
                .joined(separator: ":")
                .trimmingCharacters(in: .whitespaces)
        }

        let name = extract("YEMEK_ADI").isEmpty ? "Sporcu Öğünü" : extract("YEMEK_ADI")
        let calories = Double(extract("KALORI")) ?? 450
        let protein = Double(extract("PROTEIN")) ?? 35
        let carbs = Double(extract("KARBONHIDRAT")) ?? 45
        let fat = Double(extract("YAĞ")) ?? 12
        let ingredients = extract("MALZEMELER").components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let prep = extract("HAZIRLIK")
        let plate = extract("TABAK")
        let motivation = extract("MOTİVASYON")
        let why = extract("NEDEN")

        return Meal(
            timing: timing,
            name: name,
            description: why,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            ingredients: ingredients.filter { !$0.isEmpty },
            preparationSteps: prep.isEmpty ? [] : [prep],
            motivationText: motivation,
            plateDescription: plate
        )
    }

    private func parseDailyPlan(_ text: String) -> [Meal] {
        let chunks = text.components(separatedBy: "---").filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return chunks.compactMap { chunk -> Meal? in
            func extract(_ key: String) -> String {
                let lines = chunk.components(separatedBy: "\n")
                let line = lines.first { $0.uppercased().hasPrefix(key.uppercased()) } ?? ""
                return line.components(separatedBy: ":").dropFirst().joined(separator: ":").trimmingCharacters(in: .whitespaces)
            }

            let timingRaw = extract("ÖĞÜN_TIPI")
            let timing: MealTiming
            switch timingRaw.lowercased() {
            case let t where t.contains("pre"): timing = .preWorkout
            case let t where t.contains("post"): timing = .postWorkout
            case let t where t.contains("kahvaltı"): timing = .breakfast
            case let t where t.contains("öğle"): timing = .lunch
            case let t where t.contains("akşam"): timing = .dinner
            default: timing = .snack
            }

            let name = extract("YEMEK_ADI")
            guard !name.isEmpty else { return nil }

            return Meal(
                timing: timing,
                name: name,
                calories: Double(extract("KALORI")) ?? 400,
                protein: Double(extract("PROTEIN")) ?? 30,
                carbs: Double(extract("KARBONHIDRAT")) ?? 40,
                fat: Double(extract("YAĞ")) ?? 10,
                ingredients: extract("MALZEMELER").components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                preparationSteps: [extract("HAZIRLIK")],
                motivationText: extract("MOTİVASYON"),
                plateDescription: ""
            )
        }
    }
}

// MARK: - API Models
private struct ClaudeResponse: Codable {
    let content: [ContentBlock]
    struct ContentBlock: Codable {
        let type: String
        let text: String
    }
}

enum ClaudeError: Error, LocalizedError {
    case apiError
    case noApiKey
    case parseError

    var errorDescription: String? {
        switch self {
        case .apiError: return "API isteği başarısız"
        case .noApiKey: return "API anahtarı girilmemiş — Ayarlar'dan ekle"
        case .parseError: return "Yanıt işlenemedi"
        }
    }
}
