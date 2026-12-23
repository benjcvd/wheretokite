import MapKit
import SwiftUI
import KiteCore

/// The answer: a verdict for the best spot, then the runners-up as a list or a map.
struct ResultsSection: View {
    @Environment(PlanStore.self) private var plan
    let model: SearchModel
    let options: SearchOptions
    let profile: RiderProfile
    let zoom: Namespace.ID
    let open: (String) -> Void
    let retry: () -> Void
    /// Switches the search to another day (the "next good window" card).
    var goToDay: (String) -> Void = { _ in }
    @Environment(FeedbackStore.self) private var feedback

    @State private var mode = Mode.list
    @State private var showNoGo = false

    enum Mode: CaseIterable {
        case list, map
        var title: String { self == .list ? String(localized: "List") : String(localized: "Map") }
    }

    var body: some View {
        Group {
            if let result = model.result {
                content(result)
                    .opacity(model.progress == nil ? 1 : 0.55)
                    .animation(.snappy, value: model.generation)
            } else if let error = model.error {
                errorCard(error)
            } else {
                LoadingCard(message: model.progress ?? String(localized: "Checking the wind…"))
            }
        }
        .sensoryFeedback(trigger: model.generation) { _, _ in
            (model.result?.recommendations.first?.finalScore ?? 0) > 0 ? .success : .warning
        }
    }

    /// Score from which the top spot gets the "go" card.
    static let verdictMinimum = ScoringRules().verdictFromGrade.worthATry   // Go or Worth a try

    // MARK: Result

    @ViewBuilder
    private func content(_ result: SearchResult) -> some View {
        let allGood = result.recommendations.filter { $0.finalScore > 0 }
        // Free plan with Pro visible: the top spots only, the rest is a Pro line.
        // While Pro is hidden (v1) every kiteable spot shows, in the list and on the map.
        // Launches of the same beach fold under the best one (WHE-27); a group counts as one row.
        let allGroups = NearbyGroups.group(allGood)
        let groups = plan.resultCap.map { Array(allGroups.prefix($0)) } ?? allGroups
        let good = groups.flatMap { [$0.lead] + $0.nearby }
        let hiddenCount = allGood.count - good.count
        let noGo = result.recommendations.filter { $0.finalScore == 0 }
        // Only a real session earns the big "go" card; below that the options are marginal.
        let hasVerdict = (good.first?.finalScore ?? 0) >= Self.verdictMinimum
        let listed = hasVerdict ? Array(groups.dropFirst()) : groups

        // No summary sentence above the answer: it repeated the tiles and pushed the wind under
        // the tab bar on small iPhones (WHE-274). The "updating" spinner lives in the nav bar.
        VStack(alignment: .leading, spacing: 16) {
            if let error = model.error {
                Label(error, systemImage: Self.errorSymbol(model.errorIsLocation))
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }

            if FeedbackStore.promptEnabled, let visit = feedback.due {
                FeedbackCard(visit: visit, answer: { feedback.answer($0) })
            }

            if let since = result.stats.staleSince {
                OfflineNotice(since: since)
            }

            if result.stats.forecastMissing > 0 {
                Label("\(result.stats.forecastMissing) spots couldn't be checked right now (forecast service busy). Pull to refresh in a minute.",
                      systemImage: "exclamationmark.icloud")
                    .font(.footnote)
                    .foregroundStyle(.orange)
                    .accessibilityIdentifier("forecastMissing")
            }

            if hasVerdict, let topGroup = groups.first {
                let top = topGroup.lead
                VStack(spacing: 8) {
                    Button { open(top.id) } label: { VerdictCard(rec: top) }
                        .buttonStyle(PressableStyle())
                        .zoomSource(top.id, in: zoom)
                        .accessibilityIdentifier("topSpot")
                        .accessibilityHint("Shows the hourly forecast and directions")
                    if !topGroup.nearby.isEmpty {
                        NearbyRow(nearby: topGroup.nearby, open: open)
                    }
                }
            } else if result.sessionOver {
                NoSpotCard(title: String(localized: "This session is over"),
                           message: String(localized: "No spot can be reached before the end of this session. Try a later session or tomorrow."))
                if let tomorrow = DayOption.next(2).last, model.nextWindow == nil {
                    Button { goToDay(tomorrow.id) } label: {
                        Label("See tomorrow", systemImage: "arrow.right.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("seeTomorrow")
                }
            } else if result.outsideCoverage {
                NoSpotCard(title: String(localized: "Outside the area we cover"),
                           message: Self.outsideCoverageMessage(result.coverage))
            } else if result.recommendations.isEmpty {
                NoSpotCard(title: String(localized: "No spot in reach"),
                           message: Self.noSpotMessage(start: model.resultStart ?? options.start,
                                                       maxDriveMinutes: result.request.maxDriveMinutes))
            } else if !good.isEmpty {
                NoSpotCard(title: String(localized: "No good spot"),
                           message: String(localized: "Nothing better than a long shot, listed below. Try another day or session, or allow a longer drive."))
            } else {
                NoSpotCard(title: String(localized: "No kiteable spot"),
                           message: String(localized: "Not enough good wind. Try another day or session, or allow a longer drive."))
            }

            if !hasVerdict {
                if let next = model.nextWindow {
                    NextWindowCard(day: DayOption.with(id: next.day), rec: next.recommendation) { goToDay(next.day) }
                } else if !plan.entitlements.nextWindow {
                    // Hidden while Pro isn't offered (PlanStore.mode .freeOnly).
                    ProLockRow(title: String(localized: "Next good window"), detail: String(localized: "The next day this week that works, and where."))
                }
            }

            if !good.isEmpty {
                HStack {
                    Text(!hasVerdict ? "Spots in reach" : good.count > 1 ? "Other spots" : "On the map")
                        .font(.title3.bold())
                    Spacer()
                    // With a single good spot the list would be empty (the spot is the card
                    // above): show the map only.
                    if !listed.isEmpty {
                        Picker("View", selection: $mode.animation(.snappy)) {
                            ForEach(Mode.allCases, id: \.self) { Text($0.title) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                }
                .padding(.top, 4)

                switch !listed.isEmpty ? mode : .map {
                case .list:
                    VStack(spacing: 10) {
                        ForEach(listed) { group in
                            let rec = group.lead
                            Button { open(rec.id) } label: { SpotCard(rec: rec) }
                                .buttonStyle(PressableStyle())
                                .zoomSource(rec.id, in: zoom)
                                .accessibilityIdentifier("spotRow")
                            if !group.nearby.isEmpty {
                                NearbyRow(nearby: group.nearby, open: open)
                                    .padding(.top, -4)
                            }
                        }
                    }
                    .transition(.opacity)
                case .map:
                    SpotsMap(recs: good, origin: result.request.origin, open: open)
                        .id(model.generation)
                        .transition(.opacity)
                }
                if hiddenCount > 0 && plan.showsPro {
                    ProLockRow(title: String(localized: "+\(hiddenCount) more kiteable spots"),
                               detail: String(localized: "The full ranking and map with Pro"))
                        .padding(14)
                        .card()
                }
            }

            if !noGo.isEmpty {
                DisclosureGroup(isExpanded: $showNoGo.animation(.snappy)) {
                    VStack(spacing: 0) {
                        ForEach(noGo) { rec in
                            Button { open(rec.id) } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(rec.spot.name).font(.subheadline.weight(.medium))
                                        if let wind = rec.sessionWind {
                                            Text(wind).font(.caption).foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    NoGoTag(reason: rec.noGoReason)
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 8)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("noGoRow")
                            Divider()
                        }
                    }
                    .padding(.top, 6)
                } label: {
                    Label("Not kiteable (\(noGo.count))", systemImage: "wind.snow")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                }
                .padding(14)
                .card()
            }

            Text("Weather data by Open-Meteo.com · Spots © OpenStreetMap contributors")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
    }

    /// "No spot in reach" text, naming the start point the shown result was searched from (WHE-282).
    static func noSpotMessage(start: StartPoint, maxDriveMinutes: Double) -> String {
        start.isCurrentLocation
            ? String(localized: "No known spot within \(DriveSteps.label(maxDriveMinutes)) of you. Allow a longer drive or pick another start point.")
            : String(localized: "No known spot within \(DriveSteps.label(maxDriveMinutes)) of \(start.name). Allow a longer drive or pick another start point.")
    }

    /// Location problems get a location icon, everything else (network, forecast) wifi.
    static func errorSymbol(_ isLocation: Bool) -> String {
        isLocation ? "location.slash" : "wifi.exclamationmark"
    }

    private func errorCard(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: Self.errorSymbol(model.errorIsLocation)).font(.largeTitle).foregroundStyle(.orange)
            Text("Search failed").font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Button("Try again", action: retry).prominentButton()
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .card()
    }
}

// MARK: - Verdict hero

struct VerdictCard: View {
    let rec: SpotRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(rec.spot.name)
                        .font(.title.bold())
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                VStack(spacing: 6) {
                    ScoreRing(score: rec.finalScore)
                        .frame(width: 60, height: 60)
                    VerdictPill(rec: rec, onColor: true)
                }
            }

            if let w = rec.windowLabel {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(w)
                        .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                        .monospacedDigit()
                    // WHE-309: gusts over the kite's top wind get their own orange tag.
                    if rec.gustsAboveKite, let speed = rec.windRange {
                        Text(speed).font(.title3.weight(.semibold)).opacity(0.9)
                        GustTag(rec: rec).font(.subheadline.weight(.bold))
                    } else if let speed = rec.windRangeWithGusts {
                        Text(speed).font(.title3.weight(.semibold)).opacity(0.9)
                    }
                }
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            }

            FlowLayout(spacing: 8) { facts }

            if let storm = rec.stormLabel {
                Label(storm, systemImage: "cloud.bolt.fill")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.25), in: Capsule())
                    .accessibilityIdentifier("stormAlert")
            }

            if let side = rec.sideOffshoreLabel {
                Label(side, systemImage: "arrow.up.backward.and.arrow.down.forward")
                    .font(.subheadline.weight(.bold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.25), in: Capsule())
                    .accessibilityIdentifier("sideOffshoreAlert")
            }

            if !rec.warnings.isEmpty {
                Label(rec.warnings.map(Vocab.term).joined(separator: ", "), systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote.weight(.semibold))
            }

            // The terms live in onboarding and About, not in every top card (WHE-283).
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(ScoreStyle.gradient(rec.finalScore))
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "wind")
                        .font(.system(size: 140, weight: .bold))
                        .foregroundStyle(.white.opacity(0.08))
                        .offset(x: 30, y: 40)
                        .accessibilityHidden(true)
                }
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: ScoreStyle.color(rec.finalScore).opacity(0.35), radius: 18, y: 10)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var facts: some View {
        if let dir = rec.windDirectionLabel { glassFact(dir, "location.north.line.fill") }
        if let k = rec.suggestedKite { glassFact(String(localized: "\(k.size.formatted()) m kite"), "wind") }
        glassFact(rec.driveLabel, "car.fill")
    }

    private func glassFact(_ text: String, _ icon: String) -> some View {
        Label(text, systemImage: icon)
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.white.opacity(0.18), in: Capsule())
    }
}

extension ResultsSection {
    /// "WhereToKite covers kite spots in Europe and Morocco…", the areas read from the
    /// catalogue (WHE-255), so a new country appears here as soon as its spots ship.
    static func outsideCoverageMessage(_ areas: [CoverageArea], locale: Locale = .current) -> String {
        guard !areas.isEmpty else {
            return String(localized: "No kite spot near this start point yet. Pick another start point to see where to ride.")
        }
        let names = areas.map { area -> String in
            switch area {
            case .europe: return String(localized: "Europe")
            case .country(let code, let regions):
                let country = locale.localizedString(forRegionCode: code) ?? code
                // "United States (Outer Banks NC)": a partly covered country names where (WHE-315).
                return regions.isEmpty ? country
                    : "\(country) (\(ListFormatter.localizedString(byJoining: regions)))"
            }
        }
        let list = ListFormatter.localizedString(byJoining: names)
        return String(localized: "WhereToKite covers kite spots in \(list). Pick a start point there to see where to ride.")
    }
}

private struct NoSpotCard: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "wind.snow").font(.largeTitle).accessibilityHidden(true)
            Text(title).font(.title2.bold())
            Text(message)
                .font(.subheadline)
                .opacity(0.9)
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ScoreStyle.gradient(0), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("noSpot")
    }
}

private struct LoadingCard: View {
    let message: String
    @State private var pulse = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ProgressView().tint(.white)
                Text(message).font(.subheadline.weight(.semibold))
            }
            RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.25)).frame(width: 200, height: 26)
            RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.2)).frame(width: 140, height: 34)
            HStack {
                ForEach(0..<3, id: \.self) { _ in Capsule().fill(.white.opacity(0.18)).frame(width: 80, height: 28) }
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color.accentColor, Color.accentColor.opacity(0.6)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .opacity(pulse ? 0.75 : 1)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
        .onAppear { pulse = true }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Nearby launches (WHE-27)

/// "+2 nearby: Gwithian 6 · …" under a spot: other launches of the same beach, tap to list them.
struct NearbyRow: View {
    let nearby: [SpotRecommendation]
    let open: (String) -> Void
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.snappy) { expanded.toggle() } } label: {
                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse").foregroundStyle(.secondary)
                    Text(summary)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(expanded ? 180 : 0))
                }
                .font(.subheadline)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("nearbyToggle")
            .accessibilityHint("Other launches on the same beach")

            if expanded {
                ForEach(nearby) { rec in
                    Divider()
                    Button { open(rec.id) } label: {
                        HStack(spacing: 10) {
                            ScoreBadge(score: rec.finalScore, size: 34, showsCaption: false)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rec.spot.name).font(.subheadline.weight(.medium)).lineLimit(1)
                                Text(rec.windSummary ?? rec.verdict)
                                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("nearbySpot")
                }
            }
        }
        .padding(.horizontal, 14)
        .card()
    }

    private var summary: String {
        let names = nearby.prefix(2).map { "\($0.spot.name) \($0.finalScore)" }.joined(separator: " · ")
        let more = nearby.count > 2 ? " …" : ""
        return String(localized: "+\(nearby.count) nearby: \(names)\(more)")
    }
}

// MARK: - Runner-up card

struct SpotCard: View {
    let rec: SpotRecommendation
    @Environment(\.dynamicTypeSize) private var typeSize
    /// The score column grows with the text so the verdict ("Long shot") isn't cut (WHE-273).
    @ScaledMetric(relativeTo: .caption2) private var column: CGFloat = 70

    var body: some View {
        let big = typeSize > .large
        HStack(spacing: 12) {
            VStack(spacing: 6) {
                ScoreBadge(score: rec.finalScore)
                VerdictPill(rec: rec, maxWidth: min(column, 96))
            }
            .frame(width: min(column, 96))
            VStack(alignment: .leading, spacing: 4) {
                Text(rec.spot.name)
                    .font(.headline)
                    .lineLimit(big ? 2 : 1)
                Text(rec.windSummary ?? rec.verdict)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(big ? 3 : 2)
                // One line when it fits; with large text, one item per line rather than
                // "17– / 18h" broken inside an item.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { meta }
                    VStack(alignment: .leading, spacing: 2) { meta }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                if let storm = rec.stormLabel {
                    Label(storm, systemImage: "cloud.bolt.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                        .accessibilityIdentifier("stormAlert")
                }
                if let side = rec.sideOffshoreLabel {
                    Label(side, systemImage: "arrow.up.backward.and.arrow.down.forward")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.orange)
                        .accessibilityIdentifier("sideOffshoreAlert")
                }
                if !rec.warnings.isEmpty {
                    Label(rec.warnings.map(Vocab.term).joined(separator: ", "), systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .foregroundStyle(.primary)
        .padding(14)
        .card()
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var meta: some View {
        Group {
            if let w = rec.windowLabel { Label(w, systemImage: "clock") }
            Label(rec.driveLabel, systemImage: "car")
            if let k = rec.suggestedKite { Label("\(k.size.formatted()) m", systemImage: "wind") }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

// MARK: - Map

private struct SpotsMap: View {
    let recs: [SpotRecommendation]
    let origin: Coordinate
    let open: (String) -> Void

    var body: some View {
        Map(initialPosition: .automatic) {
            Annotation("Start", coordinate: CLLocationCoordinate2D(latitude: origin.latitude, longitude: origin.longitude)) {
                Image(systemName: "figure.stand")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(Color.accentColor, in: Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 2))
            }
            ForEach(recs) { rec in
                Annotation(rec.spot.name,
                           coordinate: CLLocationCoordinate2D(latitude: rec.spot.latitude, longitude: rec.spot.longitude)) {
                    Button { open(rec.id) } label: {
                        ScoreBadge(score: rec.finalScore, size: 34, showsCaption: false)
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(.white, lineWidth: 2))
                            .shadow(radius: 3, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll))
        .frame(height: 380)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// Lays children out left to right, wrapping onto new lines as needed.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        let width = rows.map { $0.width }.max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for i in row.indices {
                let size = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row { var indices: [Int] = []; var width: CGFloat = 0; var height: CGFloat = 0 }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = [Row()]
        for i in subviews.indices {
            let size = subviews[i].sizeThatFits(.unspecified)
            let needed = rows[rows.count - 1].indices.isEmpty ? size.width : rows[rows.count - 1].width + spacing + size.width
            if needed > width, !rows[rows.count - 1].indices.isEmpty {
                rows.append(Row(indices: [i], width: size.width, height: size.height))
            } else {
                rows[rows.count - 1].indices.append(i)
                rows[rows.count - 1].width = needed
                rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
            }
        }
        return rows
    }
}

/// Subtle press-down scale for tappable cards.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: - Labels

extension SpotRecommendation {
    var windowHours: [HourScore] {
        guard let window else { return [] }
        return hours.filter { $0.wind.hour >= window.start && $0.wind.hour < window.end }
    }

    /// "15–18 kn"
    var windRange: String? {
        let hs = windowHours
        guard let lo = hs.map(\.wind.speedKn).min(), let hi = hs.map(\.wind.speedKn).max() else { return nil }
        let l = Int(lo.rounded()), h = Int(hi.rounded())
        return l == h ? "\(h) kn" : "\(l)–\(h) kn"
    }

    /// "15–18 kn · gusts 22", for the top card, which shows the direction elsewhere (WHE-277:
    /// without the gusts the best spot looked calmer than the rows under it).
    var windRangeWithGusts: String? {
        guard let speed = windRange else { return nil }
        guard let gust = windowHours.map(\.wind.gustKn).max() else { return speed }
        return String(localized: "\(speed) · gusts \(Int(gust.rounded()))",
                      comment: "Top spot card: wind range in the best window, then the strongest gust in knots")
    }

    /// The strongest gust in the best window, rounded as shown.
    var windowGustKn: Int? { windowHours.map(\.wind.gustKn).max().map { Int($0.rounded()) } }

    /// A window hour is "overpowered in gusts": its gusts pass the kite's top wind by more than
    /// the level's margin (`ScoringRules.gustOverpowerMarginKn`: +5 kn beginner, +5–9
    /// intermediate, +8–12 advanced), the same rule the score uses. Display only (WHE-309).
    var gustsAboveKite: Bool {
        windowGustKn != nil && windowHours.contains { $0.flags.contains("overpowered in gusts") }
    }

    /// "15–18 kn · side-onshore", for when the gusts sit in their own tag.
    var windRangeAndDirection: String? {
        guard let speed = windRange, let dir = windDirectionLabel else { return nil }
        return "\(speed) · \(dir)"
    }

    /// "side-onshore" (the compass point, "SSW", only when the beach angle is unknown).
    var windDirectionLabel: String? {
        let hs = windowHours
        guard !hs.isEmpty else { return nil }
        let angles = hs.compactMap(\.relativeAngle)
        if !angles.isEmpty { return Vocab.angle(angles.reduce(0, +) / Double(angles.count)) }
        return Vocab.compass(Geo.circularStats(hs.map(\.wind.directionDeg)).mean)
    }

    /// "15–18 kn · gusts 22 · side-onshore"
    var windSummary: String? {
        guard let speed = windRange, let gust = windowHours.map(\.wind.gustKn).max(),
              let dir = windDirectionLabel else { return nil }
        return String(localized: "\(speed) · gusts \(Int(gust.rounded())) · \(dir)")
    }

    /// Why a spot isn't recommended, without the drive time (shown separately):
    /// "too light · 8–11 kn (gusts 14) NNE".
    var verdict: String {
        guard let wind = sessionWind else { return Vocab.term("no forecast") }
        let problem = window == nil ? Vocab.term(Recommender.mainProblem(hours)) + " · " : ""
        return problem + wind
    }

    /// The session's wind alone: "8–11 kn (gusts 14) NNE", nil without a forecast. The
    /// not-kiteable rows show it under the spot, the reason sits in its own tag (WHE-219).
    var sessionWind: String? {
        let slice = scoredHours.map { s in hours.filter { $0.wind.hour >= s.0 && $0.wind.hour < s.1 } } ?? []
        guard let lo = slice.map(\.wind.speedKn).min(), let hi = slice.map(\.wind.speedKn).max(),
              let gust = slice.map(\.wind.gustKn).max() else { return nil }
        let l = Int(lo.rounded()), h = Int(hi.rounded())
        let speed = l == h ? "\(h)" : "\(l)–\(h)"
        let dir = Vocab.compass(Geo.circularStats(slice.map(\.wind.directionDeg)).mean)
        return String(localized: "\(speed) kn (gusts \(Int(gust.rounded()))) \(dir)")
    }

    /// The storm and side-offshore alerts have their own line, so their flags aren't repeated.
    var warnings: [String] {
        Array(Set(windowHours.flatMap(\.flags)))
            .filter { (stormFrom == nil || $0 != "storm nearby") && !(hasSideOffshore && $0 == "side-offshore") }
            .sorted()
    }

    /// Shown when a scored hour is side-offshore, which only riders who accept it see (WHE-160).
    var sideOffshoreLabel: String? {
        hasSideOffshore ? String(localized: "Side-offshore: stay upwind",
                                 comment: "Warning: the wind blows slightly from the land and drifts you out") : nil
    }

    /// "Storm from 4 pm" (spot time, the phone's hour format) when a thunderstorm is forecast
    /// during the session or soon after it.
    var stormLabel: String? {
        guard let h = stormFrom else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .gmt
        guard let date = cal.date(from: DateComponents(year: 2001, month: 1, day: 1, hour: h)) else { return nil }
        var style = Date.FormatStyle.dateTime.hour().minute()
        style.timeZone = .gmt
        return String(localized: "Storm from \(date.formatted(style))", comment: "A thunderstorm is forecast from that hour")
    }
}

/// "Nothing today, but Thursday 15–18h at Wissant": tapping switches the search to that day.
private struct NextWindowCard: View {
    let day: DayOption
    let rec: SpotRecommendation
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ScoreBadge(score: rec.finalScore, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Next good window").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Text(verbatim: "\(day.longLabel)\(rec.windowLabel.map { " · \($0)" } ?? "")").font(.headline)
                    Text(verbatim: "\(rec.spot.name) · \(rec.driveLabel)").font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .padding(14)
            .card()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("nextWindow")
        .accessibilityHint("Shows that day")
    }
}

/// "How was Wissant on Saturday?" after the day the rider looked at a good spot.
private struct FeedbackCard: View {
    let visit: FeedbackStore.Visit
    let answer: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How was \(visit.spotName) on \(DayOption.with(id: visit.day).longLabel)?")
                .font(.headline)
            Text("Your answer helps tune the scores.")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                choice(String(localized: "Good", comment: "How was the session"), "hand.thumbsup.fill", "good")
                choice(String(localized: "Not great"), "hand.thumbsdown.fill", "bad")
                choice(String(localized: "Didn't go"), "xmark", "skipped")
            }
        }
        .padding(14)
        .card()
        .accessibilityIdentifier("feedbackCard")
    }

    private func choice(_ title: String, _ icon: String, _ value: String) -> some View {
        Button { withAnimation(.snappy) { answer(value) } } label: {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(Color(.tertiarySystemFill), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}


/// One word on a not-kiteable row: red for a safety rule (the spot won't come back today),
/// grey for wind or tide (worth checking again later). WHE-219.
struct NoGoTag: View {
    let reason: NoGoReason

    var body: some View {
        Text(Vocab.noGo(reason))
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(reason.isSafety ? Color.red : Color.secondary)
            .background((reason.isSafety ? Color.red : Color.secondary).opacity(0.12), in: Capsule())
    }
}
