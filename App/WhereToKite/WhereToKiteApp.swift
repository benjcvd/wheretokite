import SwiftUI

@main
struct WhereToKiteApp: App {
    @State private var profiles = ProfileStore()
    @State private var userSpots = UserSpotStore()
    @State private var plan = PlanStore()
    @State private var feedback = FeedbackStore()
    @State private var favorites = FavoriteStore()
    @State private var remote = RemoteConfigStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                // Past xxxLarge the results break (score "…", names cut, times one digit per
                // line): cap every screen there until each layout handles accessibility sizes.
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .environment(profiles)
                .environment(userSpots)
                .environment(plan)
                .environment(feedback)
                .environment(favorites)
                .environment(remote)
                .task {
                    Diagnostics.shared.start()
                    await CatalogStore.refresh()
                }
                // Each time the app comes to the front, so a "please update" or banner set on
                // the server reaches riders who keep the app open in the background.
                .onChange(of: scenePhase, initial: true) { _, phase in
                    if phase == .active { Task { await remote.refresh() } }
                }
        }
    }
}

/// Onboarding until a rider profile exists, then four tabs: Kite · Favorites · My spots · Me.
struct RootView: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(RemoteConfigStore.self) private var remote
    @State private var tab = Tab.kite

    enum Tab: Hashable { case kite, favorites, spots, me }

    var body: some View {
        if remote.mustUpdate {
            UpdateRequiredView(url: remote.updateURL)
                .transition(.opacity)
        } else if profiles.profile == nil {
            OnboardingView()
                .transition(.opacity)
        } else {
            TabView(selection: $tab) {
                SearchView()
                    .tabItem { Label("Kite", systemImage: "wind") }
                    .tag(Tab.kite)
                FavoritesView()
                    .tabItem { Label("Favorites", systemImage: "star") }
                    .tag(Tab.favorites)
                MySpotsView()
                    .tabItem { Label("My spots", systemImage: "mappin.and.ellipse") }
                    .tag(Tab.spots)
                MeView()
                    .tabItem { Label("Me", systemImage: "person.crop.circle") }
                    .tag(Tab.me)
            }
            .transition(.opacity)
            .sheet(isPresented: Binding(get: { !profiles.disclaimerAccepted }, set: { _ in })) {
                DisclaimerSheet { profiles.disclaimerAccepted = true }
            }
        }
    }
}

/// Shown instead of the app when the server says this version is too old (WHE-145), e.g. after
/// a release that scored a dangerous day as good.
struct UpdateRequiredView: View {
    let url: URL?
    @Environment(\.openURL) private var openURL

    var body: some View {
        ContentUnavailableView {
            Label("Update WhereToKite", systemImage: "arrow.down.app")
        } description: {
            Text("This version has a problem and can't be used safely any more. Please install the latest version.")
        } actions: {
            if let url {
                Button("Update") { openURL(url) }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("updateButton")
            }
        }
    }
}
