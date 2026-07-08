import Foundation
import SwiftData

@MainActor
protocol FavoritesRepository {
    func add(_ item: FavoriteItem)
    func remove(date: String)
    func fetchAll() -> [FavoriteItem]
    func isFavorited(date: String) -> Bool
}

@MainActor
final class SwiftDataFavoritesRepository: FavoritesRepository {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func add(_ item: FavoriteItem) {
        guard !isFavorited(date: item.date) else {
            return
        }

        modelContext.insert(item)
        saveChanges()
    }

    func remove(date: String) {
        let descriptor = FetchDescriptor<FavoriteItem>(
            predicate: #Predicate { item in
                item.date == date
            }
        )

        do {
            let items = try modelContext.fetch(descriptor)
            for item in items {
                modelContext.delete(item)
            }
            saveChanges()
        } catch {
            assertionFailure("お気に入り削除に失敗しました: \(error.localizedDescription)")
        }
    }

    func fetchAll() -> [FavoriteItem] {
        var descriptor = FetchDescriptor<FavoriteItem>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        descriptor.fetchLimit = FetchLimit.defaultLimit

        do {
            return try modelContext.fetch(descriptor)
        } catch {
            assertionFailure("お気に入り一覧の取得に失敗しました: \(error.localizedDescription)")
            return []
        }
    }

    func isFavorited(date: String) -> Bool {
        var descriptor = FetchDescriptor<FavoriteItem>(
            predicate: #Predicate { item in
                item.date == date
            }
        )
        descriptor.fetchLimit = FetchLimit.singleItem

        do {
            let items = try modelContext.fetch(descriptor)
            return !items.isEmpty
        } catch {
            assertionFailure("お気に入り状態の取得に失敗しました: \(error.localizedDescription)")
            return false
        }
    }

    private func saveChanges() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("お気に入りデータの保存に失敗しました: \(error.localizedDescription)")
        }
    }
}

private enum FetchLimit {
    static let singleItem = 1
    static let defaultLimit = 1000
}

@MainActor
final class PreviewFavoritesRepository: FavoritesRepository {
    private var items: [FavoriteItem]

    init(items: [FavoriteItem] = [.preview]) {
        self.items = items
    }

    func add(_ item: FavoriteItem) {
        guard !isFavorited(date: item.date) else {
            return
        }

        items.append(item)
    }

    func remove(date: String) {
        items.removeAll { item in
            item.date == date
        }
    }

    func fetchAll() -> [FavoriteItem] {
        items.sorted { lhs, rhs in
            lhs.addedAt > rhs.addedAt
        }
    }

    func isFavorited(date: String) -> Bool {
        items.contains { item in
            item.date == date
        }
    }
}
