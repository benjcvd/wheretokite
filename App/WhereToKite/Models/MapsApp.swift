import Foundation
import MapKit
import UIKit

/// The navigation apps the Directions menu offers. The rider picks one on every tap;
/// nothing is stored and nothing is sent anywhere until they tap.
enum MapsApp: String, CaseIterable, Identifiable {
    case apple
    case google
    case waze

    var id: String { rawValue }

    var title: String {
        switch self {
        case .apple: String(localized: "Apple Maps")
        case .google: String(localized: "Google Maps")
        case .waze: String(localized: "Waze")
        }
    }

    /// One line under the name in the Directions sheet: what tapping does.
    var caption: String {
        switch self {
        case .apple: String(localized: "Built into your iPhone", comment: "Directions sheet: Apple Maps row")
        case .google, .waze: String(localized: "Opens the app, or its website", comment: "Directions sheet: Google Maps and Waze rows (universal links)")
        }
    }

    /// Plain SF Symbol tile for the row (not the brands' logos).
    var symbol: String {
        switch self {
        case .apple: "map.fill"
        case .google: "mappin.and.ellipse"
        case .waze: "car.fill"
        }
    }

    /// Google's public directions link, driving, to the spot's pin. iOS hands it to the
    /// Google Maps app when it's installed (universal link), Safari otherwise. No origin:
    /// Google starts from the rider's current position.
    static func googleDirectionsURL(latitude: Double, longitude: Double) -> URL {
        var c = URLComponents(string: "https://www.google.com/maps/dir/")!
        c.queryItems = [
            URLQueryItem(name: "api", value: "1"),
            URLQueryItem(name: "destination", value: String(format: "%.6f,%.6f", latitude, longitude)),
            URLQueryItem(name: "travelmode", value: "driving"),
        ]
        return c.url!
    }

    /// Waze's public deep link, navigating to the spot's pin. iOS hands it to the Waze app
    /// when it's installed (universal link), Safari otherwise (Waze's web page, which offers
    /// the app). No URL scheme to declare, no permission.
    static func wazeDirectionsURL(latitude: Double, longitude: Double) -> URL {
        var c = URLComponents(string: "https://waze.com/ul")!
        c.queryItems = [
            URLQueryItem(name: "ll", value: String(format: "%.6f,%.6f", latitude, longitude)),
            URLQueryItem(name: "navigate", value: "yes"),
        ]
        return c.url!
    }

    /// Opens driving directions to the spot in this app.
    @MainActor func open(name: String, latitude: Double, longitude: Double) {
        switch self {
        case .apple:
            let item: MKMapItem
            if #available(iOS 26, *) {
                item = MKMapItem(location: CLLocation(latitude: latitude, longitude: longitude), address: nil)
            } else {
                item = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude)))
            }
            item.name = name
            item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
        case .google:
            UIApplication.shared.open(Self.googleDirectionsURL(latitude: latitude, longitude: longitude))
        case .waze:
            UIApplication.shared.open(Self.wazeDirectionsURL(latitude: latitude, longitude: longitude))
        }
    }
}
