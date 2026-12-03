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
        case ..<100: return Color(red: 0.25, green: 0.85, blue: 0.45)
        case ..<130: return .orange
        default: return .red
        }
    }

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
    /// Arrow length on the ground; sized for the spot page's 4 km map.
    var lengthM: Double = 1100

    private var at: Coordinate { Coordinate(latitude: spot.latitude, longitude: spot.longitude) }
    private func cl(_ c: [Coordinate]) -> [CLLocationCoordinate2D] {
        c.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    var body: some MapContent {
        // The open water as a soft white glow fanning out from the launch (WHE-267, WHE-295):
        // three nested wedges with no outline, so it fades out towards the open sea and the
        // beach edge never reads as a hard line longer than the spot. Under the arrows.
        // Sized to the beach when its length is known (WHE-295).
        if let side = MapWind.waterSide(spot, side: wind.side) {
            let radius = MapWind.glowRadius(spot, sectorDeg: side.waterSectorDeg, fallbackM: lengthM * 0.7)
            ForEach(Self.glowBands, id: \.self) { share in
                MapPolygon(coordinates: cl(MapWind.waterWedge(at: at, seaFacingDeg: side.seaFacingDeg,
                                                              sectorDeg: side.waterSectorDeg,
                                                              radiusM: radius * share)))
                    .foregroundStyle(Color.white.opacity(0.16))
            }
        }
        if let models = modelArrows {
            ForEach(Array(MapWind.group(models).enumerated()), id: \.offset) { _, g in
                arrow(from: Self.direction(g), color: ShoreAngleStyle.color(Self.worstAngle(g)), width: 5)
            }
        } else {
            arrow(from: wind.directionDeg, color: ShoreAngleStyle.color(wind.relativeAngle), width: 6)
        }
        // Tags are drawn over the map by `SpotWindTags`: map annotations showed only some of
        // the time (WHE-268).
    }

    /// The tag at each arrow's tail, one format everywhere (WHE-268): "GFS 10 kn" per model,
    /// "ECMWF 14 kn · GFS 13 kn" for models sharing an arrow, "14 kn" when there's no model split.
    static func tags(spot: Spot, wind: MapWind.Summary, modelArrows: [MapWind.ModelArrow]?, lengthM: Double = 1100)
        -> [(at: Coordinate, label: String, color: Color)] {
        let at = Coordinate(latitude: spot.latitude, longitude: spot.longitude)
        func tail(_ deg: Double) -> Coordinate { MapWind.arrow(at: at, fromDeg: deg, lengthM: lengthM).shaft[0] }
        if let models = modelArrows {
            // Models within 20° share one arrow and one tag: "ECMWF 14 · GFS 13".
            return MapWind.group(models).map { g in
                (tail(direction(g)),
                 g.map { "\(ModelWindsDetail.shortName($0.model)) \(knots($0.speedKn))" }.joined(separator: " · "),
                 ShoreAngleStyle.color(worstAngle(g)))
            }
        }
        return [(tail(wind.directionDeg), knots(wind.speedKn), ShoreAngleStyle.color(wind.relativeAngle))]
    }

    /// Radii of the water glow's bands as a share of its radius (`MapWind.glowRadius`): overlapping, they stack
    /// to about 40 % opacity near the launch and 16 % at the rim (WHE-295).
    static let glowBands: [Double] = [1, 0.66, 0.33]

    static func knots(_ kn: Double) -> String {
        String(localized: "\(Int(kn.rounded())) kn", comment: "Wind speed at the tail of the map's wind arrow")
    }

    /// True when the models are more than 20° apart, so the map draws more than one arrow:
    /// the "Models disagree" note follows the arrows, not a separate threshold (WHE-268).
    static func splits(_ modelArrows: [MapWind.ModelArrow]?) -> Bool {
        (modelArrows.map { MapWind.group($0).count } ?? 0) > 1
    }

    static func direction(_ g: [MapWind.ModelArrow]) -> Double { Geo.circularStats(g.map(\.directionDeg)).mean }
    static func worstAngle(_ g: [MapWind.ModelArrow]) -> Double? { g.compactMap(\.relativeAngle).max() }

    static func tag(_ label: String, _ color: Color) -> some View {
        Text(verbatim: label)
            .font(.caption.weight(.bold))
            .monospacedDigit()
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color, in: Capsule())
            .foregroundStyle(.black)
    }

    /// An arrow whose tip is on the launch and tail upwind, outlined, with a label at the tail.
    @MapContentBuilder
    private func arrow(from deg: Double, color: Color, width: CGFloat) -> some MapContent {
        let arrow = MapWind.arrow(at: at, fromDeg: deg, lengthM: lengthM)
        let outline = StrokeStyle(lineWidth: width + 4, lineCap: .round, lineJoin: .round)
        let stroke = StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
        MapPolyline(coordinates: cl(arrow.shaft)).stroke(.black.opacity(0.45), style: outline)
        MapPolyline(coordinates: cl(arrow.head)).stroke(.black.opacity(0.45), style: outline)
        MapPolyline(coordinates: cl(arrow.shaft)).stroke(color, style: stroke)
        MapPolyline(coordinates: cl(arrow.head)).stroke(color, style: stroke)
    }
}

/// The arrows' tags drawn over a map at each arrow's tail, through the map's `MapProxy`.
/// Map annotations were dropped on the still preview and only sometimes shown full screen
/// (WHE-268), so both maps use this. `camera` is passed only to redraw when the map moves.
struct SpotWindTags: View {
    let proxy: MapProxy
    let spot: Spot
    let wind: MapWind.Summary
    let modelArrows: [MapWind.ModelArrow]?
    var camera: MapCamera? = nil

    var body: some View {
        ForEach(Array(SpotWindOverlay.tags(spot: spot, wind: wind, modelArrows: modelArrows).enumerated()), id: \.offset) { _, t in
            if let p = proxy.convert(CLLocationCoordinate2D(latitude: t.at.latitude, longitude: t.at.longitude), to: .local) {
                SpotWindOverlay.tag(t.label, t.color).position(p)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Full-screen spot map: pan, zoom, map / satellite, and an hour slider over the session
/// that turns the arrow.
struct SpotMapScreen: View {
    let rec: SpotRecommendation
    @Environment(\.dismiss) private var dismiss
    @State private var index: Double
    @State private var satellite = true
    @State private var position: MapCameraPosition
    /// Follows the camera as the rider pans and zooms, so the tags move with the arrows.
    @State private var camera: MapCamera?

    init(rec: SpotRecommendation) {
        self.rec = rec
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
                    SpotWindOverlay(spot: rec.spot, wind: wind, modelArrows: models(h))
                }
            }
            .onMapCameraChange(frequency: .continuous) { camera = $0.camera }
            .overlay {
                if let h = hour, let wind = MapWind.summary([h]) {
                    SpotWindTags(proxy: proxy, spot: rec.spot, wind: wind, modelArrows: models(h), camera: camera)
                }
            }
        }
        .mapStyle(satellite ? .hybrid(elevation: .realistic) : .standard(elevation: .realistic))
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .safeAreaInset(edge: .top) {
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
