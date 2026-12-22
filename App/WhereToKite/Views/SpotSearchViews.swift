import SwiftUI
import KiteCore

/// What the pull-down search shows while the rider types (WHE-555): matching spots from the
/// whole catalogue, in place of the results. A tap opens the spot's page.
struct SpotSearchList: View {
    let matches: [Spot]
    let open: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if matches.isEmpty {
                ContentUnavailableView.search
            } else {
                ForEach(matches) { spot in
                    Button { open(spot.id) } label: { row(spot) }
                        .buttonStyle(PressableStyle())
                        .accessibilityIdentifier("spotSearchRow")
                }
            }
        }
    }

    private func row(_ spot: Spot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(spot.name).font(.headline).foregroundStyle(.primary)
                if let place = Self.place(spot) {
                    Text(place).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .contentShape(Rectangle())
    }

    /// "Occitanie, France"; nil for an own spot with neither.
    static func place(_ spot: Spot, locale: Locale = .current) -> String? {
        let country = spot.country.map { locale.localizedString(forRegionCode: $0) ?? $0 }
        let parts = [spot.region, country].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }
}

/// The page of a spot found by name that isn't in the current results (beyond the drive, or
/// on another tab's list): scored on its own for the tab's day and session, with the drive time
/// from the tab's start point and no drive limit, like a favourite.
struct LookedUpSpotPage: View {
    let spotID: String
    let options: SearchOptions
    @Environment(ProfileStore.self) private var profiles
    @Environment(UserSpotStore.self) private var userSpots
    @Environment(PlanStore.self) private var plan
    @State private var model = SearchModel()

    var body: some View {
        Group {
            if let result = model.result, let rec = result.recommendations.first(where: { $0.id == spotID }),
               let profile = profiles.profile {
                SpotDetailView(rec: rec, day: DayOption.with(id: result.request.day), profile: profile,
                               outlook: { [model, days = plan.entitlements.forecastDays] in
                                   await model.outlook(for: rec, days: days)
                               })
            } else if model.result != nil || model.error != nil {
                ContentUnavailableView {
                    Label("Search failed", systemImage: ResultsSection.errorSymbol(model.errorIsLocation))
                } description: {
                    Text(model.error ?? String(localized: "The forecast service didn't answer properly. Try again in a minute."))
                } actions: {
                    Button("Try again") { Task { await run() } }.prominentButton()
                }
            } else {
                VStack(spacing: 10) {
                    ProgressView()
                    Text(model.progress ?? String(localized: "Checking the wind…")).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(.systemGroupedBackground))
        .task { await run() }
    }

    private func run() async {
        guard let profile = profiles.profile else { return }
        await model.run(plan.clamp(options), profile: plan.scoringProfile(profile),
                        windModel: plan.windModel(profiles.windModel),
                        userSpots: userSpots.spots, favorites: [spotID])
    }
}
