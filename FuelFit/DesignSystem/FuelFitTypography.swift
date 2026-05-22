import SwiftUI

struct FuelFitFont {
    static func display(_ size: CGFloat = 36) -> Font {
        .custom("Georgia", size: size).italic()
    }

    static func heading(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func label(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .semibold, design: .monospaced)
    }

    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular, design: .default)
    }

    static func caption(_ size: CGFloat = 11) -> Font {
        .system(size: size, weight: .medium, design: .monospaced)
    }
}

extension Text {
    func displayStyle() -> some View {
        self.font(FuelFitFont.display()).foregroundColor(.warmGold)
    }

    func headingStyle() -> some View {
        self.font(FuelFitFont.heading()).foregroundColor(.creamBase)
    }

    func labelStyle() -> some View {
        self.font(FuelFitFont.label())
            .foregroundColor(.warmGold)
            .kerning(2)
            .textCase(.uppercase)
    }

    func bodyStyle() -> some View {
        self.font(FuelFitFont.body()).foregroundColor(.creamBase.opacity(0.85))
    }
}
