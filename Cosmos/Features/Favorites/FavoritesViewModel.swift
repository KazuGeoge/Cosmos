import Foundation
import Observation

@MainActor
@Observable
final class FavoritesViewModel {
    private var repository: FavoritesRepository?
    private(set) var favorites: [FavoriteItem] = []

    init(repository: FavoritesRepository? = nil) {
        self.repository = repository
        refresh()
    }

    func configure(repository: FavoritesRepository) {
        self.repository = repository
        refresh()
    }

    func refresh() {
        favorites = repository?.fetchAll() ?? []
    }

    func remove(date: String) {
        repository?.remove(date: date)
        refresh()
    }
}
