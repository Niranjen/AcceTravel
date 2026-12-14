//
//  SavedPlace.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//  Showes saved places


import Foundation
import SwiftData

// MARK: - Saved Place

// @Model allows SwiftData to persist instances
// of this class on the device.
@Model
final class SavedPlace {

    // MARK: - Properties

    // Unique identifier for the saved location.
    @Attribute(.unique)
    var id: UUID

    // Identifier obtained from an external location
    // service when one is available.
    //
    // This will later help match saved places with
    // external accessibility information.
    var externalPlaceID: String?

    // Human-readable place name.
    //
    // Example:
    // "Melbourne Central"
    var name: String

    // Human-readable address.
    var address: String

    // Geographic latitude.
    var latitude: Double

    // Geographic longitude.
    var longitude: Double

    // Records when the user saved the location.
    var dateSaved: Date

    // MARK: - Initialiser

    init(
        externalPlaceID: String? = nil,
        name: String,
        address: String,
        latitude: Double,
        longitude: Double,
        dateSaved: Date = Date()
    ) {

        self.id = UUID()

        self.externalPlaceID = externalPlaceID
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
        self.dateSaved = dateSaved
    }
}
