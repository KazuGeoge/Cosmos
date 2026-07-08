import SwiftUI
import SwiftData

struct RootTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label(RootTab.todayTitleKey, systemImage: RootTab.todayIcon)
                }

            ArchiveView()
                .tabItem {
                    Label(RootTab.archiveTitleKey, systemImage: RootTab.archiveIcon)
                }

            FavoritesView()
                .tabItem {
                    Label(RootTab.favoritesTitleKey, systemImage: RootTab.favoritesIcon)
                }
        }
    }
}

private enum RootTab {
    static let todayTitleKey: LocalizedStringKey = "tab.today"
    static let archiveTitleKey: LocalizedStringKey = "tab.archive"
    static let favoritesTitleKey: LocalizedStringKey = "tab.favorites"
    static let todayIcon = "photo"
    static let archiveIcon = "square.grid.2x2"
    static let favoritesIcon = "star"
}

#Preview {
    RootTabView()
        .modelContainer(for: FavoriteItem.self)
}
