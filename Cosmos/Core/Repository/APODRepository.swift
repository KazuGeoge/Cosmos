import Foundation

protocol APODRepository {
    func fetchToday() async throws -> APOD
    func fetchRange(start: String, end: String) async throws -> [APOD]
}

final class APIAPODRepository: APODRepository {
    private let apiClient: APIClient

    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchToday() async throws -> APOD {
        try await apiClient.fetchToday()
    }

    func fetchRange(start: String, end: String) async throws -> [APOD] {
        try await apiClient.fetchRange(start: start, end: end)
    }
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
