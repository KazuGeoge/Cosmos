import Foundation
import SwiftData

@Model
final class FavoriteItem {
    @Attribute(.unique) var date: String
    var title: String
    var imageURL: String
    var addedAt: Date

    init(date: String, title: String, imageURL: String) {
        self.date = date
        self.title = title
        self.imageURL = imageURL
        self.addedAt = .now
    }
}

extension FavoriteItem {
    static var preview: FavoriteItem {
        FavoriteItem(
            date: "2026-07-08",
            title: "Cosmic Cliffs",
            imageURL: "https://apod.nasa.gov/apod/image/xxxx.jpg"
        )
    }
}
