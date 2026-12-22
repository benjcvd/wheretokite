import SwiftUI

@main
struct WhereToKiteApp: App {
    @State private var profiles = ProfileStore()
    @State private var userSpots = UserSpotStore()
    @State private var plan = PlanStore()
    @State private var feedback = FeedbackStore()
    @State private var favorites = FavoriteStore()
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
                .task {
                    Diagnostics.shared.start()
                    await CatalogStore.refresh()
                }
        }
        // Go alerts (WHE-557): book the next background check whenever the rider leaves the app.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { GoAlerts.schedule() }
        }
        .backgroundTask(.appRefresh(GoAlerts.taskId)) {
            await GoAlerts.schedule()
            await GoAlerts.check()
        }
    }
}

/// Onboarding until a rider profile exists, then four tabs: Kite · Favorites · My spots · Me.
struct RootView: View {
    @Environment(ProfileStore.self) private var profiles
    @State private var tab = Tab.kite

    enum Tab: Hashable { case kite, favorites, spots, me }

    var body: some View {
        if profiles.profile == nil {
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
