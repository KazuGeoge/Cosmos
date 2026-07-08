import Foundation
import Observation

@MainActor
@Observable
final class DetailViewModel {
    let apod: APOD
    private var favoritesRepository: FavoritesRepository?
    private(set) var isFavorited = false

    init(apod: APOD, favoritesRepository: FavoritesRepository? = nil) {
        self.apod = apod
        self.favoritesRepository = favoritesRepository
        refreshFavoriteState()
    }

    func configure(favoritesRepository: FavoritesRepository) {
        self.favoritesRepository = favoritesRepository
        refreshFavoriteState()
    }

    func toggleFavorite() {
        guard let favoritesRepository else {
            return
        }

        if isFavorited {
            favoritesRepository.remove(date: apod.date)
        } else {
            let item = FavoriteItem(
                date: apod.date,
                title: apod.title,
                imageURL: apod.highResolutionURL,
                explanation: apod.explanation,
                mediaType: apod.mediaType
            )
            favoritesRepository.add(item)
        }

        refreshFavoriteState()
    }

    var shareText: String {
        "\(apod.title)\n\(apod.date)\n\n\(apod.explanation)"
    }

    private func refreshFavoriteState() {
        isFavorited = favoritesRepository?.isFavorited(date: apod.date) ?? false
    }
}
