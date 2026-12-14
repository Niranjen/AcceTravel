//
//  AccessibilityAvailability.swift
//  AcceTravel
//
//  Created by Niranjen Renjit
//

import Foundation


// MARK: - Accessibility Availability

enum AccessibilityAvailability: String, Codable {

    // Feature is mapped/reported as available.
    case available

    // Feature exists but may have limitations.
    case limited

    // Feature is explicitly mapped/reported as unavailable.
    case unavailable

    // There is not enough information to determine its status.
    //
    // IMPORTANT:
    // Missing information must NOT be interpreted as unavailable.
    case unknown


    // MARK: - Display Text

    var displayText: String {

        switch self {

        case .available:
            return "Available"

        case .limited:
            return "Limited"

        case .unavailable:
            return "Unavailable"

        case .unknown:
            return "Unknown"
        }
    }


    // MARK: - SF Symbol

    var symbolName: String {

        switch self {

        case .available:
            return "checkmark.circle"

        case .limited:
            return "exclamationmark.circle"

        case .unavailable:
            return "xmark.circle"

        case .unknown:
            return "questionmark.circle"
        }
    }
}

