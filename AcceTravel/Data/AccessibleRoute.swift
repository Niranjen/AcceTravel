//
//  AccessibleRoute.swift
//  AcceTravel
//
//  Created by Niranjen Renjit

//  Represents an accessibility-aware route returned
//  by openrouteservice through Firebase.
//

import Foundation
import CoreLocation


// MARK: - Route Point

struct RoutePoint: Identifiable {

    let id = UUID()

    let latitude: Double
    let longitude: Double


    // Convert our values into a MapKit/Core Location coordinate.
    var coordinate: CLLocationCoordinate2D {

        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }
}


// MARK: - Accessible Route

struct AccessibleRoute {

    // ORS returns distance in metres.
    let distanceMetres: Double

    // ORS returns duration in seconds.
    let durationSeconds: Double

    // Points forming the route line.
    let points: [RoutePoint]

    // Data attribution.
    let attribution: String


    // MARK: - Distance Conversion

    // General formula:
    //
    // kilometres = metres / 1000
    var distanceKilometres: Double {

        distanceMetres / 1000.0
    }


    // MARK: - Time Conversion

    // General formula:
    //
    // minutes = seconds / 60
    var durationMinutes: Double {

        durationSeconds / 60.0
    }


    // MARK: - MapKit Coordinates

    var coordinates:
        [CLLocationCoordinate2D] {

        points.map {
            $0.coordinate
        }
    }
}
