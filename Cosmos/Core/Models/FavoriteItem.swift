import Foundation
import SwiftData

@Model
final class FavoriteItem {
    @Attribute(.unique) var date: String
    var title: String
    var imageURL: String
    var explanation: String = ""
    var mediaType: String = APOD.ContentType.image.rawValue
    var addedAt: Date

    init(
        date: String,
        title: String,
        imageURL: String,
        explanation: String = "",
        mediaType: String = APOD.ContentType.image.rawValue
    ) {
        self.date = date
        self.title = title
        self.imageURL = imageURL
        self.explanation = explanation
        self.mediaType = mediaType
        self.addedAt = .now
    }

    var apod: APOD {
        APOD(
            date: date,
            title: title,
            explanation: explanation,
            url: imageURL,
            hdurl: imageURL,
            mediaType: mediaType,
            copyright: nil
        )
    }
}

extension FavoriteItem {
    static var preview: FavoriteItem {
        FavoriteItem(
            date: "2026-07-08",
            title: "Cosmic Cliffs",
            imageURL: "https://apod.nasa.gov/apod/image/xxxx.jpg",
            explanation: "A glittering star-forming region rises like a mountain range across the dark.",
            mediaType: APOD.ContentType.image.rawValue
        )
    }
}
