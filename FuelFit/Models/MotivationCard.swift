import Foundation

struct MotivationCard: Identifiable, Codable {
    let id: UUID
    var quote: String
    var author: String
    var imageURL: String?
    var date: Date
    var category: Category

    enum Category: String, Codable, CaseIterable {
        case performance = "Performans"
        case nutrition = "Beslenme"
        case mindset = "Zihin"
        case recovery = "Toparlanma"
    }

    init(
        id: UUID = UUID(),
        quote: String,
        author: String = "FuelFit",
        imageURL: String? = nil,
        date: Date = Date(),
        category: Category = .performance
    ) {
        self.id = id
        self.quote = quote
        self.author = author
        self.imageURL = imageURL
        self.date = date
        self.category = category
    }

    static let samples: [MotivationCard] = [
        MotivationCard(
            quote: "Tabağın güzel göründüğünde, yemeği hak ettiğini hissedersin.",
            author: "FuelFit Manifestosu",
            category: .nutrition
        ),
        MotivationCard(
            quote: "Vücudun bir makine değil, her gün optimize ettiğin bir şaheser.",
            author: "FuelFit",
            category: .mindset
        ),
        MotivationCard(
            quote: "Bugün ne yersen, yarın ne olursun. Seç.",
            author: "FuelFit",
            category: .performance
        ),
        MotivationCard(
            quote: "Toparlanma, zayıflık değil — bir sonraki savaşa hazırlık.",
            author: "FuelFit",
            category: .recovery
        )
    ]
}

struct ArchiveEntry: Identifiable, Codable {
    let id: UUID
    var date: Date
    var meal: Meal
    var photoPath: String?
    var notes: String

    init(id: UUID = UUID(), date: Date = Date(), meal: Meal, photoPath: String? = nil, notes: String = "") {
        self.id = id
        self.date = date
        self.meal = meal
        self.photoPath = photoPath
        self.notes = notes
    }
}
