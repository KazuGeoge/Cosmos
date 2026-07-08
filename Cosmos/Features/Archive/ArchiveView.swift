import SwiftUI

struct ArchiveView: View {
    @State private var viewModel: ArchiveViewModel

    private let columns = [
        GridItem(.flexible(), spacing: ArchiveLayout.gridSpacing),
        GridItem(.flexible(), spacing: ArchiveLayout.gridSpacing),
    ]

    @MainActor
    init(viewModel: ArchiveViewModel = ArchiveViewModel()) {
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
            .navigationTitle("Archive")
            .toolbarTitleDisplayMode(.inline)
            .background(Color.black)
        }
    }

    private var archiveGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: ArchiveLayout.gridSpacing) {
                ForEach(viewModel.apods, id: \.date) { apod in
                    NavigationLink {
                        ArchiveDetailPreviewView(apod: apod)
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
        .background(Color.black)
    }
}

private struct ArchiveGridItemView: View {
    let apod: APOD

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArchiveThumbnailView(apod: apod)

            LinearGradient(
                colors: [.clear, .black.opacity(0.8)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: ArchiveLayout.captionSpacing) {
                Text(apod.title)
                    .font(.caption.bold())
                    .lineLimit(2)
                Text(apod.date)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .foregroundStyle(.white)
            .padding(ArchiveLayout.captionPadding)
        }
        .aspectRatio(ArchiveLayout.thumbnailAspectRatio, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: ArchiveLayout.cornerRadius))
    }
}

private struct ArchiveThumbnailView: View {
    let apod: APOD

    var body: some View {
        if apod.isVideo {
            ZStack {
                LinearGradient(
                    colors: [.indigo.opacity(0.85), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "play.rectangle.fill")
                    .font(.system(size: ArchiveLayout.videoIconSize))
                    .foregroundStyle(.white)
            }
        } else {
            AsyncImage(url: apod.displayURL) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(.gray.opacity(0.28))
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    Rectangle()
                        .fill(.gray.opacity(0.28))
                        .overlay {
                            Image(systemName: "photo")
                                .font(.title)
                                .foregroundStyle(.white.opacity(0.75))
                        }
                @unknown default:
                    Rectangle()
                        .fill(.gray.opacity(0.28))
                }
            }
        }
    }
}

private struct ArchiveDetailPreviewView: View {
    let apod: APOD

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ArchiveLayout.detailSpacing) {
                ArchiveThumbnailView(apod: apod)
                    .aspectRatio(ArchiveLayout.detailAspectRatio, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: ArchiveLayout.cornerRadius))

                Text(apod.title)
                    .font(.title.bold())
                Text(apod.date)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(apod.explanation)
                    .font(.body)
                    .lineSpacing(ArchiveLayout.explanationLineSpacing)
            }
            .padding(ArchiveLayout.contentPadding)
        }
        .navigationTitle(apod.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ArchiveLoadingView: View {
    var body: some View {
        VStack(spacing: ArchiveLayout.loadingSpacing) {
            ProgressView()
                .tint(.white)
            Text("Loading Archive")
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
                Label("Retry", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
    }
}

private enum ArchiveLayout {
    static let gridSpacing: CGFloat = 12
    static let contentPadding: CGFloat = 16
    static let loadingPadding: CGFloat = 24
    static let captionPadding: CGFloat = 10
    static let captionSpacing: CGFloat = 4
    static let cornerRadius: CGFloat = 8
    static let thumbnailAspectRatio: CGFloat = 0.78
    static let detailAspectRatio: CGFloat = 1.33
    static let videoIconSize: CGFloat = 42
    static let detailSpacing: CGFloat = 14
    static let explanationLineSpacing: CGFloat = 4
    static let loadingSpacing: CGFloat = 12
    static let errorSpacing: CGFloat = 12
}

#Preview {
    ArchiveView(
        viewModel: ArchiveViewModel(
            repository: MockAPODRepository(rangeResponse: [.previewImage, .previewVideo])
        )
    )
}
