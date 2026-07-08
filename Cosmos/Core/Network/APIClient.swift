import Foundation

struct APIClient {
    private let session: URLSession
    private let baseURL: URL
    private let apiKeyProvider: () -> String?

    init(
        session: URLSession = .shared,
        baseURL: URL = APIClient.defaultBaseURL,
        apiKeyProvider: @escaping () -> String? = {
            Bundle.main.object(forInfoDictionaryKey: APIClient.infoPlistAPIKeyName) as? String
                ?? Bundle.main.object(forInfoDictionaryKey: APIClient.legacyInfoPlistAPIKeyName) as? String
        }
    ) {
        self.session = session
        self.baseURL = baseURL
        self.apiKeyProvider = apiKeyProvider
    }

    private static var defaultBaseURL: URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "api.nasa.gov"
        components.path = "/planetary/apod"

        return components.url ?? URL(fileURLWithPath: "/")
    }

    private static let infoPlistAPIKeyName = "NASAAPIKey"
    private static let legacyInfoPlistAPIKeyName = "NASA_API_KEY"

    func fetchToday() async throws -> APOD {
        try await fetchAPOD(date: nil)
    }

    func fetchAPOD(date: String?) async throws -> APOD {
        var queryItems: [URLQueryItem] = []
        if let date {
            queryItems.append(URLQueryItem(name: "date", value: date))
        }

        return try await request(queryItems: queryItems)
    }

    func fetchRange(start: String, end: String) async throws -> [APOD] {
        try await request(
            queryItems: [
                URLQueryItem(name: "start_date", value: start),
                URLQueryItem(name: "end_date", value: end),
            ]
        )
    }

    private func request<Response: Decodable>(queryItems: [URLQueryItem]) async throws -> Response {
        guard let apiKey = apiKeyProvider(), !apiKey.isEmpty else {
            throw APIClientError.missingAPIKey
        }

        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "api_key", value: apiKey)] + queryItems

        guard let url = components?.url else {
            throw APIClientError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIClientError.invalidResponse
            }

            switch httpResponse.statusCode {
            case 200..<300:
                return try JSONDecoder().decode(Response.self, from: data)
            case 400:
                throw APIClientError.badRequest
            case 429:
                throw APIClientError.rateLimited
            default:
                throw APIClientError.serverError(statusCode: httpResponse.statusCode)
            }
        } catch let error as APIClientError {
            throw error
        } catch let error as DecodingError {
            throw APIClientError.decodingFailed(error)
        } catch {
            throw APIClientError.networkError(error)
        }
    }
}

enum APIClientError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case badRequest
    case rateLimited
    case serverError(statusCode: Int)
    case decodingFailed(DecodingError)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "NASA APIキーが設定されていません。"
        case .invalidURL:
            return "APIのURLを作成できませんでした。"
        case .invalidResponse:
            return "APIレスポンスを読み取れませんでした。"
        case .badRequest:
            return "日付指定が正しくありません。"
        case .rateLimited:
            return "APIの利用上限に達しました。時間を置いて再試行してください。"
        case .serverError(let statusCode):
            return "APIでエラーが発生しました。ステータスコード: \(statusCode)"
        case .decodingFailed:
            return "APIレスポンスの形式が想定と異なります。"
        case .networkError:
            return "ネットワーク接続を確認してください。"
        }
    }

    static func == (lhs: APIClientError, rhs: APIClientError) -> Bool {
        switch (lhs, rhs) {
        case (.missingAPIKey, .missingAPIKey),
             (.invalidURL, .invalidURL),
             (.invalidResponse, .invalidResponse),
             (.badRequest, .badRequest),
             (.rateLimited, .rateLimited):
            return true
        case let (.serverError(lhsCode), .serverError(rhsCode)):
            return lhsCode == rhsCode
        case (.decodingFailed, .decodingFailed),
             (.networkError, .networkError):
            return true
        default:
            return false
        }
    }
}

/*
 Info.plist設定手順:
 1. Config/Config.xcconfig に NASA_API_KEY = your_api_key を定義する。
 2. XcodeのBuild Settingsで各Configurationに Config.xcconfig を紐づける。
 3. TargetのInfoに NASAAPIKey = $(NASA_API_KEY) を追加する。
 */
