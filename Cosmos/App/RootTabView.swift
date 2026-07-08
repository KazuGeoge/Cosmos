import SwiftUI
import SwiftData

struct RootTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label(RootTab.todayTitle, systemImage: RootTab.todayIcon)
                }

            ArchiveView()
                .tabItem {
                    Label(RootTab.archiveTitle, systemImage: RootTab.archiveIcon)
                }

            FavoritesView()
                .tabItem {
                    Label(RootTab.favoritesTitle, systemImage: RootTab.favoritesIcon)
                }
        }
    }
}

private enum RootTab {
    static let todayTitle = "Today"
    static let archiveTitle = "Archive"
    static let favoritesTitle = "Favorites"
    static let todayIcon = "photo"
    static let archiveIcon = "square.grid.2x2"
    static let favoritesIcon = "star"
}

#Preview {
    RootTabView()
        .modelContainer(for: FavoriteItem.self)
}
