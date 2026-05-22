import Foundation

// MARK: - Güçlü Motivasyon Sistemi
struct MotivationLibrary {

    // MARK: Pre-Workout — Gaza getiren
    static let preWorkout: [String] = [
        "Antrenman salonuna girdiğin an sözleşme imzaladın. Çıkışta ya daha güçlü biri olacaksın ya da özür dileyeceksin — ama özür olmaz.",
        "Bugün yorgunsun. Harika. Vücut ancak yorulduğunda büyür. Bu his aslında ilerlemenin kendisi.",
        "Salonun dışında seni bekleyen versiyonun için git. O adam, o kadın — sen olacak. Ama sadece bugün gittin mi?",
        "Dünya şampiyonlarının antrenman notlarında 'bugün istemiyordum' yazan günler var. Fark şu: onlar yine de gitti.",
        "Ağırlıklar bugün ağır gelecek. Geçen hafta da öyle geliyordu. Ama o günü bitirdin — bu da biter.",
        "Motivasyon her gün kapında durmaz. Disiplin durur. O kapıyı aç.",
        "Vücudun şikâyet edebilir. Zihnin pes edebilir. İkisi birden aynı anda yapamazlar — ve sen karar verirsin hangisi kazanır.",
        "Bu öğün seni şarj etmek için değil, daha büyük bir versiyon inşa etmek için."
    ]

    // MARK: Intra-Workout — Antrenman ortası
    static let intraWorkout: [String] = [
        "Ağrı sinyal, pes etme değil. Vücudun 'büyüyorum' diyor.",
        "Son rep her zaman en önemli rep. Onu attığında zaten bitmiştin — ama atmadın.",
        "Nefes al. Sıkı tut. Bir tane daha.",
        "Rakibini düşün. O şu an dinleniyor mu?",
        "Bu acı geçici. Güç kalıcı. Seç."
    ]

    // MARK: Post-Workout — Zafer hissi
    static let postWorkout: [String] = [
        "Bitti. Ve sen bunu yaptın. Kimse yerine geçmedi — sen kalktın, gittin, bitirdin.",
        "Kasların şu an yıkılmış halde. Bu gece uyurken yeniden inşa edilecek. Daha güçlü.",
        "Bugünkü antrenmandan 3 yıl sonra şükredeceksin. Bugün dikmekte olduğun ağacın meyvesi.",
        "Protein penceresini kapat. Vücudun şu an amino asit bekliyor — onu mahrum etme.",
        "Yorgunluk değil bu. Fatura ödendi. Şimdi yatırımın geri dönüşünü bekle."
    ]

    // MARK: Günlük
    static let daily: [String] = [
        "Her öğün bir karar. Her karar, hedefine ya yaklaştırır ya uzaklaştırır.",
        "Beslenme antrenman kadar önemli. Biri hammadde, diğeri fabrika.",
        "Bugün attığın makro gram, yarın taşıyacağın kilogram.",
        "Sporcu gibi ye. Sporcu gibi uy. Sporcu gibi düşün. Zaten sporcu olacaksın."
    ]

    static func random(for timing: MealTiming) -> String {
        switch timing {
        case .preWorkout: return preWorkout.randomElement()!
        case .intraWorkout: return intraWorkout.randomElement()!
        case .postWorkout: return postWorkout.randomElement()!
        default: return daily.randomElement()!
        }
    }
}

// MARK: - Kişiselleştirilmiş Beslenme Kütüphanesi
struct NutritionLibrary {

    // MARK: - Profil bazlı hesaplama
    struct DailyTargets {
        let calories: Double
        let protein: Double
        let carbs: Double
        let fat: Double
        let waterLiters: Double
        let mealCount: Int

        static func calculate(for profile: UserProfile) -> DailyTargets {
            let tdee = profile.tdee
            let target = profile.targetCalories
            let protein = profile.proteinGrams
            let carbs = profile.carbGrams
            let fat = profile.fatGrams
            let water = max(2.5, profile.weightKg * 0.033)
            let meals = profile.weeklyFrequency >= 4 ? 5 : 4

            return DailyTargets(
                calories: target,
                protein: protein,
                carbs: carbs,
                fat: fat,
                waterLiters: water,
                mealCount: meals
            )
        }
    }

    // MARK: - Öğün Kütüphanesi
    static func meals(for profile: UserProfile, timing: MealTiming) -> [Meal] {
        let w = profile.weightKg
        let isMale = profile.gender == .male
        let isHeavy = w > 80
        let goal = profile.goal

        switch timing {
        case .preWorkout:
            return preWorkoutMeals(weight: w, isMale: isMale, goal: goal)
        case .intraWorkout:
            return intraWorkoutMeals(weight: w)
        case .postWorkout:
            return postWorkoutMeals(weight: w, isMale: isMale, goal: goal)
        case .breakfast:
            return breakfastMeals(weight: w, goal: goal)
        case .lunch:
            return lunchMeals(weight: w, goal: goal)
        case .dinner:
            return dinnerMeals(weight: w, goal: goal)
        case .snack:
            return snackMeals(weight: w, isHeavy: isHeavy)
        }
    }

    // MARK: PRE-WORKOUT
    static func preWorkoutMeals(weight: Double, isMale: Bool, goal: UserProfile.Goal) -> [Meal] {
        let scale = weight / 70.0

        return [
            Meal(
                timing: .preWorkout,
                name: "Tavuk & Esmer Pirinç",
                description: "Klasik sporcu öğünü. Yavaş sindirilen karb + orta protein kombinasyonu antrenmana yakıt verir.",
                calories: scale(480, scale),
                protein: scale(42, scale),
                carbs: scale(55, scale),
                fat: scale(8, scale),
                ingredients: [
                    "Tavuk göğsü \(Int(scale * 150))g",
                    "Esmer pirinç \(Int(scale * 80))g (çiğ)",
                    "Zeytinyağı 1 tatlı kaşığı",
                    "Limon suyu",
                    "Kekik, sarımsak tozu, tuz"
                ],
                preparationSteps: [
                    "Pirinci 20 dk önceden haşlamaya başla.",
                    "Tavuğu zeytinyağı + limon + kekikle marine et, 5 dk beklet.",
                    "Yapışmaz tavada orta-yüksek ısıda her iki taraf 4-5 dk pişir.",
                    "Tavuğu dilimle, pirinçle yan yana servis et. Üzerine limon sık."
                ],
                motivationText: MotivationLibrary.preWorkout.randomElement()!,
                plateDescription: "Beyaz oval tabakta sağ yarıda altın rengi ızgara tavuk dilimleri, sol yarıda buharda pişmiş esmer pirinç. Ortada ince limon dilimleri. Doğal yan ışık, mermer zemin."
            ),
            Meal(
                timing: .preWorkout,
                name: "Yulaf & Muz Kasesi",
                description: "Hafif ve hızlı hazırlanan seçenek. 90 dakika öncesi için ideal — mide yüklenmez.",
                calories: scale(380, scale),
                protein: scale(18, scale),
                carbs: scale(65, scale),
                fat: scale(7, scale),
                ingredients: [
                    "Yulaf ezmesi \(Int(scale * 70))g",
                    "Süt veya badem sütü 200ml",
                    "Muz 1 orta boy",
                    "Bal 1 tatlı kaşığı",
                    "Tarçın az miktarda"
                ],
                preparationSteps: [
                    "Yulafı sütle kısık ateşte 5-7 dk pişir, sürekli karıştır.",
                    "Kaseye al, muz dilimlerini üstüne diz.",
                    "Bal gezdir, tarçın serp.",
                    "Sıcak servis et — soğuması bekleme."
                ],
                motivationText: MotivationLibrary.preWorkout.randomElement()!,
                plateDescription: "Derin kahverengi kasede kremsi yulaf, üstünde yelpaze gibi dizilmiş muz dilimleri. Bal izi görünür. Ahşap yüzey, doğal sabah ışığı."
            ),
            Meal(
                timing: .preWorkout,
                name: "Tam Buğday Ekmek + Yumurta",
                description: "30-45 dakika kala en hızlı hazırlanabilen sporcu öğünü.",
                calories: scale(340, scale),
                protein: scale(22, scale),
                carbs: scale(38, scale),
                fat: scale(9, scale),
                ingredients: [
                    "Tam buğday ekmek 2 dilim",
                    "Yumurta \(Int(scale * 2)) adet",
                    "Az yağlı beyaz peynir \(Int(scale * 30))g",
                    "Domates 2 dilim",
                    "Zeytinyağı 1 tatlı kaşığı"
                ],
                preparationSteps: [
                    "Yumurtaları zeytinyağında haşla veya çırp.",
                    "Ekmeği tost makinesinde 2 dk kızart.",
                    "Yumurtayı ekmeğin üstüne koy, peynir ve domatesi yanına diz.",
                    "Tuz ve karabiberle servis et."
                ],
                motivationText: MotivationLibrary.preWorkout.randomElement()!,
                plateDescription: "Kare beyaz tabakta tost ekmeklerin üstünde akışkan yumurta, yanında domates ve peynir. Sade kompozisyon, beton zemin."
            )
        ]
    }

    // MARK: INTRA-WORKOUT
    static func intraWorkoutMeals(weight: Double) -> [Meal] {
        return [
            Meal(
                timing: .intraWorkout,
                name: "Muz + Hurma İkilisi",
                description: "90 dakika+ antrenmanlar için. Hızlı glikoz + elektrolit kombinasyonu kan şekerini stabil tutar.",
                calories: 180,
                protein: 2,
                carbs: 42,
                fat: 1,
                ingredients: ["Muz 1 adet", "Hurma 3-4 adet", "Su 500ml"],
                preparationSteps: [
                    "Muz ve hurmaları önceden küçük kutuda hazırla.",
                    "Antrenmanda 45-60. dakikada ye.",
                    "Hemen ardından 2-3 yudum su iç, fazla değil."
                ],
                motivationText: MotivationLibrary.intraWorkout.randomElement()!,
                plateDescription: "Küçük cam kapta taze muz ve hurma. Minimal, sade."
            ),
            Meal(
                timing: .intraWorkout,
                name: "Elektrolit + Hızlı Karb",
                description: "60-90 dakika antrenmanlar için. Ev yapımı izotonik içecek + hızlı yakıt.",
                calories: 120,
                protein: 1,
                carbs: 28,
                fat: 0,
                ingredients: [
                    "Su 500ml",
                    "Limon suyu 2 yemek kaşığı",
                    "Bal 1 tatlı kaşığı",
                    "Tuz bir tutam (sodyum için)"
                ],
                preparationSteps: [
                    "Tüm malzemeleri şişeye koy, çalk.",
                    "Antrenmanda 30. dakikadan itibaren yudumla.",
                    "Tamamını 60 dakikaya kadar bitir."
                ],
                motivationText: MotivationLibrary.intraWorkout.randomElement()!,
                plateDescription: "Şeffaf spor şişesinde sarı izotonik içecek. Limon dilimi garnish. Beyaz arka plan."
            )
        ]
    }

    // MARK: POST-WORKOUT
    static func postWorkoutMeals(weight: Double, isMale: Bool, goal: UserProfile.Goal) -> [Meal] {
        let scale = weight / 70.0

        return [
            Meal(
                timing: .postWorkout,
                name: "Whey Protein Smoothie",
                description: "En hızlı protein penceresi kapama yöntemi. Sıvı formda hızlı emilir — kas sentezi hemen başlar.",
                calories: scale(320, scale),
                protein: scale(40, scale),
                carbs: scale(35, scale),
                fat: scale(4, scale),
                ingredients: [
                    "Whey protein 1 ölçek (\(Int(scale * 30))g)",
                    "Muz 1 adet",
                    "Süt 200ml",
                    "Buz 4-5 küp",
                    "Kakao tozu 1 tatlı kaşığı (isteğe bağlı)"
                ],
                preparationSteps: [
                    "Tüm malzemeleri blendere koy.",
                    "60 saniye yüksek devirde çal.",
                    "Antrenman bitmeden 30 dakika içinde iç.",
                    "Yavaşça değil — hızlıca iç. Protein penceresi kapanıyor."
                ],
                motivationText: MotivationLibrary.postWorkout.randomElement()!,
                plateDescription: "Uzun cam bardakta çikolatalı-kremsi smoothie, üstünde köpük. Yanında muz. Mermer tezgah, doğal ışık."
            ),
            Meal(
                timing: .postWorkout,
                name: "Pirinç Keki + Yumurta",
                description: "Katı tercih edenler için. Yüksek glisemik indeksli karb + hızlı protein — kaslar için birebir.",
                calories: scale(390, scale),
                protein: scale(38, scale),
                carbs: scale(42, scale),
                fat: scale(7, scale),
                ingredients: [
                    "Pirinç keki 3 adet",
                    "Yumurta \(max(2, Int(scale * 3))) adet",
                    "Az yağlı süt peyniri \(Int(scale * 40))g",
                    "Tuz, karabiber"
                ],
                preparationSteps: [
                    "Yumurtaları hasla veya çırparak pişir — az yağ kullan.",
                    "Pirinç keklerinin üstüne yumurtaları diz.",
                    "Peyniri ek protein kaynağı olarak yanına koy.",
                    "5 dakika içinde bitir — hızlı sindirim önemli."
                ],
                motivationText: MotivationLibrary.postWorkout.randomElement()!,
                plateDescription: "Beyaz kare tabakta yuvarlak pirinç kekleri üstünde yumurta. Sade, saf görünüm. Beton zemin, sert yan ışık."
            ),
            Meal(
                timing: .postWorkout,
                name: "Ton Balığı & Muz",
                description: "Hazırlamak istemeyenler için. Kutuda hazır yüksek protein + doğal karbonhidrat.",
                calories: scale(280, scale),
                protein: scale(36, scale),
                carbs: scale(28, scale),
                fat: scale(3, scale),
                ingredients: [
                    "Konserve ton balığı (suda) 1 kutu (\(Int(scale * 120))g)",
                    "Muz 1 adet",
                    "Limon suyu",
                    "Tuz, karabiber"
                ],
                preparationSteps: [
                    "Ton balığını suyunu süzerek çıkar.",
                    "Limon sık, karıştır.",
                    "Muzla birlikte ye — ikisi ayrı ayrı tüketilir.",
                    "Su içmeyi unutma: 400-500ml hemen."
                ],
                motivationText: MotivationLibrary.postWorkout.randomElement()!,
                plateDescription: "Küçük kasede limonlu ton balığı, yanında soyulmuş muz. Minimal, gerçekçi sporcu yemeği. Doğal ışık."
            )
        ]
    }

    // MARK: KAHVALTI
    static func breakfastMeals(weight: Double, goal: UserProfile.Goal) -> [Meal] {
        let scale = weight / 70.0

        return [
            Meal(
                timing: .breakfast,
                name: "Protein Omlet",
                description: "Güne protein yükleyerek başlamak tokluk hormonunu dengeler, antrenman kapasiteni artırır.",
                calories: scale(420, scale),
                protein: scale(35, scale),
                carbs: scale(18, scale),
                fat: scale(22, scale),
                ingredients: [
                    "Yumurta \(max(2, Int(scale * 3))) adet",
                    "Beyaz peynir \(Int(scale * 50))g",
                    "Ispanak 1 avuç",
                    "Domates 1 adet",
                    "Zeytinyağı 1 tatlı kaşığı",
                    "Tam tahıllı ekmek 1 dilim"
                ],
                preparationSteps: [
                    "Yumurtaları tuzla çırp.",
                    "Tavaya zeytinyağı dök, ıspanak ve domatesi 1 dk kavur.",
                    "Yumurtayı üstüne dök, peyniri serp.",
                    "Kısık ateşte kapakla pişir, 3-4 dk.",
                    "Ekmekle servis et."
                ],
                motivationText: MotivationLibrary.daily.randomElement()!,
                plateDescription: "Yuvarlak siyah döküm tavada pişmiş omlet, üstünde erimiş peynir ve taze ıspanak. Yanında tam buğday ekmek. Ahşap zemin, sabah güneş ışığı."
            ),
            Meal(
                timing: .breakfast,
                name: "Yunan Yoğurdu Kasesi",
                description: "Yavaş sindirilen kazein protein, sabahın uzun saatlerinde kas yıkımını önler.",
                calories: scale(360, scale),
                protein: scale(28, scale),
                carbs: scale(40, scale),
                fat: scale(8, scale),
                ingredients: [
                    "Sade Yunan yoğurdu \(Int(scale * 200))g",
                    "Granola \(Int(scale * 40))g",
                    "Muz yarım",
                    "Çilek veya yaban mersini 1 avuç",
                    "Bal 1 tatlı kaşığı"
                ],
                preparationSteps: [
                    "Yoğurdu derin kaseye koy.",
                    "Granolayı üstüne serp.",
                    "Muz dilimlerini ve meyveleri diz.",
                    "Bal gezdirerek bitir.",
                    "Hemen ye — granola ıslanır."
                ],
                motivationText: MotivationLibrary.daily.randomElement()!,
                plateDescription: "Krem rengi derin kasede beyaz yoğurt, üstünde granola katmanı, kırmızı çilekler ve muz. Renk kontrastı güçlü. Beyaz mermer, üst açı."
            )
        ]
    }

    // MARK: ÖĞLE
    static func lunchMeals(weight: Double, goal: UserProfile.Goal) -> [Meal] {
        let scale = weight / 70.0

        return [
            Meal(
                timing: .lunch,
                name: "Somon & Kinoa Bowl",
                description: "Omega-3 yağ asitleri inflamasyonu düşürür, toparlanmayı hızlandırır. Tam amino asit profilli kinoa ile eşsiz kombinasyon.",
                calories: scale(520, scale),
                protein: scale(44, scale),
                carbs: scale(48, scale),
                fat: scale(16, scale),
                ingredients: [
                    "Somon fileto \(Int(scale * 150))g",
                    "Kinoa \(Int(scale * 80))g (çiğ)",
                    "Avokado yarım",
                    "Kiraz domates 8-10 adet",
                    "Roka 1 avuç",
                    "Limon, zeytinyağı, tuz"
                ],
                preparationSteps: [
                    "Kinoayı 1:2 su oranında 15 dk pişir, soğumaya bırak.",
                    "Somonu tuzla ovuştur, yapışmaz tavada her taraf 3-4 dk pişir.",
                    "Kasede kinoa tabanı, üstüne somon, avokado dilimleri, domates.",
                    "Zeytinyağı + limon dressing ile son.",
                    "Ilık veya oda sıcaklığında servis et."
                ],
                motivationText: MotivationLibrary.daily.randomElement()!,
                plateDescription: "Geniş oval kasede altın kinoa, üstünde kızarmış somon, yeşil avokado dilimleri, kırmızı domatesler. Roka kıvrımları. Temiz, canlı renkler. Üst açı, beton zemin."
            ),
            Meal(
                timing: .lunch,
                name: "Hindi & Sebze Wrap",
                description: "Taşınabilir, pratik sporcu öğünü. Hindi göğsü düşük yağlı yüksek protein kaynağı.",
                calories: scale(440, scale),
                protein: scale(38, scale),
                carbs: scale(42, scale),
                fat: scale(10, scale),
                ingredients: [
                    "Hindi göğsü \(Int(scale * 120))g",
                    "Tam buğday lavaş 1 adet",
                    "Hummus 2 yemek kaşığı",
                    "Marul, domates, salatalık",
                    "Acı sos (isteğe bağlı)"
                ],
                preparationSteps: [
                    "Hindiyi zeytinyağı + baharatla tavada pişir.",
                    "Lavaşı hafifçe ısıt.",
                    "Hummusu lavaşa yay.",
                    "Sebzeleri ve hindiyi ortaya koy, sıkıca sar.",
                    "Diyagonal kes, servis et."
                ],
                motivationText: MotivationLibrary.daily.randomElement()!,
                plateDescription: "Ahşap kesme tahtasında ikiye kesilmiş wrap, içinden sebzeler görünür. Yanında küçük kase hummus. Rustik, doğal ışık."
            )
        ]
    }

    // MARK: AKŞAM
    static func dinnerMeals(weight: Double, goal: UserProfile.Goal) -> [Meal] {
        let scale = weight / 70.0

        return [
            Meal(
                timing: .dinner,
                name: "Fırında Tavuk & Tatlı Patates",
                description: "Akşam öğünü için ideal. Tatlı patates düşük GI, gece boyunca stabil enerji. Toparlanmayı destekler.",
                calories: scale(490, scale),
                protein: scale(45, scale),
                carbs: scale(50, scale),
                fat: scale(10, scale),
                ingredients: [
                    "Tavuk göğsü \(Int(scale * 180))g",
                    "Tatlı patates 1 orta boy",
                    "Brokoli 1 avuç",
                    "Sarımsak 3 diş",
                    "Zeytinyağı, kekik, kırmızı biber, tuz"
                ],
                preparationSteps: [
                    "Fırını 200°C'ye ısıt.",
                    "Tatlı patatesi küp doğra, zeytinyağı + baharatla kapla.",
                    "Tavuğu baharatla, patatese ekle.",
                    "180°C'de 25-30 dk pişir.",
                    "Son 10 dk brokoli ekle.",
                    "Fırından çıkınca 2-3 dk beklet, servis et."
                ],
                motivationText: MotivationLibrary.postWorkout.randomElement()!,
                plateDescription: "Geniş beyaz tabakta bronzlaşmış fırın tavuğu, turuncu tatlı patates küpleri, yeşil brokoli. Sıcak renk paleti. Üst açı, linnen masa örtüsü."
            ),
            Meal(
                timing: .dinner,
                name: "Mercimek Çorbası & Yumurta",
                description: "Vejetaryen seçenek. Mercimek bitkisel protein + demir kaynağı. Yumurta tam amino profili tamamlar.",
                calories: scale(380, scale),
                protein: scale(28, scale),
                carbs: scale(45, scale),
                fat: scale(9, scale),
                ingredients: [
                    "Kırmızı mercimek \(Int(scale * 100))g",
                    "Soğan 1 adet",
                    "Havuç 1 adet",
                    "Domates salçası 1 yemek kaşığı",
                    "Zeytinyağı, kimyon, tuz",
                    "Yumurta \(max(1, Int(scale * 2))) adet (haşlanmış)"
                ],
                preparationSteps: [
                    "Soğan ve havucu zeytinyağında 3 dk kavur.",
                    "Salça ekle, 1 dk daha kavur.",
                    "Mercimek ve 4 su bardağı su ekle, 20 dk kaynat.",
                    "Blenderda pürüzsüz yap.",
                    "Kimyon serp, haşlanmış yumurtayla servis et."
                ],
                motivationText: MotivationLibrary.daily.randomElement()!,
                plateDescription: "Krem rengi derin kasede turuncu mercimek çorbası, ortasında yarım haşlanmış yumurta. Üstünde zeytinyağı damlası ve kırmızı biber. Sıcak, samimi."
            )
        ]
    }

    // MARK: ARA ÖĞÜN
    static func snackMeals(weight: Double, isHeavy: Bool) -> [Meal] {
        return [
            Meal(
                timing: .snack,
                name: "Badem & Peynir",
                description: "Antrenmanlar arası en hızlı protein-yağ kombinasyonu. Uzun tokluk, düşük GI.",
                calories: 210,
                protein: 12,
                carbs: 8,
                fat: 15,
                ingredients: ["Badem \(isHeavy ? "30g" : "20g")", "Az yağlı beyaz peynir 50g"],
                preparationSteps: ["Hazırla, ye. Bu kadar."],
                motivationText: "Kasların büyüdüğü an antrenman değil — beslenme ve uyku. Her iki saatte bir protein.",
                plateDescription: "Küçük ahşap kasede badem, yanında beyaz peynir dilimleri."
            ),
            Meal(
                timing: .snack,
                name: "Cottage Cheese & Bal",
                description: "Özellikle gece antrenman sonrası mükemmel. Kazein protein gece boyunca yavaş salınır.",
                calories: 180,
                protein: 20,
                carbs: 14,
                fat: 3,
                ingredients: ["Lor/cottage cheese 150g", "Bal 1 tatlı kaşığı", "Tarçın"],
                preparationSteps: ["Kaseye lor koy, bal ve tarçın ekle. Servis et."],
                motivationText: "Gece uyurken kasların inşa ediliyor. Kazein protein bu inşaatın çimentosu.",
                plateDescription: "Beyaz kasede kremsi lor, üstünde bal damlası ve tarçın çizgisi."
            )
        ]
    }

    // MARK: - Yardımcı
    private static func scale(_ base: Double, _ factor: Double) -> Double {
        return (base * factor).rounded()
    }
}

private func scale(_ base: Double, _ factor: Double) -> Double {
    return (base * max(0.7, min(factor, 1.5))).rounded()
}
