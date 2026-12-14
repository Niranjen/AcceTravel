//
//  PlaceSearchResult.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//  Represents a temporary search result returned by MapKit.
//

import Foundation
import CoreLocation


// MARK: - Place Search Result

struct PlaceSearchResult: Identifiable {

    // Unique identifier used by SwiftUI.
    let id: String

    // User-readable location information.
    let name: String
    let address: String

    // Raw coordinate values.
    let latitude: Double
    let longitude: Double


    // Converts the values into Apple's coordinate type.
    var coordinate: CLLocationCoordinate2D {

        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }
}
