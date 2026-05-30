//
//  MapItem+Helpers.swift
//  mosqueCompassFinder
//

import Contacts
import CoreLocation
import MapKit

extension MKMapItem {
    var resolvedCoordinate: CLLocationCoordinate2D {
        placemark.coordinate
    }

    var resolvedDisplayAddress: String {
        let placemark = placemark

        if let postalAddress = placemark.postalAddress {
            return CNPostalAddressFormatter.string(from: postalAddress, style: .mailingAddress)
                .replacingOccurrences(of: "\n", with: ", ")
        }

        var lines: [String] = []
        if let name, !name.isEmpty {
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
}
