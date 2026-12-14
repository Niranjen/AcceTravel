//
//  AccessibilityService.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//
//  Retrieves accessibility information through
//  Firebase Cloud Functions.
//
//  Three independent sources are used:
//
//  1. Google Places API (New)
//  2. Transport Victoria GTFS Schedule
//  3. OpenStreetMap through the Overpass API
//
//  Each service may provide different accessibility
//  information.
//
//  A failure from one source does not prevent the
//  application from using information returned by
//  the other available sources.
//

import Foundation
import FirebaseFunctions


// MARK: - Accessibility Service

final class AccessibilityService {

    // MARK: - Firebase Functions

    /// All Firebase functions used by the application
    /// are deployed in the Melbourne region.
    private let functions =
        Functions.functions(
            region:
                "australia-southeast2"
        )


    // MARK: - Request Accessibility Information

    /// Retrieves and combines accessibility information
    /// from all configured sources.
    ///
    /// The requests are started concurrently so a slow
    /// OpenStreetMap response does not unnecessarily
    /// delay Google Places or Transport Victoria data.
    func getAccessibilityInformation(
        placeName: String,
        address: String,
        latitude: Double,
        longitude: Double
    ) async throws -> AccessibilitySnapshot {

        // MARK: Start Source Requests

        async let openStreetMapRequest =
            requestOpenStreetMapInformation(
                latitude:
                    latitude,
                longitude:
                    longitude
            )

        async let googlePlacesRequest =
            requestGooglePlacesInformation(
                placeName:
                    placeName,
                address:
                    address,
                latitude:
                    latitude,
                longitude:
                    longitude
            )

        async let ptvStationRequest =
            requestPTVStationInformation(
                placeName:
                    placeName,
                latitude:
                    latitude,
                longitude:
                    longitude
            )


        let (
            openStreetMapResult,
            googlePlacesResult,
            ptvStationResult
        ) = await (
            openStreetMapRequest,
            googlePlacesRequest,
            ptvStationRequest
        )


        // MARK: - Read Source Results

        var openStreetMapData:
            [String: Any]?

        var googlePlacesData:
            [String: Any]?

        var ptvStationData:
            [String: Any]?


        switch openStreetMapResult {

        case .success(let data):

            openStreetMapData =
                data

        case .failure(let error):

            print(
                """
                OpenStreetMap accessibility request failed: \(error.localizedDescription)
                """
            )
        }


        switch googlePlacesResult {

        case .success(let data):

            googlePlacesData =
                data

        case .failure(let error):

            print(
                """
                Google Places accessibility request failed: \(error.localizedDescription)
                """
            )
        }


        switch ptvStationResult {

        case .success(let data):

            ptvStationData =
                data

        case .failure(let error):

            // This is expected when the selected place
            // is not a Metropolitan Train station.
            print(
                """
                PTV station accessibility request did not return station data: \(error.localizedDescription)
                """
            )
        }


        // At least one source must return information
        // before a snapshot can be created.
        guard
            openStreetMapData != nil ||
            googlePlacesData != nil ||
            ptvStationData != nil
        else {

            throw AccessibilityServiceError
                .allSourcesUnavailable
        }


        // MARK: - Google Places Values

        let accessibleEntrance =
            availability(
                googlePlacesData?[
                    "wheelchairAccessibleEntrance"
                ]
            )


        let accessibleParking =
            availability(
                googlePlacesData?[
                    "wheelchairAccessibleParking"
                ]
            )


        let googleAccessibleToilet =
            availability(
                googlePlacesData?[
                    "wheelchairAccessibleRestroom"
                ]
            )


        let accessibleSeating =
            availability(
                googlePlacesData?[
                    "wheelchairAccessibleSeating"
                ]
            )


        // MARK: - OpenStreetMap Values

        let openStreetMapWheelchairAccess =
            availability(
                openStreetMapData?[
                    "wheelchair"
                ]
            )


        let ramp =
            availability(
                openStreetMapData?[
                    "ramp"
                ]
            )


        let openStreetMapAccessibleToilet =
            availability(
                openStreetMapData?[
                    "accessibleToilet"
                ]
            )


        let tactilePaving =
            availability(
                openStreetMapData?[
                    "tactilePaving"
                ]
            )


        let seating =
            availability(
                openStreetMapData?[
                    "seating"
                ]
            )


        let lighting =
            availability(
                openStreetMapData?[
                    "lighting"
                ]
            )


        // MARK: - Transport Victoria Values

        let ptvWheelchairAccess =
            availability(
                ptvStationData?[
                    "wheelchairAccess"
                ]
            )


        let lift =
            availability(
                ptvStationData?[
                    "lift"
                ]
            )


        let stepFreeAccess =
            availability(
                ptvStationData?[
                    "stepFreeAccess"
                ]
            )


        // MARK: - Merge Shared Information

        // For Metropolitan Train stations, official
        // Transport Victoria information is preferred.
        //
        // OpenStreetMap is used only when PTV does not
        // contain a known wheelchair accessibility value.
        let wheelchairAccess =
            preferredAvailability(
                primary:
                    ptvWheelchairAccess,
                fallback:
                    openStreetMapWheelchairAccess
            )


        // Google Places provides structured accessible
        // restroom information.
        //
        // OpenStreetMap becomes the fallback when
        // Google's value is Unknown.
        let accessibleToilet =
            preferredAvailability(
                primary:
                    googleAccessibleToilet,
                fallback:
                    openStreetMapAccessibleToilet
            )


        // MARK: - OpenStreetMap Metadata

        let mappedElementCount =
            (
                openStreetMapData?[
                    "mappedElementCount"
                ] as? NSNumber
            )?
                .intValue
            ?? 0


        let openStreetMapLoaded =
            openStreetMapData != nil


        // MARK: - Google Places Metadata

        let googlePlacesLoaded =
            googlePlacesData != nil


        let googlePlaceID =
            nonEmptyString(
                googlePlacesData?[
                    "googlePlaceID"
                ]
            )


        let matchedPlaceName =
            nonEmptyString(
                googlePlacesData?[
                    "matchedPlaceName"
                ]
            )


        let matchedAddress =
            nonEmptyString(
                googlePlacesData?[
                    "matchedAddress"
                ]
            )


        // MARK: - Transport Victoria Metadata

        let ptvStationLoaded =
            ptvStationData != nil


        let ptvStationID =
            nonEmptyString(
                ptvStationData?[
                    "stationID"
                ]
            )


        // MARK: Alert Stop IDs

        // The updated Firebase backend may return the
        // complete identifiers intended specifically
        // for GTFS-Realtime alert matching using the
        // `alertStopIDs` field.
        //
        // Older versions of the backend returned
        // `stationStopIDs`.
        //
        // The older field is retained as a fallback so
        // the application remains tolerant if the server
        // response changes between deployments.
        let alertStopIDs =
            stringArray(
                ptvStationData?[
                    "alertStopIDs"
                ]
            )


        let legacyStationStopIDs =
            stringArray(
                ptvStationData?[
                    "stationStopIDs"
                ]
            )


        let ptvStationStopIDs =
            alertStopIDs.isEmpty
                ? legacyStationStopIDs
                : alertStopIDs


        // MARK: Station Route IDs

        // These route IDs identify train lines serving
        // the matched station.
        //
        // Realtime alerts frequently target a complete
        // route rather than every individual station.
        //
        // Retaining these IDs lets PlaceDetailView and
        // JourneyPlannerView determine that a route-wide
        // disruption also affects this station.
        let ptvStationRouteIDs =
            stringArray(
                ptvStationData?[
                    "routeIDs"
                ]
            )


        let ptvStationName =
            nonEmptyString(
                ptvStationData?[
                    "stationName"
                ]
            )


        let ptvMatchDistanceMeters =
            integerValue(
                ptvStationData?[
                    "matchDistanceMeters"
                ]
            )


        let ptvElevatorCount =
            integerValue(
                ptvStationData?[
                    "elevatorCount"
                ]
            )
            ?? 0


        // MARK: - Attribution

        let source =
            sourceDescription(
                googlePlacesLoaded:
                    googlePlacesLoaded,
                ptvStationLoaded:
                    ptvStationLoaded,
                openStreetMapLoaded:
                    openStreetMapLoaded
            )


        // MARK: - Return Combined Snapshot

        return AccessibilitySnapshot(
            accessibleEntrance:
                accessibleEntrance,

            wheelchairAccess:
                wheelchairAccess,

            ramp:
                ramp,

            lift:
                lift,

            stepFreeAccess:
                stepFreeAccess,

            accessibleToilet:
                accessibleToilet,

            accessibleParking:
                accessibleParking,

            accessibleSeating:
                accessibleSeating,

            seating:
                seating,

            tactilePaving:
                tactilePaving,

            lighting:
                lighting,

            mappedElementCount:
                mappedElementCount,

            openStreetMapLoaded:
                openStreetMapLoaded,

            googlePlacesLoaded:
                googlePlacesLoaded,

            googlePlaceID:
                googlePlaceID,

            matchedPlaceName:
                matchedPlaceName,

            matchedAddress:
                matchedAddress,

            ptvStationLoaded:
                ptvStationLoaded,

            ptvStationID:
                ptvStationID,

            ptvStationStopIDs:
                ptvStationStopIDs,

            ptvStationRouteIDs:
                ptvStationRouteIDs,

            ptvStationName:
                ptvStationName,

            ptvMatchDistanceMeters:
                ptvMatchDistanceMeters,

            ptvElevatorCount:
                ptvElevatorCount,

            source:
                source
        )
    }


    // MARK: - OpenStreetMap Request

    /// Requests mapped accessibility information from
    /// the Firebase OpenStreetMap function.
    private func requestOpenStreetMapInformation(
        latitude: Double,
        longitude: Double
    ) async
        -> Result<[String: Any], Error> {

        let requestData:
            [String: Any] = [

                "latitude":
                    latitude,

                "longitude":
                    longitude
            ]


        return await callFunction(
            named:
                "getAccessibilityInfo",
            data:
                requestData
        )
    }


    // MARK: - Google Places Request

    /// Requests structured accessibility information
    /// from Google Places through Firebase.
    private func requestGooglePlacesInformation(
        placeName: String,
        address: String,
        latitude: Double,
        longitude: Double
    ) async
        -> Result<[String: Any], Error> {

        let requestData:
            [String: Any] = [

                "placeName":
                    placeName,

                "address":
                    address,

                "latitude":
                    latitude,

                "longitude":
                    longitude
            ]


        return await callFunction(
            named:
                "getGoogleAccessibilityInfo",
            data:
                requestData
        )
    }


    // MARK: - Transport Victoria Station Request

    /// Requests official Metropolitan Train station
    /// accessibility and GTFS identifier information
    /// through Firebase.
    private func requestPTVStationInformation(
        placeName: String,
        latitude: Double,
        longitude: Double
    ) async
        -> Result<[String: Any], Error> {

        let requestData:
            [String: Any] = [

                "placeName":
                    placeName,

                "latitude":
                    latitude,

                "longitude":
                    longitude
            ]


        return await callFunction(
            named:
                "getPTVStationAccessibility",
            data:
                requestData
        )
    }


    // MARK: - Firebase Function Request

    /// Calls a Firebase callable function and converts
    /// its response into a Swift dictionary.
    ///
    /// Errors are returned as Result.failure so each
    /// accessibility source can fail independently.
    private func callFunction(
        named functionName: String,
        data: [String: Any]
    ) async
        -> Result<[String: Any], Error> {

        do {

            let result =
                try await functions
                    .httpsCallable(
                        functionName
                    )
                    .call(
                        data
                    )


            guard
                let responseData =
                    result.data
                        as? [String: Any]
            else {

                throw AccessibilityServiceError
                    .invalidResponse
            }


            return .success(
                responseData
            )

        } catch {

            return .failure(
                error
            )
        }
    }


    // MARK: - Convert Server Status

    /// Converts the backend's string representation
    /// into AccessibilityAvailability.
    private func availability(
        _ value: Any?
    ) -> AccessibilityAvailability {

        guard
            let rawValue =
                value as? String,

            let availability =
                AccessibilityAvailability(
                    rawValue:
                        rawValue
                )
        else {

            return .unknown
        }


        return availability
    }


    // MARK: - Prefer Known Status

    /// Uses the preferred source whenever it contains
    /// a known accessibility value.
    ///
    /// Unknown indicates that the preferred source did
    /// not contain sufficient information, allowing the
    /// fallback source to be used.
    private func preferredAvailability(
        primary: AccessibilityAvailability,
        fallback: AccessibilityAvailability
    ) -> AccessibilityAvailability {

        if primary.rawValue !=
            AccessibilityAvailability
                .unknown
                .rawValue {

            return primary
        }


        return fallback
    }


    // MARK: - Optional String Conversion

    /// Converts a Firebase value into a cleaned,
    /// non-empty String.
    private func nonEmptyString(
        _ value: Any?
    ) -> String? {

        guard
            let string =
                value as? String
        else {

            return nil
        }


        let cleaned =
            string.trimmingCharacters(
                in:
                    .whitespacesAndNewlines
            )


        guard !cleaned.isEmpty else {

            return nil
        }


        return cleaned
    }


    // MARK: - String Array Conversion

    /// Converts a Firebase array into a clean
    /// Swift String array.
    ///
    /// Firebase normally bridges [String] directly,
    /// but the [Any] fallback makes decoding more
    /// tolerant of Foundation/JSON bridging.
    private func stringArray(
        _ value: Any?
    ) -> [String] {

        if let strings =
            value as? [String] {

            return strings
                .map {
                    $0.trimmingCharacters(
                        in:
                            .whitespacesAndNewlines
                    )
                }
                .filter {
                    !$0.isEmpty
                }
        }


        guard
            let values =
                value as? [Any]
        else {

            return []
        }


        return values
            .compactMap {
                value in

                if let string =
                    value as? String {

                    let cleaned =
                        string.trimmingCharacters(
                            in:
                                .whitespacesAndNewlines
                        )

                    return cleaned.isEmpty
                        ? nil
                        : cleaned
                }


                return nil
            }
    }


    // MARK: - Integer Conversion

    /// Converts numeric Firebase values into Swift Int.
    ///
    /// Firebase commonly bridges JSON numbers as
    /// NSNumber, although accepting Int directly makes
    /// the decoder more tolerant.
    private func integerValue(
        _ value: Any?
    ) -> Int? {

        if let integer =
            value as? Int {

            return integer
        }


        if let number =
            value as? NSNumber {

            return number.intValue
        }


        if
            let string =
                value as? String,
            let integer =
                Int(string) {

            return integer
        }


        return nil
    }


    // MARK: - Data Source Description

    /// Builds attribution text using only sources that
    /// successfully returned information.
    private func sourceDescription(
        googlePlacesLoaded: Bool,
        ptvStationLoaded: Bool,
        openStreetMapLoaded: Bool
    ) -> String {

        var sources:
            [String] = []


        if googlePlacesLoaded {

            sources.append(
                "Google Places"
            )
        }


        if ptvStationLoaded {

            sources.append(
                "Transport Victoria GTFS Schedule"
            )
        }


        if openStreetMapLoaded {

            sources.append(
                "OpenStreetMap contributors"
            )
        }


        guard !sources.isEmpty else {

            return "No accessibility data source available"
        }


        return sources.joined(
            separator:
                " • "
        )
    }
}


// MARK: - Accessibility Service Errors

enum AccessibilityServiceError:
    LocalizedError {

    /// Firebase returned information that did not
    /// match the structure expected by the app.
    case invalidResponse


    /// Google Places, Transport Victoria and
    /// OpenStreetMap all failed.
    case allSourcesUnavailable


    var errorDescription:
        String? {

        switch self {

        case .invalidResponse:

            return """
            Accessibility information returned an invalid response.
            """


        case .allSourcesUnavailable:

            return """
            Accessibility information is temporarily unavailable from all configured sources.
            """
        }
    }
}
