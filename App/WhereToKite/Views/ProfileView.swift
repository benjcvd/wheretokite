import SwiftUI
import KiteCore

extension RiderProfile {
    static let starter = RiderProfile(weightKg: 75, kites: [9, 12], level: .intermediate)

    /// "75 kg · 9 · 12 m"
    var shortSummary: String {
        "\(Int(weightKg)) kg · " + kites.sorted().map { $0.formatted() }.joined(separator: " · ") + " m"
    }
}

extension ProfileStore {
    /// Live binding: edits are saved as they happen.
    var editable: Binding<RiderProfile> {
        Binding(get: { self.profile ?? .starter }, set: { self.profile = $0 })
    }

    var weightsBinding: Binding<ScoreWeights> {
        Binding(get: { (self.profile ?? .starter).scoreWeights },
                set: { var p = self.profile ?? .starter; p.scoreWeights = $0; self.profile = p })
    }
}

// MARK: - Onboarding (first launch only)

struct OnboardingView: View {
    @Environment(ProfileStore.self) private var profiles
    @State private var draft = RiderProfile.starter
    @State private var accepted = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "wind")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 64, height: 64)
                        .background(ScoreStyle.gradient(90), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .accessibilityHidden(true)
                    Text("Where to kite?")
                        .font(.largeTitle.bold())
                    Text("Tell us about you and your kites once. We match every spot's wind to your gear and give you a straight answer.")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 24)

                ProfileFields(profile: $draft)

                Toggle(isOn: $accepted) {
                    Text(Disclaimer.short).font(.footnote)
                }
                .toggleStyle(CheckboxToggleStyle())
                .accessibilityIdentifier("acceptTerms")
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            Button {
                profiles.disclaimerAccepted = true
                withAnimation(.snappy) { profiles.profile = draft }
            } label: {
                Text("Start")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .prominentButton()
            .controlSize(.large)
            .disabled(!accepted)
            .padding(.horizontal)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .sensoryFeedback(.success, trigger: profiles.profile != nil)
            .acceptBar()
        }
    }
}

extension View {
    /// Solid strip behind a bottom accept button, so the text being accepted never shows
    /// through the see-through (glass) button while it scrolls (WHE-282).
    func acceptBar(_ color: Color = Color(.systemGroupedBackground)) -> some View {
        frame(maxWidth: .infinity)
            .background(color)
            .overlay(alignment: .top) { Divider() }
    }
}

// MARK: - "Me" tab

/// Short settings list (WHE-280): the profile editor itself lives behind the rider chip
/// and the "Your profile" row, so it exists in one place.
struct MeView: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(PlanStore.self) private var plan
    @State private var showReport = false
    @State private var debugAlertResult: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        ProfileEditor()
                            .navigationTitle("Rider profile")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        let profile = profiles.profile ?? .starter
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Your profile")
                                Text(verbatim: "\(profile.level.label) · \(profile.shortSummary)")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "figure.surfing")
                        }
                    }
                    .accessibilityIdentifier("meProfile")
                } footer: {
                    Text("Changes are saved automatically and used for your next search.")
                }
                if GoAlerts.isAvailable { GoAlertsSection() }
                Section {
                    LanguageRow()
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About, safety & privacy", systemImage: "info.circle")
                    }
                    .accessibilityIdentifier("about")
                    Button { showReport = true } label: {
                        Label("Report an issue or a missing spot", systemImage: "flag")
                    }
                    .accessibilityIdentifier("meReportIssue")
                }
                #if DEBUG
                Section {
                    Toggle("Unlock Pro (development builds only)",
                           isOn: Binding(get: { plan.isPro }, set: { plan.isPro = $0 }))
                        .font(.footnote)
                        .accessibilityIdentifier("debugUnlockPro")
                    if GoAlerts.isAvailable {
                        Button {
                            Task { debugAlertResult = await GoAlerts.check(force: true).map(\.spotName).joined(separator: ", ") }
                        } label: {
                            Text(verbatim: "Run the Go check now (development builds only)")
                        }
                        .font(.footnote)
                        .accessibilityIdentifier("debugGoCheck")
                        if let debugAlertResult {
                            Text(verbatim: debugAlertResult.isEmpty ? "No Go today or tomorrow" : "Sent: \(debugAlertResult)")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                #endif
            }
            .navigationTitle("Me")
            .sheet(isPresented: $showReport) { ReportIssueSheet() }
        }
    }
}

/// The one rider profile editor: gear, level, wind side, and the Pro scoring choices.
/// Shown by the rider chip (sheet) and by Me → Your profile.
struct ProfileEditor: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(PlanStore.self) private var plan

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ProfileFields(profile: profiles.editable)
                if plan.entitlements.scoreWeights || plan.showsPro {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("What matters to you").font(.headline)
                        if plan.entitlements.scoreWeights {
                            WeightsEditor(weights: profiles.weightsBinding)
                        } else {
                            ProLockRow(title: String(localized: "Weigh wind, gusts, direction and drive your way"),
                                       detail: String(localized: "Scores use the standard weights on the free plan"))
                                .padding(16)
                                .card()
                        }
                    }
                }
                if plan.entitlements.pickModel || plan.showsPro {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Forecast model").font(.headline)
                        if plan.entitlements.pickModel {
                            WindModelPicker(choice: Binding(get: { profiles.windModel },
                                                            set: { profiles.windModel = $0 }))
                        } else {
                            ProLockRow(title: String(localized: "Grade spots on the forecast model you trust"),
                                       detail: String(localized: "Free scores use our tested mix of models"))
                                .padding(16)
                                .card()
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Forecast model (WHE-240, Pro)

extension WindModel {
    /// Name in the picker and on the spot page.
    var title: String {
        switch self {
        case .mix: String(localized: "WhereToKite mix (recommended)", comment: "Forecast model choice: our blend of Météo-France, ECMWF and GFS")
        case .meteoFrance: String(localized: "Météo-France only (AROME, ARPEGE)", comment: "Forecast model choice")
        case .ecmwf: String(localized: "ECMWF only", comment: "Forecast model choice")
        case .gfs: String(localized: "GFS only", comment: "Forecast model choice")
        }
    }
}

struct WindModelPicker: View {
    @Binding var choice: WindModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(WindModel.allCases, id: \.self) { m in
                Button { choice = m } label: {
                    HStack {
                        Text(m.title).foregroundStyle(.primary)
                        Spacer(minLength: 8)
                        if m == choice {
                            Image(systemName: "checkmark").fontWeight(.semibold).foregroundStyle(Color.accentColor)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(m == choice ? .isSelected : [])
                .accessibilityIdentifier("windModel-\(m.rawValue)")
                if m != WindModel.allCases.last { Divider() }
            }
            Text("One model alone read the real wind less well than our mix in our tests. The confidence badge still compares every model.",
                 comment: "Under the forecast model picker (WHE-240)")
                .font(.caption)
                .foregroundStyle(.secondary)
            if choice == .meteoFrance {
                Text("Météo-France goes 3 days ahead: further out, the mix stands in.",
                     comment: "Under the forecast model picker when Météo-France is chosen")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .card()
    }
}

// MARK: - Language

/// The app's language, apart from the phone's. iOS reads it at launch (the same per-app
/// setting as Settings > WhereToKite > Language), so a change applies on the next launch.
enum AppLanguage {
    private static let key = "AppleLanguages"

    /// The languages the app ships, e.g. ["en", "es", "pt-BR"].
    static var available: [String] { Bundle.main.localizations.filter { $0 != "Base" }.sorted() }

    /// The language the screens are in now.
    static var current: String { Bundle.main.preferredLocalizations.first ?? "en" }

    /// nil = follow the phone. Read from the app's own defaults, where Settings writes it too.
    static var chosen: String? {
        get {
            let domain = Bundle.main.bundleIdentifier.flatMap { UserDefaults.standard.persistentDomain(forName: $0) }
            guard let first = (domain?[key] as? [String])?.first else { return nil }
            return shipped(first)
        }
        set {
            if let newValue {
                UserDefaults.standard.set([newValue], forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }

    /// What the screens will be in after a relaunch.
    static var next: String {
        if let chosen { return chosen }
        return Locale.preferredLanguages.lazy.compactMap { shipped($0) }.first ?? "en"
    }

    /// The shipped localization a language id falls back to: "pt-BR" itself, "es-MX" → "es",
    /// "pt-PT" → "pt-BR". nil if the app doesn't speak that language.
    static func shipped(_ id: String, in available: [String] = available) -> String? {
        if let exact = available.first(where: { $0.caseInsensitiveCompare(id) == .orderedSame }) { return exact }
        let language = { (s: String) in Locale(identifier: s).language.languageCode?.identifier }
        return available.first { language($0) == language(id) }
    }

    /// "Español", "English": each language in its own words.
    static func name(_ code: String) -> String {
        let locale = Locale(identifier: code)
        // "pt-BR" → "Português (Brasil)"; plain codes keep the bare language name.
        let name = code.contains("-") ? locale.localizedString(forIdentifier: code) : locale.localizedString(forLanguageCode: code)
        return name.map { $0.prefix(1).uppercased(with: locale) + $0.dropFirst() } ?? code
    }
}

private struct LanguageRow: View {
    @State private var chosen = AppLanguage.chosen
    @State private var showReopen = false

    var body: some View {
        Picker(selection: Binding(get: { chosen ?? "" }, set: { pick($0.isEmpty ? nil : $0) })) {
            Text("Same as iPhone").tag("")
            ForEach(AppLanguage.available, id: \.self) { code in
                Text(verbatim: AppLanguage.name(code)).tag(code)
            }
        } label: {
            Label("Language", systemImage: "globe")
        }
        .pickerStyle(.menu)
        .accessibilityIdentifier("languagePicker")
        .alert("Reopen WhereToKite", isPresented: $showReopen) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The new language shows the next time you open the app: swipe it away from the app switcher, then open it again.")
        }
    }

    private func pick(_ code: String?) {
        chosen = code
        AppLanguage.chosen = code
        if AppLanguage.next != AppLanguage.current { showReopen = true }
    }
}

/// Opened from the rider chip on the search screen.
struct ProfileSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ProfileEditor()
                .navigationTitle("Rider profile")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
                }
        }
    }
}

// MARK: - Shared editor

struct ProfileFields: View {
    @Binding var profile: RiderProfile
    /// Set when the rider tries to remove their only kite.
    @State private var keepOneKite = false

    private static let sizes: [Double] = [4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 17, 19]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            section(String(localized: "Weight")) {
                HStack {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(profile.weightKg))")
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: profile.weightKg))
                        Text("kg").font(.title3.weight(.semibold)).foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    Spacer()
                    Stepper("Weight", value: $profile.weightKg.animation(.snappy), in: 35...140, step: 1)
                        .labelsHidden()
                        .accessibilityValue("\(Int(profile.weightKg)) kilograms")
                }
                .padding(16)
                .card()
            }

            section(String(localized: "Your kites"), footer: keepOneKite
                    ? String(localized: "Keep at least one kite: add another size before removing this one.")
                    : String(localized: "Tap every size you own.")) {
                VStack(alignment: .leading, spacing: 14) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 58), spacing: 8)], spacing: 8) {
                        ForEach(Self.sizes, id: \.self) { size in
                            kiteChip(size)
                        }
                    }
                    KiteRangesChart(profile: profile)
                }
                .padding(16)
                .card()
            }

            section(String(localized: "Level"), footer: levelFooter) {
                HStack(spacing: 8) {
                    ForEach(Level.allCases, id: \.self) { level in
                        let on = profile.level == level
                        Button {
                            withAnimation(.snappy) {
                                profile.level = level
                                profile.offshoreChoice = nil   // back to the new level's default
                            }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: level.symbol).font(.title3)
                                Text(level.label).font(.footnote.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
                                Text(level.skills)
                                    .font(.caption2)
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(on ? Color.white.opacity(0.85) : Color.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                            .foregroundStyle(on ? Color.white : Color.primary)
                            .background {
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(on ? AnyShapeStyle(Color.accentColor.gradient) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)))
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("level-\(level.rawValue)")
                        .accessibilityAddTraits(on ? .isSelected : [])
                        .sensoryFeedback(.selection, trigger: on)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            if OffshoreTolerance.choices(for: profile.level).count > 1 {
                section(String(localized: "Where the wind may come from"), footer: offshoreFooter) {
                    HStack(spacing: 10) {
                        offshoreCard(.sideShoreOnly, title: String(localized: "From the sea only"))
                        offshoreCard(.sideOffshore, title: String(localized: "A little from the land too"))
                    }
                }
            }
        }
    }

    private func kiteChip(_ size: Double) -> some View {
        let on = profile.kites.contains(size)
        return Button {
            withAnimation(.snappy) {
                if on {
                    // Keep at least one kite.
                    if profile.kites.count > 1 {
                        profile.kites.removeAll { $0 == size }
                    } else {
                        keepOneKite = true
                    }
                } else {
                    profile.kites = (profile.kites + [size]).sorted()
                    keepOneKite = false
                }
            }
        } label: {
            Text(verbatim: "\(size.formatted()) m")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 40)
                .foregroundStyle(on ? Color.white : Color.primary)
                .background {
                    Capsule().fill(on ? AnyShapeStyle(Color.accentColor.gradient) : AnyShapeStyle(Color(.tertiarySystemFill)))
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(size.formatted()) square metre kite")
        .sensoryFeedback(.warning, trigger: keepOneKite) { _, new in new }
        .accessibilityAddTraits(on ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: on)
    }

    private func section<Content: View>(_ title: String, footer: String? = nil,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            content()
            if let footer {
                Text(footer).font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private var levelFooter: String {
        let limits = ScoringRules().limits(profile.level)
        return switch profile.level {
        case .beginner: String(localized: "Mean wind up to \(Int(limits.wind)) kn. Wind: onshore or side-onshore only.")
        case .intermediate, .advanced: String(localized: "Mean wind up to \(Int(limits.wind)) kn.", comment: "Level limit: maximum mean wind (gusts can go higher)")
        }
    }

    private var offshoreFooter: String {
        profile.offshoreTolerance == .sideShoreOnly
            ? String(localized: "Spots count only when the wind blows onto the beach or along it.")
            : String(localized: "Spots also count when the wind comes a little from the land. That wind is gustier and pushes you out, so they get a warning. Wind straight from the land never counts.")
    }

    /// One choice, drawn: sea on top, beach below, the fan shows where the wind may come from.
    private func offshoreCard(_ choice: OffshoreTolerance, title: String) -> some View {
        let on = profile.offshoreTolerance == choice
        return Button {
            withAnimation(.snappy) { profile.offshoreTolerance = choice }
        } label: {
            VStack(spacing: 8) {
                WindFanDrawing(fromLand: choice == .sideOffshore)
                    .frame(height: 78)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .padding(8)
            .foregroundStyle(Color.primary)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(on ? Color.accentColor : Color.clear, lineWidth: 2.5)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier("offshore-\(choice.rawValue)")
        .accessibilityAddTraits(on ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: on)
    }
}

/// Top-down beach: sea above, sand below, rider on the shoreline. Each card draws its own wind:
/// "from the sea" = arrows blowing from the sea onto the beach; "from the land too" = one of
/// those plus an orange arrow starting on the land and blowing out to sea (WHE-216: the two
/// cards must not look alike). Illustrative, not to scale: Ben wants no angles on screen.
private struct WindFanDrawing: View {
    let fromLand: Bool

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let shoreY = h * 0.55
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.93, green: 0.84, blue: 0.62)))
            var sea = Path()
            sea.move(to: .zero)
            sea.addLine(to: CGPoint(x: w, y: 0))
            sea.addLine(to: CGPoint(x: w, y: shoreY))
            sea.addCurve(to: CGPoint(x: 0, y: shoreY),
                         control1: CGPoint(x: w * 0.66, y: shoreY - 4), control2: CGPoint(x: w * 0.33, y: shoreY + 4))
            sea.closeSubpath()
            ctx.fill(sea, with: .color(Color(red: 0.36, green: 0.66, blue: 0.86)))

            func arrow(_ tail: CGPoint, _ head: CGPoint, _ color: Color, _ width: CGFloat) {
                var a = Path()
                a.move(to: tail)
                a.addLine(to: head)
                let dir = atan2(head.y - tail.y, head.x - tail.x)
                let barb = width * 3.5
                for s in [-1.0, 1.0] {
                    a.move(to: head)
                    a.addLine(to: CGPoint(x: head.x - barb * cos(dir + s * 0.55), y: head.y - barb * sin(dir + s * 0.55)))
                }
                ctx.stroke(a, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }

            if fromLand {
                // One sea breeze, faded, and the land wind crossing the beach out to sea.
                arrow(CGPoint(x: w * 0.25, y: h * 0.08), CGPoint(x: w * 0.25, y: shoreY - 8), .white.opacity(0.7), 2)
                arrow(CGPoint(x: w * 0.42, y: h * 0.94), CGPoint(x: w * 0.9, y: h * 0.14), .orange, 3.5)
            } else {
                // Wind from the sea onto the beach: straight in and slightly from each side.
                arrow(CGPoint(x: w * 0.12, y: h * 0.1), CGPoint(x: w * 0.3, y: shoreY - 8), .white, 2.5)
                arrow(CGPoint(x: w * 0.5, y: h * 0.06), CGPoint(x: w * 0.5, y: shoreY - 8), .white, 2.5)
                arrow(CGPoint(x: w * 0.88, y: h * 0.1), CGPoint(x: w * 0.7, y: shoreY - 8), .white, 2.5)
            }
            // The rider on the beach.
            let c = CGPoint(x: w * 0.5, y: shoreY + (fromLand ? 0 : 6))
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - 4, y: c.y - 4, width: 8, height: 8)), with: .color(.black.opacity(0.75)))
        }
    }
}

/// Each kite's usable wind range on a shared knot axis, coloured with the wind scale.
private struct KiteRangesChart: View {
    let profile: RiderProfile

    private var ranges: [KiteRange] {
        profile.kites.sorted().map { KiteRange.make(size: $0, weightKg: profile.weightKg) }
    }

    var body: some View {
        let lo = 5.0, hi = 40.0
        VStack(alignment: .leading, spacing: 6) {
            Text("Wind range per kite")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ForEach(ranges, id: \.size) { r in
                HStack(spacing: 8) {
                    Text(verbatim: "\(r.size.formatted()) m")
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .frame(width: 40, alignment: .leading)
                    GeometryReader { geo in
                        let x0 = (max(lo, r.minKn) - lo) / (hi - lo) * geo.size.width
                        let x1 = (min(hi, r.maxKn) - lo) / (hi - lo) * geo.size.width
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(.tertiarySystemFill))
                            Capsule()
                                .fill(LinearGradient(colors: [WindStyle.color(r.minKn), WindStyle.color(r.maxKn)],
                                                     startPoint: .leading, endPoint: .trailing))
                                .frame(width: max(8, x1 - x0))
                                .offset(x: x0)
                        }
                    }
                    .frame(height: 10)
                    Text(verbatim: "\(Int(r.minKn.rounded()))–\(Int(r.maxKn.rounded())) kn")
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .frame(width: 64, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(r.size.formatted()) metre kite: \(Int(r.minKn.rounded())) to \(Int(r.maxKn.rounded())) knots")
            }
        }
    }
}

// MARK: - Score weights

/// One slider per score factor: ignore … a lot (0…2, 1 = default).
struct WeightsEditor: View {
    @Binding var weights: ScoreWeights

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            row(String(localized: "Wind strength"), String(localized: "Wind that fits your kites and style"), \.strength, "wind")
            row(String(localized: "Steady wind"), String(localized: "Few gusts"), \.steadiness, "waveform.path")
            row(String(localized: "Wind direction"), String(localized: "Side-onshore over onshore or cross-shore"), \.direction, "location.north.line")
            row(String(localized: "Short drive"), String(localized: "How much far spots lose when distance matters"), \.distance, "car")
            if !weights.isDefault {
                Button("Reset to default") {
                    withAnimation(.snappy) { weights = ScoreWeights() }
                }
                .font(.subheadline)
            }
        }
        .padding(16)
        .card()
    }

    private func row(_ title: String, _ subtitle: String, _ key: WritableKeyPath<ScoreWeights, Double>,
                     _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(title, systemImage: icon).font(.subheadline.weight(.semibold))
                Spacer()
                Text(Self.label(weights[keyPath: key]))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Slider(value: Binding(get: { weights[keyPath: key] }, set: { weights[keyPath: key] = $0 }),
                   in: ScoreWeights.range, step: 0.25)
                .accessibilityLabel(title)
                .accessibilityValue(Self.label(weights[keyPath: key]))
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
        .sensoryFeedback(.selection, trigger: Self.label(weights[keyPath: key]))
    }

    static func label(_ w: Double) -> String {
        switch w {
        case ..<0.125: String(localized: "Ignore", comment: "Score weight")
        case ..<0.75: String(localized: "Less", comment: "Score weight")
        case ..<1.25: String(localized: "Normal", comment: "Score weight")
        case ..<1.75: String(localized: "More", comment: "Score weight")
        default: String(localized: "A lot", comment: "Score weight")
        }
    }
}

/// A checkbox for agreeing to terms (a switch reads as a setting, not an agreement).
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(configuration.isOn ? Color.accentColor : Color.secondary)
                configuration.label.foregroundStyle(.primary).multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(configuration.isOn ? .isSelected : [])
    }
}


/// Me → Go alerts (WHE-557): one switch. Turning it on asks for notification permission.
struct GoAlertsSection: View {
    @Environment(\.openURL) private var openURL
    @State private var isOn = GoAlerts.isEnabled
    @State private var denied = false

    var body: some View {
        Section {
            Toggle(isOn: Binding(get: { isOn }, set: { turn($0) })) {
                Label("Tell me when a spot turns Go", systemImage: "bell.badge")
            }
            .accessibilityIdentifier("goAlertsToggle")
            if denied {
                Button("Notifications are off for WhereToKite. Turn them on in Settings.") {
                    if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                }
                .font(.footnote)
            }
        } header: {
            Text("Go alerts")
        } footer: {
            Text("Your phone checks the spots within your drive for today, before your session, and for tomorrow, and tells you when one turns Go for your kites. At most one alert a day. It uses your last search and runs on your phone: nothing about you leaves it. iOS picks when the check runs, so an alert can come late.")
        }
        .task {
            if isOn, await GoAlerts.notificationsDenied { denied = true }
        }
    }

    private func turn(_ on: Bool) {
        isOn = on
        guard on else {
            GoAlerts.isEnabled = false
            denied = false
            return
        }
        Task {
            let allowed = await GoAlerts.requestPermission()
            denied = !allowed
            isOn = allowed
            GoAlerts.isEnabled = allowed
        }
    }
}
