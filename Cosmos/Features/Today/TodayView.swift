import SwiftUI

struct TodayView: View {
    @State private var viewModel: TodayViewModel
    @Namespace private var heroNamespace

    @MainActor
    init() {
        _viewModel = State(initialValue: TodayViewModel())
    }

    @MainActor
    init(viewModel: TodayViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                switch viewModel.state {
                case .loading:
                    TodayLoadingView()
                case .success(let apod):
                    NavigationLink {
                        DetailView(
                            apod: apod,
                            heroNamespace: heroNamespace,
                            heroID: TodayHero.id(for: apod)
                        )
                    } label: {
                        TodayContentView(apod: apod, heroNamespace: heroNamespace)
                    }
                    .buttonStyle(.plain)
                case .error(let message):
                    TodayErrorView(message: message) {
                        Task {
                            await viewModel.fetchToday()
                        }
                    }
                }
            }
            .background(CosmosColor.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct TodayContentView: View {
    let apod: APOD
    let heroNamespace: Namespace.ID
    @State private var extractedColor = CosmosColor.background

    var body: some View {
        GeometryReader { proxy in
            let minY = proxy.frame(in: .global).minY
            let parallaxOffset = min(
                max(-minY, -CosmosLayout.todayParallaxRange),
                CosmosLayout.todayParallaxRange
            )

            ZStack(alignment: .bottom) {
                TodayBackgroundGradient(accentColor: extractedColor)

                TodayMediaView(
                    apod: apod,
                    heroNamespace: heroNamespace,
                    heroID: TodayHero.id(for: apod)
                )
                .offset(y: parallaxOffset * TodayLayout.parallaxMultiplier)

                ScrollView {
                    VStack(alignment: .leading, spacing: TodayLayout.textSpacing) {
                        Text(apod.title)
                            .font(.largeTitle.bold())
                        Text(apod.date)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(apod.explanation)
                            .font(.body)
                            .lineSpacing(CosmosLayout.explanationLineSpacing)
                        if let copyright = apod.copyright {
                            Text(copyright)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(CosmosSpacing.xxLarge)
                    .padding(.top, CosmosLayout.todayContentTopPadding)
                    .background(
                        LinearGradient(
                            colors: [
                                .clear,
                                extractedColor.opacity(TodayLayout.extractedColorOverlayOpacity),
                                CosmosColor.background,
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .contentShape(Rectangle())
                }
                .frame(maxHeight: CosmosLayout.todayContentHeight)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .ignoresSafeArea()
        }
        .task(id: apod.date) {
            await updateExtractedColor()
        }
    }

    private func updateExtractedColor() async {
        guard apod.isImage else {
            extractedColor = CosmosColor.videoAccent
            return
        }

        extractedColor = await ImageColorExtractor.dominantColor(from: apod.displayURL)
            ?? CosmosColor.background
    }
}

private struct TodayBackgroundGradient: View {
    let accentColor: Color

    var body: some View {
        LinearGradient(
            colors: [
                accentColor.opacity(TodayLayout.backgroundAccentOpacity),
                CosmosColor.background,
                CosmosColor.background,
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

private struct TodayMediaView: View {
    let apod: APOD
    let heroNamespace: Namespace.ID
    let heroID: String

    var body: some View {
        if apod.isVideo {
            TodayVideoView(apod: apod)
        } else {
            TodayImageView(apod: apod, heroNamespace: heroNamespace, heroID: heroID)
        }
    }
}

private struct TodayImageView: View {
    let apod: APOD
    let heroNamespace: Namespace.ID
    let heroID: String

    var body: some View {
        AsyncImage(url: apod.displayURL) { phase in
            switch phase {
            case .empty:
                TodayLoadingView()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .matchedGeometryEffect(id: heroID, in: heroNamespace)
            case .failure:
                CosmosColor.background.overlay {
                    Image(systemName: "photo")
                        .font(.system(size: CosmosLayout.mediumIconSize))
                        .foregroundStyle(CosmosColor.secondaryText)
                }
            @unknown default:
                CosmosColor.background
            }
        }
    }
}

private struct TodayVideoView: View {
    let apod: APOD

    var body: some View {
        VStack(spacing: CosmosSpacing.xLarge) {
            Image(systemName: "play.rectangle.fill")
                .font(.system(size: CosmosLayout.heroIconSize))
                .foregroundStyle(CosmosColor.primaryText)

            Text("media.video")
                .font(.title.bold())
                .foregroundStyle(CosmosColor.primaryText)

            if let url = apod.standardURL {
                Link(destination: url) {
                    Label("media.openVideo", systemImage: "arrow.up.right.square")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [
                    CosmosColor.background,
                    Color.indigo.opacity(TodayLayout.videoAccentOpacity),
                    CosmosColor.background,
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

private struct TodayLoadingView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    CosmosColor.background,
                    Color.gray.opacity(TodayLayout.loadingAccentOpacity),
                    CosmosColor.background,
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ProgressView()
                .tint(CosmosColor.primaryText)
                .scaleEffect(CosmosLayout.loadingScale)
        }
        .ignoresSafeArea()
    }
}

private struct TodayErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: CosmosSpacing.large) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: CosmosLayout.compactIconSize))
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
            Button(action: retryAction) {
                Label("action.retry", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(CosmosColor.primaryText)
        .padding(CosmosSpacing.xxLarge)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CosmosColor.background)
    }
}

private enum TodayLayout {
    static let textSpacing = CosmosSpacing.medium
    static let parallaxMultiplier: CGFloat = 0.28
    static let videoAccentOpacity: CGFloat = 0.8
    static let loadingAccentOpacity: CGFloat = 0.45
    static let extractedColorOverlayOpacity: CGFloat = 0.42
    static let backgroundAccentOpacity: CGFloat = 0.36
}

#Preview("Image") {
    TodayView(
        viewModel: TodayViewModel(
            repository: MockAPODRepository(response: .success(.previewImage))
        )
    )
}

#Preview("Video") {
    TodayView(
        viewModel: TodayViewModel(
            repository: MockAPODRepository(response: .success(.previewVideo))
        )
    )
}
