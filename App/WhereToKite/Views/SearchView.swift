import SwiftUI
import KiteCore

/// The "Kite" tab: compact controls on top, the answer right below.
/// The search runs on its own with the remembered options and re-runs whenever a choice changes.
struct SearchView: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(UserSpotStore.self) private var userSpots
    @Environment(PlanStore.self) private var plan
    @State private var options = SearchOptions.load()
    @State private var model = SearchModel()
    @State private var path: [String] = []
    /// The spot pages on the stack, as last shown. A refresh that fails (offline on the beach)
    /// clears `model.result`; the open page keeps this copy instead of going blank (WHE-281).
    @State private var shown: [String: ShownSpot] = [:]
    @State private var sheet: Sheet?
    /// The pull-down spot search (WHE-555); results come back when it's empty.
    @State private var query = ""
    /// Bumped to re-run the search with unchanged options (back in the foreground later on).
    @State private var refresh = 0
    @Environment(\.scenePhase) private var scenePhase
    @Namespace private var zoom
    /// iPhone SE-sized screen: the large title gives way to an inline one so the top spot's
    /// hours and wind clear the tab bar (WHE-274).
    @State private var shortScreen = false

    enum Sheet: String, Identifiable {
        case profile, start, drive, conditions
        var id: String { rawValue }
    }

    struct ShownSpot {
        var rec: SpotRecommendation
        var day: String
    }

    private func spot(_ id: String) -> ShownSpot? {
        Self.spot(id, live: model.result?.recommendations, day: model.result?.request.day, shown: shown)
    }

    /// The spot as the live result has it, else as it was last shown.
    static func spot(_ id: String, live: [SpotRecommendation]?, day: String?,
                     shown: [String: ShownSpot]) -> ShownSpot? {
        if let day, let rec = live?.first(where: { $0.id == id }) {
            return ShownSpot(rec: rec, day: day)
        }
        return shown[id]
    }

    private struct SearchKey: Equatable {
        var options: SearchOptions
        var profile: RiderProfile?
        var windModel: WindModel
        var userSpots: [Spot]
        var refresh: Int
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !query.isEmpty {
                        SpotSearchList(matches: model.findSpots(query, userSpots: userSpots.spots,
                                                                proSpots: plan.entitlements.proSpots),
                                       open: open)
                    } else {
                        controls
                        if let profile = profiles.profile {
                            ResultsSection(model: model, options: options, profile: profile, zoom: zoom,
                                           open: open,
                                           retry: { Task { await run() } },
                                           goToDay: { day in withAnimation(.snappy) { options.day = day } })
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Where to kite?")
            .navigationBarTitleDisplayMode(shortScreen ? .inline : .automatic)
            // Pull the list down to find a spot by name (WHE-555).
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: Text("Find a spot"))
            .toolbar {
                if model.progress != nil && model.result != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        ProgressView().controlSize(.small)
                            .accessibilityLabel("Updating")
                            .accessibilityIdentifier("searching")
                    }
                }
            }
            .refreshable { await run() }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                if DayOption.isPast(options.day) {
                    // Left open past midnight: the selected day is gone from the strip.
                    options.day = DayOption.today.id
                } else if model.result?.stats.staleSince != nil {
                    refresh += 1   // shown offline: try for a fresh forecast (WHE-147)
                } else if let at = model.finishedAt, Date().timeIntervalSince(at) > 3600 {
                    refresh += 1   // an hour-old answer: forecasts may have moved
                }
            }
            .task(id: SearchKey(options: options, profile: profiles.profile,
                                windModel: plan.windModel(profiles.windModel), userSpots: userSpots.spots,
                                refresh: refresh)) {
                // Short debounce so a burst of taps triggers one search.
                if model.result != nil {
                    try? await Task.sleep(for: .milliseconds(350))
                    guard !Task.isCancelled else { return }
                }
                options.save()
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
                    // Found by name outside the results (beyond the drive): scored on its own.
                    LookedUpSpotPage(spotID: id, options: options)
                }
            }
            .onChange(of: model.generation) {
                // A fresh answer: open pages follow it; spots that dropped out keep their last copy.
                for id in path { if let s = spot(id) { shown[id] = s } }
            }
            .onChange(of: path) { _, ids in
                shown = shown.filter { ids.contains($0.key) }
            }
            .sheet(item: $sheet) { sheet in
                switch sheet {
                case .profile:
                    ProfileSheet()
                case .start:
                    NavigationStack { StartPointPicker(selection: $options.start) }
                case .drive:
                    DriveOptionsSheet(options: $options)
                        .presentationDetents([.medium])
                case .conditions:
                    ConditionsSheet(options: $options)
                        .presentationDetents([.medium, .large])
                }
            }
        }
        // Full height (size plus bars), so switching the title style can't flip the answer.
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom < Self.shortScreenHeight
        } action: { shortScreen = $0 }
    }

    /// Under this height (points) the screen counts as small: iPhone SE is 667, the smallest
    /// current iPhones about 812.
    nonisolated static let shortScreenHeight: CGFloat = 700

    private func open(_ id: String) {
        if let s = spot(id) { shown[id] = s }
        path.append(id)
    }

    private func run() async {
        guard let profile = profiles.profile else { return }
        // Options saved under another plan (e.g. a 10 h drive) are brought within this one.
        let allowed = plan.clamp(options)
        if allowed != options { options = allowed }
        await model.run(allowed, profile: plan.scoringProfile(profile), windModel: plan.windModel(profiles.windModel),
                        userSpots: userSpots.spots,
                        proSpots: plan.entitlements.proSpots,
                        lookaheadDays: plan.entitlements.nextWindow ? plan.entitlements.forecastDays : 0)
    }

    // MARK: Controls

    /// Four labelled tiles, two by two, so every choice is visible at once (WHE-223): who rides,
    /// from where, how far, which water and weather. Each opens its own small sheet.
    private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                GridRow {
                    if let p = profiles.profile {
                        tile(String(localized: "Rider"), p.shortSummary, systemImage: "figure.surfing", sheet: .profile)
                            .accessibilityLabel("Rider profile: \(p.shortSummary). Edit")
                            .accessibilityIdentifier("riderChip")
                    }
                    tile(String(localized: "From"),
                         options.start.isCurrentLocation ? String(localized: "Near me") : options.start.name,
                         systemImage: options.start.isCurrentLocation ? "location.fill" : "mappin", sheet: .start)
                        .accessibilityLabel(options.start.isCurrentLocation
                                            ? String(localized: "Start from your current location")
                                            : String(localized: "Start from \(options.start.name)"))
                        .accessibilityIdentifier("startChip")
                }
                GridRow {
                    tile(String(localized: "Max drive"), DriveSteps.label(options.maxDriveMinutes),
                         systemImage: "car.fill", sheet: .drive)
                        .accessibilityLabel("Max drive \(DriveSteps.label(options.maxDriveMinutes)). Edit")
                        .accessibilityIdentifier("driveChip")
                    tile(String(localized: "Water & weather"), styleLabel, systemImage: "water.waves", sheet: .conditions)
                        .accessibilityLabel("Water and weather: \(styleLabel). Edit")
                        .accessibilityIdentifier("conditionsChip")
                }
            }

            DayStrip(selection: $options.day)
            SlotPicker(options: $options)
        }
    }

    private func tile(_ caption: String, _ value: String, systemImage: String, sheet: Sheet) -> some View {
        Button { self.sheet = sheet } label: {
            OptionTile(caption: caption, value: value, systemImage: systemImage)
        }
        .buttonStyle(.plain)
    }

    /// "Flat · Good weather", "Wavy", "Good weather", or "Any conditions" when nothing is chosen.
    private var styleLabel: String {
        var parts: [String] = []
        switch options.water ?? .either {
        case .flat: parts.append(String(localized: "Flat", comment: "Water choice: flat water"))
        case .wavy: parts.append(String(localized: "Wavy", comment: "Water choice: waves"))
        case .either: break
        }
        if options.weather == .fair { parts.append(String(localized: "Good weather")) }
        return parts.isEmpty ? String(localized: "Any conditions") : parts.joined(separator: " · ")
    }
}

/// One search choice on the Kite tab: a small caption over the current value, with a tinted icon.
/// Same card look as the day strip.
private struct OptionTile: View {
    let caption: String
    let value: String
    let systemImage: String

    var body: some View {
        // No chevron: its room goes to the text, so "Trayecto máximo" and "75 kg · 9 · 12 m" fit
        // on an iPhone SE (WHE-274). The card look already reads as a button.
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(.tint)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

}

// MARK: - Day strip

struct DayStrip: View {
    @Binding var selection: String
    @Environment(PlanStore.self) private var plan
    @State private var showPro = false
    /// Computed on each render so the strip moves on after midnight. Without visible Pro, only
    /// the plan's days are shown (no locked ones).
    private var days: [DayOption] { DayOption.next(plan.showsPro ? 7 : plan.entitlements.forecastDays) }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                    let on = selection == day.id
                    let locked = index >= plan.entitlements.forecastDays
                    Button {
                        if locked { showPro = true } else { withAnimation(.snappy) { selection = day.id } }
                    } label: {
                        VStack(spacing: 2) {
                            Text(day.shortLabel).font(.subheadline.weight(.semibold))
                            Text(day.date.formatted(.dateTime.day())).font(.title3.weight(.bold)).monospacedDigit()
                        }
                        .frame(minWidth: 52)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .foregroundStyle(on ? Color.white : Color.primary)
                        .background {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(on ? AnyShapeStyle(Color.accentColor.gradient) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)))
                        }
                        .opacity(locked ? 0.45 : 1)
                        .overlay(alignment: .topTrailing) {
                            if locked {
                                Image(systemName: "lock.fill").font(.caption2).foregroundStyle(.secondary).padding(5)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(locked ? String(localized: "\(day.longLabel), Pro") : day.longLabel)
                    .accessibilityIdentifier("day\(days.firstIndex(of: day) ?? 0)")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.vertical, 2)
        }
        .scrollClipDisabled()
        .sensoryFeedback(.selection, trigger: selection)
        .sheet(isPresented: $showPro) { ProSheet() }
    }
}

// MARK: - Session slot

private struct TitleOnlyIf: LabelStyle {
    let condition: Bool
    @ViewBuilder func makeBody(configuration: Configuration) -> some View {
        if condition {
            configuration.title
        } else {
            HStack(spacing: 6) { configuration.icon; configuration.title }
        }
    }
}

struct SlotPicker: View {
    @Binding var options: SearchOptions
    /// The "My hours" editor, opened by tapping that session once it's selected.
    @State private var editingHours = false
    @Namespace private var highlight
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 4) {
            ForEach(SessionSlot.appChoices, id: \.self) { slot in
                let on = options.slot == slot
                let editable = on && slot == .custom
                Button {
                    if editable { editingHours = true } else { withAnimation(.snappy) { options.slot = slot } }
                } label: {
                    let hours = slot == .custom ? options.customHours : slot.hours
                    VStack(spacing: 1) {
                        // Four across: names only (the icons would push them to "Mor…").
                        Text(slot.label)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(typeSize.isAccessibilitySize ? 0.55 : 0.7)
                        HStack(spacing: 2) {
                            Text(verbatim: "\(hours.lowerBound)–\(hours.upperBound + 1)h")
                            if editable {
                                Image(systemName: "pencil").imageScale(.small)
                            }
                        }
                        .font(.caption2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(on ? Color.white.opacity(0.85) : Color.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundStyle(on ? Color.white : Color.primary)
                    .background {
                        if on {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(Color.accentColor.gradient)
                                .matchedGeometryEffect(id: "slot", in: highlight)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: "\(slot.label), \(SessionSlot.label(hours(of: slot)))"))
                .accessibilityHint(editable ? Text("Edit your hours") : Text(verbatim: ""))
                .accessibilityIdentifier("slot-\(slot.rawValue)")
                .accessibilityAddTraits(on ? .isSelected : [])
                .popover(isPresented: Binding(get: { editingHours && slot == .custom },
                                              set: { editingHours = $0 })) {
                    CustomHoursEditor(options: $options)
                        .padding()
                        .frame(width: 280)
                        .presentationCompactAdaptation(.popover)
                }
            }
        }
        .padding(4)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .sensoryFeedback(.selection, trigger: options.slot)
    }

    private func hours(of slot: SessionSlot) -> ClosedRange<Int> {
        slot == .custom ? options.customHours : slot.hours
    }
}

/// From / Until steppers for "My hours", in the editor opened from that session.
private struct CustomHoursSteppers: View {
    @Binding var options: SearchOptions

    var body: some View {
        Stepper("From \(options.customHours.lowerBound):00",
                value: Binding(get: { options.customHours.lowerBound }, set: { options.setCustomStart($0) }),
                in: SearchOptions.customStartRange)
            .accessibilityIdentifier("customFrom")
        Stepper("Until \(options.customHours.upperBound + 1):00",
                value: Binding(get: { options.customHours.upperBound + 1 }, set: { options.setCustomEnd($0) }),
                in: SearchOptions.customEndRange)
            .accessibilityIdentifier("customUntil")
    }
}

/// The small editor opened from the "My hours" session on the home screen.
private struct CustomHoursEditor: View {
    @Binding var options: SearchOptions

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("My hours").font(.headline)
            CustomHoursSteppers(options: $options)
                .monospacedDigit()
            Text("Hours after sunset never count.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .sensoryFeedback(.selection, trigger: options.customHours)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("customHoursEditor")
    }
}

// MARK: - Drive

/// Max drive and "closer is better", opened from the drive tile.
struct DriveOptionsSheet: View {
    @Binding var options: SearchOptions
    @Environment(PlanStore.self) private var plan
    @Environment(\.dismiss) private var dismiss

    /// Last selectable drive step under the plan.
    private var maxDriveIndex: Int {
        plan.entitlements.maxDriveMinutes.map { DriveSteps.index(of: $0) } ?? DriveSteps.minutes.count - 1
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Max drive")
                            Spacer()
                            Text(DriveSteps.label(options.maxDriveMinutes))
                                .font(.title3.weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(.tint)
                                .contentTransition(.numericText(value: options.maxDriveMinutes))
                        }
                        Slider(value: driveIndex, in: 0...Double(maxDriveIndex), step: 1) {
                            Text("Max drive")
                        } minimumValueLabel: {
                            Text("15 min").font(.caption2)
                        } maximumValueLabel: {
                            Text(DriveSteps.label(DriveSteps.minutes[maxDriveIndex])).font(.caption2)
                        }
                        .accessibilityValue(DriveSteps.label(options.maxDriveMinutes))
                        .accessibilityIdentifier("driveSlider")
                    }
                    if plan.entitlements.maxDriveMinutes != nil {
                        ProLockRow(title: String(localized: "Drives up to 10 h"), detail: String(localized: "Weekend trips with Pro"))
                    }
                    Toggle("Closer is better", isOn: $options.distanceMatters)
                } footer: {
                    Text(options.distanceMatters
                         ? "Nearer spots rank higher when the wind is similar."
                         : "Spots are ranked on conditions only.")
                }
            }
            .navigationTitle("Drive")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .sensoryFeedback(.selection, trigger: options.maxDriveMinutes)
    }

    private var driveIndex: Binding<Double> {
        Binding(get: { Double(DriveSteps.index(of: options.maxDriveMinutes)) },
                set: { options.maxDriveMinutes = DriveSteps.minutes[Int($0.rounded())] })
    }
}

// MARK: - Water and weather

/// Flat or wavy water, good weather only (WHE-221), opened from the water & weather tile.
struct ConditionsSheet: View {
    @Binding var options: SearchOptions
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Water", selection: waterBinding) {
                        Text("Flat", comment: "Water choice: flat water").tag(WaterPreference.flat)
                        Text("Wavy", comment: "Water choice: waves").tag(WaterPreference.wavy)
                        Text("Either", comment: "Water choice: flat or wavy").tag(WaterPreference.either)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("waterPicker")
                } header: {
                    Text("Water")
                } footer: {
                    Text(waterFooter)
                }

                Section {
                    Picker("Weather", selection: weatherBinding) {
                        Text("Good weather only").tag(WeatherPreference.fair)
                        Text("Any weather").tag(WeatherPreference.any)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("weatherPicker")
                } header: {
                    Text("Weather")
                } footer: {
                    Text(options.weather == .fair
                         ? "Spots and hours under cloud or rain rank lower. Storms always score 0."
                         : "Clouds and light rain don't change the ranking. Storms always score 0.")
                }
            }
            .navigationTitle("Water & weather")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }

    private var waterBinding: Binding<WaterPreference> {
        Binding(get: { options.water ?? .either }, set: { options.water = $0 == .either ? nil : $0 })
    }

    private var weatherBinding: Binding<WeatherPreference> {
        Binding(get: { options.weather ?? .any }, set: { options.weather = $0 == .any ? nil : $0 })
    }

    private var waterFooter: String {
        switch options.water ?? .either {
        case .flat: String(localized: "Lagoons, lakes and calm sea rank higher.")
        case .wavy: String(localized: "Spots with waves forecast rank higher.")
        case .either: String(localized: "Flat or wavy, the wind decides.")
        }
    }
}

// MARK: - Start point

struct StartPointPicker: View {
    @Binding var selection: StartPoint
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    @State private var results: [StartPoint] = []

    var body: some View {
        List {
            Button {
                selection = .currentLocation
                dismiss()
            } label: {
                Label("Current location", systemImage: "location.fill")
            }
            ForEach(results, id: \.name) { place in
                Button {
                    selection = place
                    dismiss()
                } label: {
                    Label(place.name, systemImage: "mappin")
                }
            }
        }
        .navigationTitle("Start from")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Town, address…")
        .task(id: query) {
            guard query.count >= 3 else { results = []; return }
            try? await Task.sleep(for: .milliseconds(300))   // debounce typing
            guard !Task.isCancelled else { return }
            results = await LocationService.searchPlaces(query)
        }
    }
}
