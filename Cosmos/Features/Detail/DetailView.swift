import SwiftData
import SwiftUI

struct DetailView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DetailViewModel

    @MainActor
    init(apod: APOD) {
        _viewModel = State(initialValue: DetailViewModel(apod: apod))
    }

    @MainActor
    init(viewModel: DetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DetailLayout.sectionSpacing) {
                DetailMediaView(apod: viewModel.apod)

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
                .accessibilityLabel(viewModel.isFavorited ? "Remove Favorite" : "Add Favorite")

                ShareLink(item: viewModel.shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share")
            }
        }
        .task {
            viewModel.configure(
                favoritesRepository: SwiftDataFavoritesRepository(modelContext: modelContext)
            )
        }
    }
}

private struct DetailMediaView: View {
    let apod: APOD

    var body: some View {
        if apod.isVideo {
            VStack(spacing: DetailLayout.videoSpacing) {
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: DetailLayout.videoIconSize))
                Text("Video")
                    .font(.title2.bold())
                if let url = apod.standardURL {
                    Link(destination: url) {
                        Label("Open Video", systemImage: "arrow.up.right.square")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: DetailLayout.mediaHeight)
            .background(
                LinearGradient(
                    colors: [.black, .indigo.opacity(0.85)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            AsyncImage(url: apod.displayURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(.gray.opacity(0.2))
                        .overlay {
                            ProgressView()
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Rectangle()
                        .fill(.gray.opacity(0.2))
                        .overlay {
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    Rectangle()
                        .fill(.gray.opacity(0.2))
                }
            }
            .frame(height: DetailLayout.mediaHeight)
            .clipped()
        }
    }
}

private enum DetailLayout {
    static let contentPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 20
    static let textSpacing: CGFloat = 12
    static let explanationLineSpacing: CGFloat = 4
    static let mediaHeight: CGFloat = 360
    static let videoSpacing: CGFloat = 16
    static let videoIconSize: CGFloat = 64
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
