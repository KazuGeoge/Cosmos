import Foundation

protocol APODRepository {
    func fetchToday() async throws -> APOD
    func fetchRange(start: String, end: String) async throws -> [APOD]
}

final class APIAPODRepository: APODRepository {
    private let apiClient: APIClient
    private let cache: APODCache

    init(
        apiClient: APIClient = APIClient(),
        cache: APODCache = UserDefaultsAPODCache()
    ) {
        self.apiClient = apiClient
        self.cache = cache
    }

    func fetchToday() async throws -> APOD {
        do {
            let apod = try await apiClient.fetchToday()
            saveCache(apod)
            return apod
        } catch {
            if let cachedAPOD = loadCachedAPOD() {
                return cachedAPOD
            }

            throw error
        }
    }

    func fetchRange(start: String, end: String) async throws -> [APOD] {
        try await apiClient.fetchRange(start: start, end: end)
    }

    private func saveCache(_ apod: APOD) {
        do {
            try cache.saveToday(apod)
        } catch {
            assertionFailure("Today APODのキャッシュ保存に失敗しました: \(error.localizedDescription)")
        }
    }

    private func loadCachedAPOD() -> APOD? {
        do {
            return try cache.loadToday()
        } catch {
            assertionFailure("Today APODのキャッシュ読み込みに失敗しました: \(error.localizedDescription)")
            return nil
        }
    }
}

protocol APODCache {
    func saveToday(_ apod: APOD) throws
    func loadToday() throws -> APOD?
}

struct UserDefaultsAPODCache: APODCache {
    private let userDefaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(
        userDefaults: UserDefaults = .standard,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.userDefaults = userDefaults
        self.encoder = encoder
        self.decoder = decoder
    }

    func saveToday(_ apod: APOD) throws {
        let data = try encoder.encode(apod)
        userDefaults.set(data, forKey: APODCacheKey.today)
    }

    func loadToday() throws -> APOD? {
        guard let data = userDefaults.data(forKey: APODCacheKey.today) else {
            return nil
        }

        return try decoder.decode(APOD.self, from: data)
    }
}

private enum APODCacheKey {
    static let today = "todayAPODCache"
}

struct MockAPODRepository: APODRepository {
    enum Response {
        case success(APOD)
        case failure(Error)
    }

    var response: Response
    var rangeResponse: [APOD]

    init(
        response: Response = .success(.previewImage),
        rangeResponse: [APOD] = [.previewImage, .previewVideo]
    ) {
        self.response = response
        self.rangeResponse = rangeResponse
    }

    func fetchToday() async throws -> APOD {
        switch response {
        case .success(let apod):
            return apod
        case .failure(let error):
            throw error
        }
    }

    func fetchRange(start: String, end: String) async throws -> [APOD] {
        rangeResponse
    }
}

extension APOD {
    static let previewImage = APOD(
        date: "2026-07-08",
        title: "Cosmic Cliffs",
        explanation: "A glittering star-forming region rises like a mountain range across the dark.",
        url: "https://apod.nasa.gov/apod/image/xxxx.jpg",
        hdurl: "https://apod.nasa.gov/apod/image/xxxx_hd.jpg",
        mediaType: "image",
        copyright: "NASA"
    )

    static let previewVideo = APOD(
        date: "2026-07-01",
        title: "A Journey Through Orion",
        explanation: "A short video tour through one of the sky's most familiar stellar nurseries.",
        url: "https://www.youtube.com/embed/xxxxxxxx",
        hdurl: nil,
        mediaType: "video",
        copyright: nil
    )
}
