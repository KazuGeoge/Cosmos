import SwiftUI

struct ArchiveView: View {
    @State private var viewModel: ArchiveViewModel

    private let columns = [
        GridItem(.flexible(), spacing: ArchiveLayout.gridSpacing),
        GridItem(.flexible(), spacing: ArchiveLayout.gridSpacing),
    ]

    @MainActor
    init() {
        _viewModel = State(initialValue: ArchiveViewModel())
    }

    @MainActor
    init(viewModel: ArchiveViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isInitialLoading && viewModel.apods.isEmpty {
                    ArchiveLoadingView()
                } else {
                    archiveGrid
                }
            }
            .navigationTitle("archive.title")
            .toolbarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(CosmosColor.background, for: .navigationBar)
            .background(CosmosColor.background)
        }
    }

    private var archiveGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: ArchiveLayout.gridSpacing) {
                ForEach(viewModel.apods, id: \.date) { apod in
                    NavigationLink {
                        DetailView(apod: apod)
                    } label: {
                        ArchiveGridItemView(apod: apod)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        Task {
                            await viewModel.loadMoreIfNeeded(currentItem: apod)
                        }
                    }
                }
            }
            .padding(ArchiveLayout.contentPadding)

            if viewModel.isLoadingMore {
                ProgressView()
                    .tint(.white)
                    .padding(.vertical, ArchiveLayout.loadingPadding)
            }

            if let errorMessage = viewModel.errorMessage {
                ArchiveErrorView(message: errorMessage) {
                    Task {
                        await viewModel.retry()
                    }
                }
                .padding(.horizontal, ArchiveLayout.contentPadding)
                .padding(.bottom, ArchiveLayout.contentPadding)
            }
        }
        .background(CosmosColor.background)
    }
}

private struct ArchiveGridItemView: View {
    let apod: APOD

    var body: some View {
        Color.clear
            .aspectRatio(ArchiveLayout.thumbnailAspectRatio, contentMode: .fit)
            .overlay {
                ZStack(alignment: .bottomLeading) {
                    ArchiveThumbnailView(apod: apod)

                    LinearGradient(
                        colors: [.clear, CosmosColor.strongOverlay],
                        startPoint: .center,
                        endPoint: .bottom
                    )

                    VStack(alignment: .leading, spacing: ArchiveLayout.captionSpacing) {
                        Text(apod.title)
                            .font(.caption.bold())
                            .lineLimit(2)
                        Text(apod.date)
                            .font(.caption2)
                            .foregroundStyle(CosmosColor.secondaryText)
                    }
                    .foregroundStyle(CosmosColor.primaryText)
                    .padding(ArchiveLayout.captionPadding)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: ArchiveLayout.cornerRadius))
    }
}

private struct ArchiveThumbnailView: View {
    let apod: APOD

    var body: some View {
        if apod.isVideo {
            ZStack {
                LinearGradient(
                    colors: [CosmosColor.videoAccent, CosmosColor.background],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: ArchiveLayout.videoIconSize))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            AsyncImage(url: apod.displayURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                case .failure:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            Image(systemName: "photo")
                                .font(.title)
                                .foregroundStyle(.white.opacity(0.75))
                        }
                @unknown default:
                    Rectangle()
                        .fill(CosmosColor.placeholder)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
    }
}

private struct ArchiveLoadingView: View {
    var body: some View {
        VStack(spacing: ArchiveLayout.loadingSpacing) {
            ProgressView()
                .tint(.white)
            Text("archive.loading")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

private struct ArchiveErrorView: View {
    let message: String
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: ArchiveLayout.errorSpacing) {
            Text(message)
                .font(.footnote)
                .multilineTextAlignment(.center)
            Button(action: retryAction) {
                Label("action.retry", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
    }
}

private enum ArchiveLayout {
    static let gridSpacing = CosmosSpacing.medium
    static let contentPadding = CosmosSpacing.large
    static let loadingPadding = CosmosSpacing.xxLarge
    static let captionPadding: CGFloat = 10
    static let captionSpacing = CosmosSpacing.xSmall
    static let cornerRadius = CosmosRadius.small
    static let thumbnailAspectRatio = CosmosLayout.thumbnailAspectRatio
    static let videoIconSize = CosmosLayout.compactIconSize
    static let loadingSpacing = CosmosSpacing.medium
    static let errorSpacing = CosmosSpacing.medium
}

#Preview {
    ArchiveView(
        viewModel: ArchiveViewModel(
            repository: MockAPODRepository(rangeResponse: [.previewImage, .previewVideo])
        )
    )
}
