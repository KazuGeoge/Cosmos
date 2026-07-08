import Foundation
import Observation

@MainActor
@Observable
final class TodayViewModel {
    enum State: Equatable {
        case loading
        case success(APOD)
        case error(String)
    }

    private let repository: APODRepository
    private(set) var state: State = .loading

    init(repository: APODRepository = APIAPODRepository(), shouldFetchOnInit: Bool = true) {
        self.repository = repository

        if shouldFetchOnInit {
            Task {
                await fetchToday()
            }
        }
    }

    func fetchToday() async {
        state = .loading

        do {
            // TODO: Phase 2でオフラインキャッシュを参照する。
            let apod = try await repository.fetchToday()
            state = .success(apod)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
