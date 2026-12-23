import SwiftUI
import KiteCore

/// The "Favorites" tab (WHE-306): only the spots the rider starred, ranked for the chosen day
/// and session, wherever they are (no drive limit). Start point, water and weather come from
/// the Kite tab; day and session are picked here.
struct FavoritesView: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(UserSpotStore.self) private var userSpots
    @Environment(FavoriteStore.self) private var favorites
    @Environment(PlanStore.self) private var plan
    @Environment(\.scenePhase) private var scenePhase
    @State private var options = SearchOptions.load()
    @State private var model = SearchModel()
    @State private var path: [String] = []
    /// Pages on the stack as last shown, so an open page survives a failed refresh or an unstar.
    @State private var shown: [String: SearchView.ShownSpot] = [:]
    @State private var refresh = 0
    /// The pull-down spot search (WHE-555), over the whole catalogue, not just the favourites.
    @State private var query = ""
    @Namespace private var zoom

    private var spots: [Spot] { model.favoriteSpots(favorites.ids, userSpots: userSpots.spots) }

    private func spot(_ id: String) -> SearchView.ShownSpot? {
        SearchView.spot(id, live: model.result?.recommendations, day: model.result?.request.day, shown: shown)
    }

    private struct Key: Equatable {
        var options: SearchOptions
        var ids: [String]
        var profile: RiderProfile?
        var windModel: WindModel
        var userSpots: [Spot]
        var refresh: Int
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if !query.isEmpty {
                    ScrollView {
                        SpotSearchList(matches: model.findSpots(query, userSpots: userSpots.spots, proSpots: plan.entitlements.proSpots),
                                       open: open)
                            .padding(.horizontal)
                            .padding(.bottom, 24)
                    }
                } else if spots.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            DayStrip(selection: $options.day)
                            SlotPicker(options: $options)
                            content
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 24)
                    }
                    .refreshable { await run() }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Favorites")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: Text("Find a spot"))
            .toolbar {
                if model.progress != nil && model.result != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        ProgressView().controlSize(.small).accessibilityLabel("Updating")
                    }
                }
            }
            .onAppear { syncWithKiteTab() }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                if DayOption.isPast(options.day) {
                    options.day = DayOption.today.id
                } else if model.result?.stats.staleSince != nil {
                    refresh += 1   // shown offline: try for a fresh forecast (WHE-147)
                } else if let at = model.finishedAt, Date().timeIntervalSince(at) > 3600 {
                    refresh += 1
                }
            }
            .task(id: Key(options: options, ids: favorites.ids, profile: profiles.profile,
                          windModel: plan.windModel(profiles.windModel), userSpots: userSpots.spots,
                          refresh: refresh)) {
                guard !spots.isEmpty else { return }
                if model.result != nil {
                    try? await Task.sleep(for: .milliseconds(350))
                    guard !Task.isCancelled else { return }
                }
                await run()
            }
            .navigationDestination(for: String.self) { id in
                if let s = spot(id), let profile = profiles.profile {
                    SpotDetailView(rec: s.rec, day: DayOption.with(id: s.day), profile: profile,
                                   outlook: { [model, days = plan.entitlements.forecastDays] in
                                       await model.outlook(for: s.rec, days: days)
                                   })
                        .zoomDestination(id, in: zoom)
                } else {
                    LookedUpSpotPage(spotID: id, options: options)
                }
            }
            .onChange(of: model.generation) {
                for id in path { if let s = spot(id) { shown[id] = s } }
            }
            .onChange(of: path) { _, ids in
                shown = shown.filter { ids.contains($0.key) }
            }
        }
    }

    /// Start point, water, weather and "My hours" follow the Kite tab; this tab keeps its own
    /// day and session.
    private func syncWithKiteTab() {
        var saved = SearchOptions.load()
        saved.day = options.day
        saved.slot = options.slot
        if saved.slot == .custom || options.slot == .custom {
            saved.customStart = options.customStart ?? saved.customStart
            saved.customEnd = options.customEnd ?? saved.customEnd
        }
        if saved != options { options = saved }
    }

    private func run() async {
        guard let profile = profiles.profile else { return }
        let allowed = plan.clamp(options)
        if allowed != options { options = allowed }
        await model.run(allowed, profile: plan.scoringProfile(profile), windModel: plan.windModel(profiles.windModel),
                        userSpots: userSpots.spots, favorites: favorites.ids)
    }

    private func open(_ id: String) {
        if let s = spot(id) { shown[id] = s }
        path.append(id)
    }

    // MARK: Content

    @ViewBuilder private var content: some View {
        if let result = model.result {
            let recs = result.recommendations.filter { favorites.contains($0.id) }
            let missing = spots.filter { s in !recs.contains { $0.id == s.id } }
            VStack(alignment: .leading, spacing: 10) {
                if let error = model.error {
                    Label(error, systemImage: ResultsSection.errorSymbol(model.errorIsLocation))
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
                if let since = result.stats.staleSince {
                    OfflineNotice(since: since)
                }
                ForEach(recs) { rec in
                    Button { open(rec.id) } label: { SpotCard(rec: rec) }
                        .buttonStyle(PressableStyle())
                        .zoomSource(rec.id, in: zoom)
                        .contextMenu { unstarButton(rec.id) }
                        .accessibilityIdentifier("favoriteRow")
                }
                ForEach(missing) { spot in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(spot.name).font(.headline)
                            Text("Couldn't check this spot right now. Pull to refresh.")
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .card()
                    .contextMenu { unstarButton(spot.id) }
                }
                Text(driveFootnote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .opacity(model.progress == nil ? 1 : 0.55)
            .animation(.snappy, value: model.generation)
        } else if let error = model.error {
            VStack(spacing: 12) {
                Image(systemName: ResultsSection.errorSymbol(model.errorIsLocation))
                    .font(.largeTitle).foregroundStyle(.orange)
                Text("Search failed").font(.headline)
                Text(error).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button("Try again") { Task { await run() } }.prominentButton()
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .card()
        } else {
            HStack(spacing: 10) {
                ProgressView()
                Text(model.progress ?? String(localized: "Checking the wind…")).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .card()
        }
    }

    private var driveFootnote: String {
        let start = model.resultStart ?? options.start
        return start.isCurrentLocation
            ? String(localized: "Drive times from your location, with no limit. Long-press a spot to remove it.")
            : String(localized: "Drive times from \(start.name), with no limit. Long-press a spot to remove it.")
    }

    private func unstarButton(_ id: String) -> some View {
        Button("Remove from favorites", systemImage: "star.slash") {
            withAnimation { favorites.remove(id) }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No favorites yet", systemImage: "star")
        } description: {
            Text("Tap the star on a spot's page to keep it here. You'll see the wind at all your favorites at a glance, however far they are.")
        }
    }
}
