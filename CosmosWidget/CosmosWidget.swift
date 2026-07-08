import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import WidgetKit

struct CosmosWidgetEntry: TimelineEntry {
    let date: Date
    let state: CosmosWidgetState
}

enum CosmosWidgetState {
    case placeholder
    case loaded(APOD, Data?)
    case failure(String)
}

struct CosmosWidgetProvider: TimelineProvider {
    private let repository: APODRepository
    private let session: URLSession

    init(
        repository: APODRepository = APIAPODRepository(),
        session: URLSession = .shared
    ) {
        self.repository = repository
        self.session = session
    }

    func placeholder(in context: Context) -> CosmosWidgetEntry {
        CosmosWidgetEntry(date: Date(), state: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (CosmosWidgetEntry) -> Void) {
        completion(CosmosWidgetEntry(date: Date(), state: .loaded(.previewImage, nil)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CosmosWidgetEntry>) -> Void) {
        Task {
            let entry: CosmosWidgetEntry

            do {
                let apod = try await repository.fetchToday()
                let imageData = await fetchImageData(for: apod)
                entry = CosmosWidgetEntry(date: Date(), state: .loaded(apod, imageData))
            } catch {
                entry = CosmosWidgetEntry(date: Date(), state: .failure(error.localizedDescription))
            }

            completion(Timeline(entries: [entry], policy: .after(nextRefreshDate())))
        }
    }

    private func fetchImageData(for apod: APOD) async -> Data? {
        guard apod.isImage, let url = apod.standardURL else {
            return nil
        }

        do {
            let (data, _) = try await session.data(from: url)
            return data
        } catch {
            return nil
        }
    }

    private func nextRefreshDate() -> Date {
        Calendar.current.date(
            byAdding: .hour,
            value: WidgetTimeline.refreshIntervalHours,
            to: Date()
        ) ?? Date().addingTimeInterval(WidgetTimeline.fallbackRefreshInterval)
    }
}

struct CosmosWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: CosmosWidgetEntry

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            widgetBackground
            widgetContent
        }
        .containerBackground(CosmosColor.background, for: .widget)
    }

    @ViewBuilder
    private var widgetBackground: some View {
        switch entry.state {
        case .loaded(let apod, let imageData) where apod.isImage:
            if let cgImage = WidgetImageDecoder.cgImage(from: imageData) {
                Image(decorative: cgImage, scale: WidgetLayout.imageScale, orientation: .up)
                    .resizable()
                    .scaledToFill()
            } else {
                WidgetFallbackBackground()
            }
        case .loaded(let apod, _) where apod.isVideo:
            WidgetVideoBackground()
        default:
            WidgetFallbackBackground()
        }
    }

    @ViewBuilder
    private var widgetContent: some View {
        switch entry.state {
        case .placeholder:
            WidgetTextContent(
                title: APOD.previewImage.title,
                date: APOD.previewImage.date,
                showsDescription: family == .systemMedium
            )
        case .loaded(let apod, _):
            WidgetTextContent(
                title: apod.title,
                date: apod.date,
                showsDescription: family == .systemMedium,
                description: apod.isVideo ? WidgetCopy.videoDescription : apod.explanation
            )
        case .failure(let message):
            WidgetFailureContent(message: message)
        }
    }
}

private struct WidgetTextContent: View {
    let title: String
    let date: String
    let showsDescription: Bool
    var description: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: WidgetLayout.textSpacing) {
            Text(date)
                .font(.caption2.bold())
                .foregroundStyle(CosmosColor.secondaryText)
            Text(title)
                .font(.headline.bold())
                .lineLimit(showsDescription ? WidgetLayout.mediumTitleLineLimit : WidgetLayout.smallTitleLineLimit)
            if showsDescription, let description {
                Text(description)
                    .font(.caption)
                    .lineLimit(WidgetLayout.descriptionLineLimit)
                    .foregroundStyle(CosmosColor.secondaryText)
            }
        }
        .foregroundStyle(CosmosColor.primaryText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(WidgetLayout.contentPadding)
        .background(
            LinearGradient(
                colors: [.clear, CosmosColor.strongOverlay],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

private struct WidgetFailureContent: View {
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: WidgetLayout.textSpacing) {
            Image(systemName: "exclamationmark.triangle")
                .font(.headline)
            Text(WidgetCopy.failureTitle)
                .font(.headline.bold())
            Text(message)
                .font(.caption2)
                .lineLimit(WidgetLayout.failureLineLimit)
        }
        .foregroundStyle(CosmosColor.primaryText)
        .padding(WidgetLayout.contentPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    }
}

private struct WidgetFallbackBackground: View {
    var body: some View {
        LinearGradient(
            colors: [CosmosColor.videoAccent, CosmosColor.background],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct WidgetVideoBackground: View {
    var body: some View {
        ZStack {
            WidgetFallbackBackground()
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: WidgetLayout.videoIconSize))
                .foregroundStyle(CosmosColor.primaryText.opacity(WidgetLayout.videoIconOpacity))
        }
    }
}

private enum WidgetImageDecoder {
    static func cgImage(from data: Data?) -> CGImage? {
        guard
            let data,
            let source = CGImageSourceCreateWithData(data as CFData, nil)
        else {
            return nil
        }

        return CGImageSourceCreateImageAtIndex(source, WidgetImageLayout.sourceIndex, nil)
    }
}

private enum WidgetTimeline {
    static let refreshIntervalHours = 6
    static let fallbackRefreshInterval: TimeInterval = 21_600
}

private enum WidgetLayout {
    static let contentPadding = CosmosSpacing.medium
    static let textSpacing = CosmosSpacing.xSmall
    static let imageScale: CGFloat = 1
    static let smallTitleLineLimit = 4
    static let mediumTitleLineLimit = 2
    static let descriptionLineLimit = 2
    static let failureLineLimit = 3
    static let videoIconSize: CGFloat = 44
    static let videoIconOpacity = 0.8
}

private enum WidgetImageLayout {
    static let sourceIndex = 0
}

private enum WidgetCopy {
    static let failureTitle = "APODを取得できません"
    static let videoDescription = "Today's APOD is a video."
}

struct CosmosWidget: Widget {
    let kind = WidgetKind.apod

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CosmosWidgetProvider()) { entry in
            CosmosWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Cosmos")
        .description("今日のNASA APODを表示します。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct CosmosWidgetBundle: WidgetBundle {
    var body: some Widget {
        CosmosWidget()
    }
}

private enum WidgetKind {
    static let apod = "CosmosWidget"
}
