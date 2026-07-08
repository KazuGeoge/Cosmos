import SwiftUI

enum CosmosColor {
    static let background = Color.black
    static let primaryText = Color.white
    static let secondaryText = Color.white.opacity(0.75)
    static let placeholder = Color.gray.opacity(0.28)
    static let overlay = Color.black.opacity(0.72)
    static let strongOverlay = Color.black.opacity(0.8)
    static let videoAccent = Color.indigo.opacity(0.85)
}

enum CosmosSpacing {
    static let xSmall: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let xLarge: CGFloat = 20
    static let xxLarge: CGFloat = 24
}

enum CosmosRadius {
    static let small: CGFloat = 8
}

enum CosmosLayout {
    static let thumbnailAspectRatio: CGFloat = 0.78
    static let compactIconSize: CGFloat = 42
    static let mediumIconSize: CGFloat = 48
    static let largeIconSize: CGFloat = 64
    static let heroIconSize: CGFloat = 72
    static let detailMediaHeight: CGFloat = 360
    static let todayContentHeight: CGFloat = 360
    static let todayContentTopPadding: CGFloat = 120
    static let todayParallaxRange: CGFloat = 80
    static let loadingScale: CGFloat = 1.4
    static let explanationLineSpacing: CGFloat = 4
}

enum TodayHero {
    static func id(for apod: APOD) -> String {
        "todayHero-\(apod.date)"
    }
}
