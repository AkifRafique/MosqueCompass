//
//  MosqueCompassViewModel.swift
//  mosqueCompassFinder
//

import Contacts
import CoreLocation
import MapKit
import SwiftUI

@MainActor
final class MosqueCompassViewModel: NSObject, ObservableObject {
    @Published private(set) var distanceFeet: Int?
    @Published private(set) var deviceHeading: Double = 0
    @Published private(set) var relativeBearing: Double = 0
    @Published private(set) var relativeQiblaBearing: Double = 0
    @Published private(set) var hasQibla = false
    @Published private(set) var isReady = false
    @Published private(set) var mosqueAddress: String?

    private let locationManager = CLLocationManager()
    private var userLocation: CLLocation?
    private var mosqueCoordinate: CLLocationCoordinate2D?
    private var mosqueMapItem: MKMapItem?
    private var mosqueBearing: Double?
    private var qiblaBearing: Double?
    private var isSearching = false

    private static let kaabaCoordinate = CLLocationCoordinate2D(
        latitude: 21.422487,
        longitude: 39.826206
    )

    func openInAppleMaps() {
        mosqueMapItem?.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.headingFilter = 1
    }

    func start() {
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
    }

    private func updateDerivedValues() {
        guard let userLocation, let mosqueCoordinate else { return }

        let mosqueLocation = CLLocation(
            latitude: mosqueCoordinate.latitude,
            longitude: mosqueCoordinate.longitude
        )
        let meters = userLocation.distance(from: mosqueLocation)
        distanceFeet = Int((meters * 3.28084).rounded())

        let bearing = Self.bearing(
            from: userLocation.coordinate,
            to: mosqueCoordinate
        )
        mosqueBearing = bearing

        if let heading = currentDeviceHeading {
            applyRelativeBearings(deviceHeading: heading)
        }
    }

    private var currentDeviceHeading: Double? {
        if let heading = locationManager.heading?.trueHeading, heading >= 0 {
            return heading
        }
        if let heading = locationManager.heading?.magneticHeading {
            return heading
        }
        return nil
    }

    private func updateQiblaBearing() {
        guard let userLocation else {
            qiblaBearing = nil
            hasQibla = false
            return
        }

        qiblaBearing = Self.bearing(from: userLocation.coordinate, to: Self.kaabaCoordinate)
        hasQibla = true

        if let heading = currentDeviceHeading {
            relativeQiblaBearing = Self.normalizedDegrees(qiblaBearing! - heading)
        }
    }

    private func applyRelativeBearings(deviceHeading heading: Double) {
        deviceHeading = heading

        if let mosqueBearing {
            relativeBearing = Self.normalizedDegrees(mosqueBearing - heading)
        }

        if let qiblaBearing {
            relativeQiblaBearing = Self.normalizedDegrees(qiblaBearing - heading)
        }
    }

    private func findNearestMosqueIfNeeded() {
        guard let userLocation, !isSearching, mosqueCoordinate == nil else { return }
        isSearching = true

        Task {
            defer { isSearching = false }

            if let mapItem = await Self.searchNearestMosque(near: userLocation) {
                mosqueMapItem = mapItem
                mosqueCoordinate = mapItem.placemark.coordinate
                mosqueAddress = Self.formattedAddress(for: mapItem)
                updateDerivedValues()
                isReady = true
            }
        }
    }

    private static func searchNearestMosque(near location: CLLocation) async -> MKMapItem? {
        for query in ["mosque", "masjid"] {
            for radiusMeters: CLLocationDistance in [15_000, 40_000, 100_000] {
                if let mapItem = await search(
                    query: query,
                    near: location,
                    radiusMeters: radiusMeters
                ) {
                    return mapItem
                }
            }
        }
        return nil
    }

    private static func search(
        query: String,
        near location: CLLocation,
        radiusMeters: CLLocationDistance
    ) async -> MKMapItem? {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: radiusMeters,
            longitudinalMeters: radiusMeters
        )

        let response: MKLocalSearch.Response? = await withCheckedContinuation { continuation in
            MKLocalSearch(request: request).start { response, _ in
                continuation.resume(returning: response)
            }
        }

        guard let mapItems = response?.mapItems, !mapItems.isEmpty else { return nil }

        let nearest = mapItems.min { lhs, rhs in
            let lhsLocation = CLLocation(
                latitude: lhs.placemark.coordinate.latitude,
                longitude: lhs.placemark.coordinate.longitude
            )
            let rhsLocation = CLLocation(
                latitude: rhs.placemark.coordinate.latitude,
                longitude: rhs.placemark.coordinate.longitude
            )
            return location.distance(from: lhsLocation) < location.distance(from: rhsLocation)
        }

        return nearest
    }

    private static func formattedAddress(for mapItem: MKMapItem) -> String {
        let placemark = mapItem.placemark

        if let postalAddress = placemark.postalAddress {
            return CNPostalAddressFormatter.string(from: postalAddress, style: .mailingAddress)
                .replacingOccurrences(of: "\n", with: ", ")
        }

        var lines: [String] = []
        if let name = mapItem.name, !name.isEmpty {
            lines.append(name)
        }

        let street = [placemark.subThoroughfare, placemark.thoroughfare]
            .compactMap { $0 }
            .joined(separator: " ")
        if !street.isEmpty {
            lines.append(street)
        }

        let cityLine = [placemark.locality, placemark.administrativeArea, placemark.postalCode]
            .compactMap { $0 }
            .joined(separator: ", ")
        if !cityLine.isEmpty {
            lines.append(cityLine)
        }

        if let title = placemark.title, !title.isEmpty, lines.isEmpty {
            return title
        }

        return lines.joined(separator: ", ")
    }

    static func bearing(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> Double {
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let deltaLon = (to.longitude - from.longitude) * .pi / 180

        let y = sin(deltaLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)
        let radians = atan2(y, x)
        return normalizedDegrees(radians * 180 / .pi)
    }

    static func normalizedDegrees(_ degrees: Double) -> Double {
        var value = degrees.truncatingRemainder(dividingBy: 360)
        if value < 0 { value += 360 }
        return value
    }
}

extension MosqueCompassViewModel: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            if manager.authorizationStatus == .authorizedWhenInUse
                || manager.authorizationStatus == .authorizedAlways {
                manager.startUpdatingLocation()
                manager.startUpdatingHeading()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            userLocation = location
            updateQiblaBearing()
            findNearestMosqueIfNeeded()
            updateDerivedValues()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        Task { @MainActor in
            let heading = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
            applyRelativeBearings(deviceHeading: heading)
        }
    }

    nonisolated func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }
}
