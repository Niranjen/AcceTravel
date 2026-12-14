//
//  AccessibilitySnapshot.swift
//  AcceTravel
//
//  Created by Niranjen Renjit
//
//
//
//  Accessibility information may come from:
//
//  1. Google Places API (New)
//  2. Transport Victoria GTFS Schedule
//  3. OpenStreetMap through the Overpass API
//
//  Each source provides different information.
//  Missing information remains Unknown rather than
//  automatically being treated as unavailable.
//

import Foundation


// MARK: - Accessibility Snapshot

struct AccessibilitySnapshot {

    // MARK: - Mobility

    /// Wheelchair-accessible entrance information.
    ///
    /// Google Places currently provides this value.
    let accessibleEntrance:
        AccessibilityAvailability


    /// General wheelchair accessibility.
    ///
    /// For Metropolitan Train stations, official
    /// Transport Victoria GTFS Schedule information
    /// is preferred.
    ///
    /// OpenStreetMap is used as a fallback when
    /// Transport Victoria does not provide a known value.
    let wheelchairAccess:
        AccessibilityAvailability


    /// Ramp information obtained from nearby
    /// OpenStreetMap accessibility tags.
    let ramp:
        AccessibilityAvailability


    /// Lift accessibility obtained from Transport
    /// Victoria GTFS pathway information.
    ///
    /// A lift is marked Available when elevator
    /// pathways are represented for the station.
    let lift:
        AccessibilityAvailability


    /// Step-free accessibility for Metropolitan
    /// Train stations.
    ///
    /// This currently uses official Transport Victoria
    /// wheelchair/platform accessibility information.
    let stepFreeAccess:
        AccessibilityAvailability


    // MARK: - Facilities

    /// Accessible toilet information.
    ///
    /// Google Places is preferred. OpenStreetMap is
    /// used as a fallback when Google's value is Unknown.
    let accessibleToilet:
        AccessibilityAvailability


    /// Wheelchair-accessible parking information
    /// supplied by Google Places.
    let accessibleParking:
        AccessibilityAvailability


    /// Wheelchair-accessible seating information
    /// supplied by Google Places.
    let accessibleSeating:
        AccessibilityAvailability


    /// General seating information obtained from
    /// nearby OpenStreetMap data.
    let seating:
        AccessibilityAvailability


    // MARK: - Sensory Accessibility

    /// Tactile paving information obtained from
    /// nearby OpenStreetMap data.
    let tactilePaving:
        AccessibilityAvailability


    // MARK: - Safety and Environment

    /// Mapped lighting information obtained from
    /// OpenStreetMap.
    let lighting:
        AccessibilityAvailability


    // MARK: - OpenStreetMap Metadata

    /// Number of nearby OpenStreetMap elements used
    /// when creating the mapped accessibility result.
    let mappedElementCount:
        Int


    /// Indicates whether OpenStreetMap successfully
    /// returned accessibility information.
    let openStreetMapLoaded:
        Bool


    // MARK: - Google Places Metadata

    /// Indicates whether Google Places successfully
    /// returned structured accessibility information.
    let googlePlacesLoaded:
        Bool


    /// Google Place ID for the location matched to
    /// the place originally selected through MapKit.
    let googlePlaceID:
        String?


    /// Name of the place matched by Google Places.
    let matchedPlaceName:
        String?


    /// Address returned by Google Places.
    let matchedAddress:
        String?


    // MARK: - Transport Victoria Metadata

    /// Indicates whether the selected location matched
    /// a Metropolitan Train station in the PTV
    /// GTFS Schedule.
    let ptvStationLoaded:
        Bool


    /// Parent GTFS station identifier for the matched
    /// Metropolitan Train station.
    ///
    /// Example:
    ///
    /// vic:rail:FSY
    let ptvStationID:
        String?


    /// GTFS stop identifiers that may represent the
    /// matched station in realtime Transport Victoria
    /// alerts.
    ///
    /// These can include:
    ///
    /// - parent station IDs
    /// - platform IDs
    /// - entrance IDs
    /// - pathway-related stop IDs
    /// - numeric stop IDs
    ///
    /// Keeping all relevant identifiers allows
    /// GTFS-Realtime alerts to be matched accurately
    /// even when an alert does not reference the
    /// parent station directly.
    let ptvStationStopIDs:
        [String]


    /// GTFS route identifiers for train services
    /// that serve the matched station.
    ///
    /// This is important because some Transport Victoria
    /// alerts affect an entire train line rather than
    /// listing every station individually.
    ///
    /// Example:
    ///
    /// aus:vic:vic-02-SUY:
    let ptvStationRouteIDs:
        [String]


    /// Official station name from the Transport
    /// Victoria GTFS Schedule.
    let ptvStationName:
        String?


    /// Approximate distance in metres between the
    /// MapKit-selected location and the PTV station
    /// selected by the Firebase backend.
    let ptvMatchDistanceMeters:
        Int?


    /// Number of elevator pathways represented in
    /// the station's GTFS pathway graph.
    let ptvElevatorCount:
        Int


    // MARK: - Attribution

    /// Human-readable description of the data sources
    /// that successfully contributed information.
    let source:
        String
}

