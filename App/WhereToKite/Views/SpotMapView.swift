import MapKit
import SwiftUI
import KiteCore

/// The spot's wind drawn on a map (WHE-156): the open water from the catalogue and one arrow
/// for the wind, tip on the launch, tail upwind. No animated flow: one forecast point per spot.
enum ShoreAngleStyle {
    /// Green when the wind comes from the water or along the beach, orange when it turns
    /// side-offshore, red offshore; white when the beach direction is unknown.
    static func color(_ relativeAngle: Double?) -> Color {
        guard let a = relativeAngle else { return .white }
        switch a {
        // Same edges as the score (WHE-301): side-shore up to `sideShoreMaxDeg`, offshore from
        // `offshoreFromDeg` (120°, Ben 2 Nov; this read 130° before), so arrow and wedge agree.
        case ..<rules.sideShoreMaxDeg: return good
        case ..<rules.offshoreFromDeg: return .orange
        default: return .red
        }
    }

    private static let rules = ScoringRules()
    static let good = Color(red: 0.25, green: 0.85, blue: 0.45)

    /// "13–18 kn · side-onshore", or "13–18 kn · SW" when the beach direction is unknown: the
    /// lightest to strongest hour, the same range as the verdict under the map (WHE-276).
    static func label(_ s: MapWind.Summary) -> String {
        let how = s.relativeAngle.map(Vocab.angle) ?? Vocab.compass(s.directionDeg)
        let r = s.speedRangeKn
        if r.lowerBound == r.upperBound {
            return String(localized: "\(r.upperBound) kn · \(how)", comment: "Wind on the spot map: speed and angle to the beach")
        }
        return "\(r.lowerBound)–\(r.upperBound) kn · \(how)"
    }
}

struct SpotWindOverlay: MapContent {
    let spot: Spot
    let wind: MapWind.Summary
    /// One arrow per weather model (`MapWind.modelArrows`), those within 20° sharing one, each
    /// coloured by its own angle to the beach, instead of the single arrow (WHE-243). nil = no model split.
    var modelArrows: [MapWind.ModelArrow]? = nil
    /// The rider's scorer: draws the wind directions the spot works in for them (WHE-301).
    /// nil = no wedges.
    var scorer: Scorer? = nil
    /// Arrow length on the ground; sized for the spot page's 4 km map.
    var lengthM: Double = 1100
    /// Shaft width on the ground: wider on the small spot-page map so it reads at a glance.
    var shaftWidthM: Double = 80

    private var at: Coordinate { Coordinate(latitude: spot.latitude, longitude: spot.longitude) }
    private func cl(_ c: [Coordinate]) -> [CLLocationCoordinate2D] {
        c.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    var body: some MapContent {
        // The open water as a blue glow fanning out from the launch (WHE-267, WHE-295, WHE-305):
        // three nested bands, darker near the launch, the outer one rimmed in white. Under the arrows.
        // Sized to the beach when its length is known (WHE-295). Its beach edge follows the
        // real shore when the catalogue has it (WHE-305), else a straight edge.
        if let side = MapWind.waterSide(spot, side: wind.side) {
            let radius = MapWind.glowRadius(spot, sectorDeg: side.waterSectorDeg, fallbackM: lengthM * 0.7)
            let shore = MapWind.shore(spot, side: side)
            ForEach(Self.glowBands, id: \.self) { share in
                MapPolygon(coordinates: cl(Self.glow(at: MapWind.launch(spot, side: side), side: side,
                                                     shore: shore, radiusM: radius * share)))
                    .foregroundStyle(Self.waterBlue.opacity(0.24))
                    .stroke(.white.opacity(share == 1 ? 0.8 : 0), lineWidth: 1.5)
            }
        }
        // The winds the spot works in (WHE-301): a band round the arrows' tails, green where the
        // score accepts the wind, orange where only side-offshore does, none offshore. Outside the
        // water glow, so a wind that works has its tail in green.
        if let scorer {
            ForEach(Array(MapWind.windSectors(spot, scorer: scorer).enumerated()), id: \.offset) { _, s in
                MapPolygon(coordinates: cl(MapWind.sectorBand(at: at, s, innerM: lengthM * 0.8, outerM: lengthM * 1.02)))
                    .foregroundStyle((s.kind == .good ? ShoreAngleStyle.good : .orange).opacity(0.5))
                    .stroke(.black.opacity(0.25), lineWidth: 0.5)
            }
        }
        if let models = modelArrows, Self.splits(models) {
            ForEach(Array(MapWind.group(models).enumerated()), id: \.offset) { _, g in
                arrow(from: Self.direction(g), color: color(g), width: shaftWidthM * 0.8)
            }
        } else {
            arrow(from: wind.directionDeg, color: color(wind.directionDeg, angle: wind.relativeAngle), width: shaftWidthM)
        }
        // Model names are drawn over the map by `SpotWindTags`: map annotations showed only
        // some of the time (WHE-268).
    }

    /// The arrow's colour: with the rider's scorer, the same verdict as the wedge it points
    /// from (WHE-301: a cove's cross wind is orange, a spit's open-sea wind red), else by angle.
    private func color(_ deg: Double, angle: Double?) -> Color {
        guard let scorer, !spot.allSides.isEmpty else { return ShoreAngleStyle.color(angle) }
        return switch MapWind.sectorKind(directionDeg: deg, sides: spot.allSides, scorer: scorer) {
        case .good: ShoreAngleStyle.good
        case .sideOffshore, .overLand: .orange
        case nil: .red
        }
    }

    /// A group of model arrows: the worst of its models.
    private func color(_ g: [MapWind.ModelArrow]) -> Color {
        guard scorer != nil else { return ShoreAngleStyle.color(Self.worstAngle(g)) }
        let colors = g.map { color($0.directionDeg, angle: $0.relativeAngle) }
        return colors.first { $0 == .red } ?? colors.first { $0 == .orange } ?? colors.first ?? .white
    }

    /// The tags over the map (WHE-294): none when the models agree (one arrow, its speed and
    /// angle are in the card), else each arrow's model names at its tail ("ECMWF", "GFS · ICON").
    static func tags(spot: Spot, modelArrows: [MapWind.ModelArrow]?, lengthM: Double = 1100)
        -> [(tail: Coordinate, label: String, color: Color)] {
        guard let models = modelArrows, splits(models) else { return [] }
        let at = Coordinate(latitude: spot.latitude, longitude: spot.longitude)
        return MapWind.group(models).map { g in
            (Geo.destination(at, bearingDeg: direction(g), distanceM: lengthM),
             g.map { ModelWindsDetail.shortName($0.model) }.joined(separator: " · "),
             ShoreAngleStyle.color(worstAngle(g)))
        }
    }

    /// One band of the water glow: bounded by the real shore when known, else the wedge.
    static func glow(at: Coordinate, side: SpotSide, shore: [Coordinate]?, radiusM: Double) -> [Coordinate] {
        shore.flatMap { MapWind.waterShape(at: at, seaFacingDeg: side.seaFacingDeg, shore: $0, radiusM: radiusM) }
            ?? MapWind.waterWedge(at: at, seaFacingDeg: side.seaFacingDeg, sectorDeg: side.waterSectorDeg, radiusM: radiusM)
    }

    /// The water's colour: blue with a white rim, as before WHE-295 (Ben: the white glow was
    /// hard to see on the satellite map, WHE-305). The rim follows the real shore now.
    static let waterBlue = Color(red: 0.2, green: 0.55, blue: 1.0)

    /// Radii of the water glow's bands as a share of its radius (`MapWind.glowRadius`): overlapping, they stack
    /// to about 55 % opacity near the launch and 24 % at the rim (WHE-295, WHE-305).
    static let glowBands: [Double] = [1, 0.66, 0.33]

    /// True when the models are more than 20° apart, so the map draws more than one arrow:
    /// the "Models disagree" note follows the arrows, not a separate threshold (WHE-268).
    static func splits(_ modelArrows: [MapWind.ModelArrow]?) -> Bool {
        (modelArrows.map { MapWind.group($0).count } ?? 0) > 1
    }

    static func direction(_ g: [MapWind.ModelArrow]) -> Double { Geo.circularStats(g.map(\.directionDeg)).mean }
    static func worstAngle(_ g: [MapWind.ModelArrow]) -> Double? { g.compactMap(\.relativeAngle).max() }

    static func tag(_ label: String, _ color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(verbatim: label)
        }
        .font(.caption2.weight(.semibold))
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(.ultraThinMaterial, in: Capsule())
        .environment(\.colorScheme, .dark)
        .foregroundStyle(.white)
        .fixedSize()
    }

    /// The arrow as one filled shape (WHE-294): rounded tail, swept-back head, tip on the launch,
    /// coloured by the angle to the beach, with a thin dark rim so it reads on sand and sea.
    @MapContentBuilder
    private func arrow(from deg: Double, color: Color, width: Double) -> some MapContent {
        let shape = MapWind.arrowShape(at: at, fromDeg: deg, lengthM: lengthM, shaftWidthM: width)
        MapPolygon(coordinates: cl(shape.outline))
            .foregroundStyle(color)
            .stroke(.black.opacity(0.4), lineWidth: 1)
    }
}

/// The arrows' model names drawn over a map, just beyond each arrow's tail, through the map's
/// `MapProxy`. Map annotations were dropped on the still preview and only sometimes shown full
/// screen (WHE-268), so both maps use this. `camera` is passed only to redraw when the map moves;
/// `laidOut` redraws once the map has its size, so the names are there from the first frame
/// rather than after the first touch (WHE-294).
struct SpotWindTags: View {
    let proxy: MapProxy
    let spot: Spot
    let modelArrows: [MapWind.ModelArrow]?
    var camera: MapCamera? = nil
    @State private var laidOut = 0

    var body: some View {
        let tip = CLLocationCoordinate2D(latitude: spot.latitude, longitude: spot.longitude)
        GeometryReader { geo in
            ForEach(Array(SpotWindOverlay.tags(spot: spot, modelArrows: modelArrows).enumerated()), id: \.offset) { _, t in
                if let tail = proxy.convert(CLLocationCoordinate2D(latitude: t.tail.latitude, longitude: t.tail.longitude), to: .local),
                   let head = proxy.convert(tip, to: .local) {
                    SpotWindOverlay.tag(t.label, t.color)
                        .position(Self.inside(Self.beyond(tail, from: head, label: t.label), geo.size, label: t.label))
                }
            }
        }
        .id(laidOut)
        .allowsHitTesting(false)
        .task {
            for _ in 0..<4 {
                try? await Task.sleep(for: .milliseconds(200))
                laidOut += 1
            }
        }
    }

    /// Just past the tail, along the arrow, so the name never sits on the shaft: the gap grows
    /// with the tag's half width or height, whichever the arrow points through.
    static func beyond(_ tail: CGPoint, from tip: CGPoint, label: String) -> CGPoint {
        let dx = tail.x - tip.x, dy = tail.y - tip.y, n = max(1, (dx * dx + dy * dy).squareRoot())
        let ux = dx / n, uy = dy / n
        let d = 4 + abs(ux) * halfWidth(label) + abs(uy) * 10
        return CGPoint(x: tail.x + ux * d, y: tail.y + uy * d)
    }

    /// Keeps the whole tag on the map, clear of the Apple Maps logo and Legal link at the bottom.
    static func inside(_ p: CGPoint, _ size: CGSize, label: String) -> CGPoint {
        let hw = halfWidth(label) + 6, top: CGFloat = 16, bottom = size.height - 40
        return CGPoint(x: min(max(p.x, hw), max(hw, size.width - hw)), y: min(max(p.y, top), max(top, bottom)))
    }

    /// The tag's rough half width: caption2 letters plus the dot and padding.
    static func halfWidth(_ label: String) -> CGFloat { CGFloat(label.count) * 3.3 + 13 }
}

/// Full-screen spot map: pan, zoom, map / satellite, and an hour slider over the session
/// that turns the arrow.
struct SpotMapScreen: View {
    let rec: SpotRecommendation
    /// The rider, for the wind wedges (WHE-301).
    let profile: RiderProfile
    @Environment(\.dismiss) private var dismiss
    @State private var index: Double
    @State private var satellite = true
    @State private var position: MapCameraPosition
    /// Follows the camera as the rider pans and zooms, so the tags move with the arrows.
    @State private var camera: MapCamera?

    init(rec: SpotRecommendation, profile: RiderProfile) {
        self.rec = rec
        self.profile = profile
        let first = MapWind.highlightedHours(rec).first?.wind.localTime
        _index = State(initialValue: Double(rec.hours.firstIndex { $0.wind.localTime == first } ?? 0))
        _position = State(initialValue: .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: rec.spot.latitude, longitude: rec.spot.longitude),
            latitudinalMeters: 4000, longitudinalMeters: 4000)))
    }

    private var hour: HourScore? {
        rec.hours.indices.contains(Int(index)) ? rec.hours[Int(index)] : nil
    }

    private func models(_ h: HourScore) -> [MapWind.ModelArrow]? {
        MapWind.modelArrows([h], spot: rec.spot, side: h.side, onlyWhenApart: false)
    }

    var body: some View {
        MapReader { proxy in
            Map(position: $position) {
                Marker(rec.spot.name, systemImage: "wind",
                       coordinate: CLLocationCoordinate2D(latitude: rec.spot.latitude, longitude: rec.spot.longitude))
                    .tint(ScoreStyle.color(rec.finalScore))
                if let h = hour, let wind = MapWind.summary([h]) {
                    SpotWindOverlay(spot: rec.spot, wind: wind, modelArrows: models(h),
                                    scorer: Scorer(profile: profile, intensity: nil), shaftWidthM: 70)
                }
            }
            .onMapCameraChange(frequency: .continuous) { camera = $0.camera }
            .overlay {
                if let h = hour {
                    SpotWindTags(proxy: proxy, spot: rec.spot, modelArrows: models(h), camera: camera)
                }
            }
        }
        .mapStyle(satellite ? .hybrid(elevation: .realistic) : .standard(elevation: .realistic))
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .safeAreaInset(edge: .top) {
          VStack(alignment: .trailing, spacing: 8) {
            HStack {
                Picker("Map style", selection: $satellite) {
                    Text("Map").tag(false)
                    Text("Satellite").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 220)
                .padding(3)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .accessibilityIdentifier("spotMapStyle")
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .frame(width: 36, height: 36)
                        .background(.regularMaterial, in: Circle())
                }
                .accessibilityLabel("Close")
                .accessibilityIdentifier("spotMapClose")
            }
            // Top right, apart from the hour's figures (Ben, 9 Dec).
            MapRingLegend()
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityIdentifier("spotMapRingLegend")
          }
            .padding(.horizontal)
            .padding(.top, 4)
        }
        .safeAreaInset(edge: .bottom) { hourPanel }
    }

    @ViewBuilder private var hourPanel: some View {
        if let h = hour, let wind = MapWind.summary([h]) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Text(String(format: "%02d:00", h.wind.hour))
                        .font(.title3.weight(.bold))
                        .monospacedDigit()
                    WindArrow(directionDeg: h.shownDirectionDeg)
                        .foregroundStyle(WindStyle.color(h.wind.speedKn))
                    Text("\(Int(h.wind.speedKn.rounded())) kn · gusts \(Int(h.wind.gustKn.rounded()))", comment: "Hourly wind")
                        .font(.headline)
                        .monospacedDigit()
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("spotMapHour")
                if let a = wind.relativeAngle {
                    Label {
                        Text(Vocab.angle(a).prefix(1).localizedUppercase + Vocab.angle(a).dropFirst())
                    } icon: {
                        Image(systemName: "circle.fill").foregroundStyle(ShoreAngleStyle.color(a))
                    }
                    .font(.subheadline.weight(.semibold))
                }
                if SpotWindOverlay.splits(models(h)) {
                    Text("Models disagree: one arrow per model", comment: "Spot map: the weather models blow different ways, so each gets its own arrow (WHE-243)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("spotMapModelFan")
                }
                if rec.hours.count > 1 {
                    Slider(value: $index, in: 0...Double(rec.hours.count - 1), step: 1) {
                        Text("Hour")
                    } minimumValueLabel: {
                        Text(verbatim: "\(rec.hours.first!.wind.hour)h").font(.caption).monospacedDigit()
                    } maximumValueLabel: {
                        Text(verbatim: "\(rec.hours.last!.wind.hour)h").font(.caption).monospacedDigit()
                    }
                    .accessibilityValue(String(format: "%02d:00", h.wind.hour))
                    .accessibilityIdentifier("spotMapHourSlider")
                }
            }
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

/// What the ring round the arrows' tails means (Ben, 9 Dec): the ring is
/// read where the wind comes from, green where the spot works, orange side-offshore, none offshore.
private struct MapRingLegend: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Ring: where the wind comes from", comment: "Spot map legend title: the coloured ring round the wind arrows")
                .foregroundStyle(.secondary)
            // One row, or stacked at large text sizes.
            ViewThatFits {
                HStack(spacing: 12) { works; sideOff }
                VStack(alignment: .leading, spacing: 3) { works; sideOff }
            }
            Text("No ring: offshore, don't go", comment: "Spot map legend: no ring means offshore wind")
                .foregroundStyle(.secondary)
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
    }

    private var works: some View {
        swatch(ShoreAngleStyle.good, Text("Works here", comment: "Spot map legend: green ring, winds the spot works in"))
    }
    private var sideOff: some View {
        swatch(.orange, Text("Side-offshore", comment: "Spot map legend: orange ring, side-offshore winds"))
    }

    private func swatch(_ color: Color, _ label: Text) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            label
        }
    }
}
