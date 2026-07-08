import SwiftData
import SwiftUI

struct DetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DetailViewModel
    private let heroNamespace: Namespace.ID?
    private let heroID: String?

    @MainActor
    init(apod: APOD, heroNamespace: Namespace.ID? = nil, heroID: String? = nil) {
        _viewModel = State(initialValue: DetailViewModel(apod: apod))
        self.heroNamespace = heroNamespace
        self.heroID = heroID
    }

    @MainActor
    init(viewModel: DetailViewModel) {
        _viewModel = State(initialValue: viewModel)
        heroNamespace = nil
        heroID = nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DetailLayout.sectionSpacing) {
                DetailMediaView(
                    apod: viewModel.apod,
                    heroNamespace: heroNamespace,
                    heroID: heroID
                )

                VStack(alignment: .leading, spacing: DetailLayout.textSpacing) {
                    Text(viewModel.apod.title)
                        .font(.title.bold())
                    Text(viewModel.apod.date)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(viewModel.apod.explanation)
                        .font(.body)
                        .lineSpacing(DetailLayout.explanationLineSpacing)
                    if let copyright = viewModel.apod.copyright {
                        Text(copyright)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, DetailLayout.contentPadding)
            }
            .padding(.bottom, DetailLayout.contentPadding)
        }
        .navigationTitle(viewModel.apod.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    viewModel.toggleFavorite()
                } label: {
                    Image(systemName: viewModel.isFavorited ? "star.fill" : "star")
                }
                .accessibilityLabel(favoriteAccessibilityLabel)

                ShareLink(item: viewModel.shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("action.share")
            }
        }
        .task {
            viewModel.configure(
                favoritesRepository: SwiftDataFavoritesRepository(modelContext: modelContext)
            )
        }
    }

    private var favoriteAccessibilityLabel: LocalizedStringKey {
        viewModel.isFavorited ? "favorite.remove" : "favorite.add"
    }
}

private struct DetailMediaView: View {
    let apod: APOD
    let heroNamespace: Namespace.ID?
    let heroID: String?

    var body: some View {
        if apod.isVideo {
            VStack(spacing: DetailLayout.videoSpacing) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: DetailLayout.videoIconSize))
                Text("media.video")
                    .font(.title2.bold())
                if let url = apod.standardURL {
                    Link(destination: url) {
                        Label("media.openVideo", systemImage: "arrow.up.right.square")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: DetailLayout.mediaHeight)
            .background(
                LinearGradient(
                    colors: [CosmosColor.background, CosmosColor.videoAccent],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            AsyncImage(url: apod.displayURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            ProgressView()
                        }
                case .success(let image):
                    detailImage(image)
                case .failure:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                }
            }
            .frame(height: DetailLayout.mediaHeight)
            .clipped()
        }
    }

    @ViewBuilder
    private func detailImage(_ image: Image) -> some View {
        let imageView = image
            .resizable()
            .scaledToFill()

        if let heroNamespace, let heroID {
            imageView.matchedGeometryEffect(id: heroID, in: heroNamespace)
        } else {
            imageView
        }
    }
}

private enum DetailLayout {
    static let contentPadding = CosmosSpacing.xLarge
    static let sectionSpacing = CosmosSpacing.xLarge
    static let textSpacing = CosmosSpacing.medium
    static let explanationLineSpacing = CosmosLayout.explanationLineSpacing
    static let mediaHeight = CosmosLayout.detailMediaHeight
    static let videoSpacing = CosmosSpacing.large
    static let videoIconSize = CosmosLayout.largeIconSize
}

#Preview {
    NavigationStack {
        DetailView(
            viewModel: DetailViewModel(
                apod: .previewImage,
                favoritesRepository: PreviewFavoritesRepository()
            )
        )
    }
}
