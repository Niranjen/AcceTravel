//
//  TransportAlert.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//
//  Represents an official Transport Victoria
//  GTFS-Realtime service alert.
//
//  Alerts can affect individual stops, complete routes,
//  or multiple railway stations.
//
//  The Firebase backend also converts GTFS stop and route
//  identifiers into affected station identifiers so the
//  application can match alerts more accurately.
//

import Foundation


// MARK: - Transport Alert Active Period

/// Represents a period during which a Transport Victoria
/// GTFS-Realtime alert is active.
struct TransportAlertActivePeriod: Hashable {

    // GTFS-Realtime timestamps are returned from
    // Firebase as Unix timestamp strings.
    let start: String?

    let end: String?
}


// MARK: - Transport Alert

struct TransportAlert: Identifiable, Hashable {

    // MARK: - Basic Alert Information

    /// Unique GTFS-Realtime entity identifier.
    let id: String

    /// Official heading supplied by Transport Victoria.
    let title: String

    /// Detailed description of the disruption or notice.
    let description: String

    /// GTFS-Realtime effect describing what the alert
    /// is expected to cause.
    ///
    /// Examples may include:
    ///
    /// - ACCESSIBILITY_ISSUE
    /// - NO_SERVICE
    /// - SIGNIFICANT_DELAYS
    /// - STOP_MOVED
    /// - OTHER_EFFECT
    let effect: String

    /// GTFS-Realtime cause when Transport Victoria
    /// supplies one.
    let cause: String


    // MARK: - GTFS Identifiers

    /// Raw GTFS stop identifiers explicitly included
    /// in the realtime alert.
    let stopIDs: [String]

    /// Raw GTFS route identifiers included in the alert.
    ///
    /// Route-level alerts are important because a major
    /// delay may apply to an entire train line without
    /// explicitly listing every station.
    let routeIDs: [String]

    /// Direction identifiers affected by the alert when
    /// Transport Victoria supplies them.
    let directionIDs: [Int]


    // MARK: - Derived Station Matching

    /// Railway station identifiers calculated by the
    /// Firebase backend from the alert's stop and route IDs.
    ///
    /// This allows an alert affecting an entire route to
    /// be associated with each station served by that route.
    let affectedStationIDs: [String]

    /// Human-readable names of the stations represented
    /// by `affectedStationIDs`.
    let affectedStationNames: [String]


    // MARK: - Alert Timing

    /// Periods during which this alert is active.
    let activePeriods: [TransportAlertActivePeriod]


    // MARK: - Additional Information

    /// Optional official Transport Victoria information URL.
    let informationURL: String?

    /// True when Transport Victoria explicitly identifies
    /// this alert as an accessibility issue.
    let isAccessibilityIssue: Bool

    /// Name of the original alert source.
    let source: String


    // MARK: - Display Title

    /// Provides a readable fallback if Transport Victoria
    /// does not provide an alert heading.
    var displayTitle: String {

        let cleanedTitle =
            title.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if !cleanedTitle.isEmpty {
            return cleanedTitle
        }

        if accessibilityRelated {
            return "Accessibility Issue"
        }

        return "Transport Alert"
    }


    // MARK: - Display Description

    /// Provides a fallback description when the realtime
    /// alert does not contain additional text.
    var displayDescription: String {

        let cleanedDescription =
            description.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        if !cleanedDescription.isEmpty {
            return cleanedDescription
        }

        return """
        Transport Victoria has reported a current service issue.
        """
    }


    // MARK: - Accessibility Status

    /// Indicates whether the alert is specifically related
    /// to accessibility.
    var accessibilityRelated: Bool {

        if isAccessibilityIssue {
            return true
        }

        return effect.uppercased() ==
            "ACCESSIBILITY_ISSUE"
    }


    // MARK: - Official Information URL

    /// Converts the optional URL string returned by
    /// Firebase into a URL that SwiftUI can open.
    var officialURL: URL? {

        guard let informationURL else {
            return nil
        }

        let cleanedURL =
            informationURL.trimmingCharacters(
                in: .whitespacesAndNewlines
            )

        guard !cleanedURL.isEmpty else {
            return nil
        }

        return URL(
            string: cleanedURL
        )
    }


    // MARK: - Station Matching

    /// Determines whether this alert affects a particular
    /// railway station.
    ///
    /// Matching is attempted in order from the most
    /// reliable identifier-based approach to the least
    /// reliable text-based fallback.
    ///
    /// The checks are:
    ///
    /// 1. Parent GTFS station ID
    /// 2. Any station stop/platform/entrance ID
    /// 3. Any route serving the station
    /// 4. Derived affected station name
    /// 5. Alert title or description text
    ///
    /// - Parameters:
    ///   - stationID: Parent GTFS station identifier.
    ///   - stationStopIDs: GTFS identifiers belonging
    ///     to the station.
    ///   - stationRouteIDs: Routes serving the station.
    ///   - stationName: Official station name.
    /// - Returns: True when this alert appears relevant
    ///   to the supplied station.
    func affectsStation(
        stationID: String?,
        stationStopIDs: [String],
        stationRouteIDs: [String],
        stationName: String?
    ) -> Bool {

        // MARK: Parent Station ID

        if let stationID {

            let cleanedStationID =
                stationID.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

            if
                !cleanedStationID.isEmpty,
                affectedStationIDs.contains(
                    cleanedStationID
                ) {

                return true
            }
        }


        // MARK: Stop ID Intersection

        // Check whether any stop/platform/entrance ID
        // associated with the selected station occurs
        // directly in this realtime alert.
        let selectedStopIDs =
            Set(
                stationStopIDs
            )

        let alertStopIDs =
            Set(
                stopIDs
            )

        if !selectedStopIDs.isDisjoint(
            with: alertStopIDs
        ) {
            return true
        }


        // MARK: Route ID Intersection

        // Route-level alerts may describe an entire line
        // without individually listing each station.
        let selectedRouteIDs =
            Set(
                stationRouteIDs
            )

        let alertRouteIDs =
            Set(
                routeIDs
            )

        if !selectedRouteIDs.isDisjoint(
            with: alertRouteIDs
        ) {
            return true
        }


        // MARK: Derived Station Name

        if let stationName {

            let normalisedStationName =
                normalisedPlaceName(
                    stationName
                )

            if !normalisedStationName.isEmpty {

                let derivedNameMatch =
                    affectedStationNames.contains {
                        affectedStationName in

                        normalisedPlaceName(
                            affectedStationName
                        ) ==
                        normalisedStationName
                    }

                if derivedNameMatch {
                    return true
                }
            }
        }


        // MARK: Alert Text Fallback

        // Text matching is retained as a fallback for
        // alerts that do not contain usable GTFS selectors.
        //
        // Identifier matching above should normally be
        // preferred.
        if let stationName {

            let searchName =
                normalisedPlaceName(
                    stationName
                )

            guard !searchName.isEmpty else {
                return false
            }

            let alertText =
                normalisedPlaceName(
                    title +
                    " " +
                    description
                )

            if alertText.contains(
                searchName
            ) {
                return true
            }
        }


        return false
    }


    // MARK: - Normalise Place Name

    /// Normalises railway station names so names such as:
    ///
    /// `Footscray Station`
    ///
    /// and:
    ///
    /// `Footscray Railway Station`
    ///
    /// can be compared more reliably.
    private func normalisedPlaceName(
        _ value: String
    ) -> String {

        value
            .lowercased()
            .replacingOccurrences(
                of: "railway",
                with: ""
            )
            .replacingOccurrences(
                of: "station",
                with: ""
            )
            .components(
                separatedBy:
                    CharacterSet
                        .alphanumerics
                        .inverted
            )
            .filter {
                !$0.isEmpty
            }
            .joined(
                separator: " "
            )
            .trimmingCharacters(
                in: .whitespacesAndNewlines
            )
    }
}
