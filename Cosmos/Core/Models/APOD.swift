import Foundation

struct APOD: Codable, Equatable {
    let date: String
    let title: String
    let explanation: String
    let url: String
    let hdurl: String?
    let mediaType: String
    let copyright: String?

    var contentType: ContentType {
        ContentType(rawValue: mediaType) ?? .unknown
    }

    var isImage: Bool {
        contentType == .image
    }

    var isVideo: Bool {
        contentType == .video
    }

    var highResolutionURL: String {
        hdurl ?? url
    }

    var displayURL: URL? {
        URL(string: highResolutionURL)
    }

    var standardURL: URL? {
        URL(string: url)
    }

    enum ContentType: String {
        case image
        case video
        case unknown
    }

    enum CodingKeys: String, CodingKey {
        case date
        case title
        case explanation
        case url
        case hdurl
        case copyright
        case mediaType = "media_type"
    }
}
