import Foundation
import Observation

@MainActor
@Observable
final class ArchiveViewModel {
    private let repository: APODRepository
    private let calendar: Calendar
    private let dateFormatter: DateFormatter

    private(set) var apods: [APOD] = []
    private(set) var isInitialLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?

    private var nextPageEndDate: Date?
    private var canLoadMore = true

    init(
        repository: APODRepository = APIAPODRepository(),
        calendar: Calendar = .current,
        shouldFetchOnInit: Bool = true
    ) {
        self.repository = repository
        self.calendar = calendar

        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = ArchiveDateFormat.apiDate
        self.dateFormatter = formatter

        if shouldFetchOnInit {
            Task {
                await loadInitial()
            }
        }
    }

    func loadInitial() async {
        guard !isInitialLoading else {
            return
        }

        isInitialLoading = true
        errorMessage = nil

        let endDate = calendar.startOfDay(for: Date())
        guard let startDate = calendar.date(
            byAdding: .day,
            value: -(ArchivePaging.pageSizeInDays - ArchivePaging.oneDay),
            to: endDate
        ) else {
            errorMessage = ArchiveErrorMessage.invalidDateRange
            isInitialLoading = false
            return
        }

        do {
            let fetchedAPODs = try await repository.fetchRange(
                start: dateFormatter.string(from: startDate),
                end: dateFormatter.string(from: endDate)
            )
            apods = sortByNewestFirst(fetchedAPODs)
            nextPageEndDate = calendar.date(byAdding: .day, value: -ArchivePaging.oneDay, to: startDate)
            canLoadMore = !fetchedAPODs.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }

        isInitialLoading = false
    }

    func loadMoreIfNeeded(currentItem: APOD) async {
        guard currentItem.date == apods.last?.date else {
            return
        }

        await loadMore()
    }

    func retry() async {
        if apods.isEmpty {
            await loadInitial()
        } else {
            await loadMore()
        }
    }

    private func loadMore() async {
        guard !isLoadingMore, canLoadMore, let endDate = nextPageEndDate else {
            return
        }

        isLoadingMore = true
        errorMessage = nil

        guard let startDate = calendar.date(
            byAdding: .day,
            value: -(ArchivePaging.pageSizeInDays - ArchivePaging.oneDay),
            to: endDate
        ) else {
            errorMessage = ArchiveErrorMessage.invalidDateRange
            isLoadingMore = false
            return
        }

        do {
            let fetchedAPODs = try await repository.fetchRange(
                start: dateFormatter.string(from: startDate),
                end: dateFormatter.string(from: endDate)
            )
            apods.append(contentsOf: sortByNewestFirst(fetchedAPODs))
            nextPageEndDate = calendar.date(byAdding: .day, value: -ArchivePaging.oneDay, to: startDate)
            canLoadMore = !fetchedAPODs.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoadingMore = false
    }

    private func sortByNewestFirst(_ apods: [APOD]) -> [APOD] {
        apods.sorted { lhs, rhs in
            lhs.date > rhs.date
        }
    }
}

private enum ArchivePaging {
    static let pageSizeInDays = 30
    static let oneDay = 1
}

private enum ArchiveDateFormat {
    static let apiDate = "yyyy-MM-dd"
}

private enum ArchiveErrorMessage {
    static let invalidDateRange = "日付範囲を作成できませんでした。"
}
