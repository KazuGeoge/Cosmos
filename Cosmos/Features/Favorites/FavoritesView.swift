import SwiftData
import SwiftUI

struct FavoritesView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: FavoritesViewModel

    @MainActor
    init() {
        _viewModel = State(initialValue: FavoritesViewModel())
    }

    @MainActor
    init(viewModel: FavoritesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.favorites.isEmpty {
                    FavoritesEmptyView()
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favorites")
            .toolbarTitleDisplayMode(.inline)
            .task {
                viewModel.configure(
                    repository: SwiftDataFavoritesRepository(modelContext: modelContext)
                )
            }
        }
    }

    private var favoritesList: some View {
        List {
            ForEach(viewModel.favorites, id: \.date) { item in
                NavigationLink {
                    DetailView(apod: item.apod)
                } label: {
                    FavoritesRowView(item: item)
                }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.remove(date: item.date)
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.plain)
        .refreshable {
            viewModel.refresh()
        }
    }
}

private struct FavoritesRowView: View {
    let item: FavoriteItem

    var body: some View {
        HStack(spacing: FavoritesLayout.rowSpacing) {
            AsyncImage(url: URL(string: item.imageURL)) { phase in
                switch phase {
                case .empty:
                    RoundedRectangle(cornerRadius: FavoritesLayout.thumbnailCornerRadius)
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            ProgressView()
                        }
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    RoundedRectangle(cornerRadius: FavoritesLayout.thumbnailCornerRadius)
                        .fill(CosmosColor.placeholder)
                        .overlay {
                            Image(systemName: "photo")
                                .foregroundStyle(.secondary)
                        }
                @unknown default:
                    RoundedRectangle(cornerRadius: FavoritesLayout.thumbnailCornerRadius)
                        .fill(CosmosColor.placeholder)
                }
            }
            .frame(width: FavoritesLayout.thumbnailSize, height: FavoritesLayout.thumbnailSize)
            .clipShape(RoundedRectangle(cornerRadius: FavoritesLayout.thumbnailCornerRadius))

            VStack(alignment: .leading, spacing: FavoritesLayout.textSpacing) {
                Text(item.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(item.date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, FavoritesLayout.rowVerticalPadding)
    }
}

private struct FavoritesEmptyView: View {
    var body: some View {
        VStack(spacing: FavoritesLayout.emptySpacing) {
            Image(systemName: "star")
                .font(.system(size: FavoritesLayout.emptyIconSize))
                .foregroundStyle(.secondary)
            Text("No Favorites Yet")
                .font(.title3.bold())
            Text("Save APODs you love and they will appear here.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(FavoritesLayout.emptyPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private enum FavoritesLayout {
    static let rowSpacing = CosmosSpacing.medium
    static let textSpacing = CosmosSpacing.xSmall
    static let rowVerticalPadding: CGFloat = 6
    static let thumbnailSize: CGFloat = 64
    static let thumbnailCornerRadius = CosmosRadius.small
    static let emptySpacing = CosmosSpacing.medium
    static let emptyPadding = CosmosSpacing.xxLarge
    static let emptyIconSize = CosmosLayout.mediumIconSize
}

#Preview {
    FavoritesView(
        viewModel: FavoritesViewModel(
            repository: PreviewFavoritesRepository()
        )
    )
}
