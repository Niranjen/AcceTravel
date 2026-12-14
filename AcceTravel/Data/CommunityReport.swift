//
//  CommunityReport.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 08/11/2026.
//
//
//  Represents a community-submitted accessibility,
//  facilities, environmental, or safety report.
//
//  Reports can also be confirmed by other users who
//  are experiencing the same issue.
//

import Foundation
import FirebaseFirestore


// MARK: - Report Category

enum ReportCategory:
    String,
    CaseIterable,
    Codable,
    Identifiable {

    case lift =
        "Lift problem"

    case ramp =
        "Ramp blocked"

    case accessibleToilet =
        "Accessible toilet issue"

    case parking =
        "Accessible parking issue"

    case lighting =
        "Poor lighting"

    case safety =
        "Safety concern"

    case entrance =
        "Entrance access issue"

    case seating =
        "Seating issue"

    case noise =
        "Noise concern"

    case smoke =
        "Smoking or smoke concern"

    case other =
        "Other"


    // MARK: Identifier

    var id: String {

        rawValue
    }


    // MARK: Display Symbol

    // SF Symbol displayed beside this category
    // throughout the application.
    var systemImage: String {

        switch self {

        case .lift:

            return "arrow.up.arrow.down"


        case .ramp:

            return "figure.roll"


        case .accessibleToilet:

            return "toilet"


        case .parking:

            return "parkingsign"


        case .lighting:

            return "lightbulb"


        case .safety:

            return "exclamationmark.shield"


        case .entrance:

            return "door.left.hand.open"


        case .seating:

            return "chair"


        case .noise:

            return "speaker.wave.3"


        case .smoke:

            return "smoke"


        case .other:

            return "ellipsis.circle"
        }
    }
}


// MARK: - Report Verification

// Describes the source of a report.
//
// Ordinary users create community reports.
// A verified staff option is retained for the
// future organisation verification feature.
enum CommunityReportVerification:
    String,
    Codable {

    case community =
        "community"

    case verifiedStaff =
        "verified_staff"


    // MARK: Display Name

    var displayName: String {

        switch self {

        case .community:

            return "Community User"


        case .verifiedStaff:

            return "Verified Staff"
        }
    }


    // MARK: Verification Label

    var verificationLabel: String {

        switch self {

        case .community:

            return "Unverified Report"


        case .verifiedStaff:

            return "Verified Report"
        }
    }
}


// MARK: - Community Report

struct CommunityReport:
    Identifiable,
    Codable {

    // MARK: Firestore Identifier

    // Firestore automatically supplies the document ID
    // when the report is decoded.
    @DocumentID
    var id:
        String?


    // MARK: Place Information

    // Identifier used to associate reports with the
    // correct place in the application.
    let placeID:
        String


    // Human-readable place name.
    let placeName:
        String


    // Address shown to users.
    let placeAddress:
        String


    // Coordinates provide a physical reference for
    // the location even if its displayed name changes.
    let latitude:
        Double


    let longitude:
        Double


    // MARK: Report Information

    // Type of issue being reported.
    let category:
        ReportCategory


    // Description entered by the person who
    // originally submitted the report.
    let details:
        String


    // Date and time the original report was created.
    let createdAt:
        Date


    // True while the issue is considered active.
    //
    // Resolved reports remain stored in Firestore
    // but are not displayed as current problems.
    var isActive:
        Bool


    // MARK: Confirmation Information

    // Number of additional users who have confirmed
    // that they are also experiencing this problem.
    //
    // This is optional for backwards compatibility.
    // Reports created before confirmations were added
    // do not contain this Firestore field.
    var confirmationCount:
        Int?


    // MARK: Reporter Information

    // Firebase Authentication UID of the person who
    // originally submitted the report.
    //
    // This should not normally be displayed publicly.
    let reporterUserID:
        String


    // Name displayed to users.
    let reporterDisplayName:
        String


    // Determines whether the report was submitted by
    // an ordinary user or verified staff member.
    let verification:
        CommunityReportVerification


    // Organisation associated with a verified
    // staff report.
    let organisationName:
        String?


    // Staff role associated with a verified report.
    //
    // Examples:
    //
    // Facilities Staff
    // Maintenance Staff
    // Security Staff
    let staffRole:
        String?


    // MARK: Resolution Information

    // Date the report was marked as resolved.
    var resolvedAt:
        Date?


    // UID of the person who marked the report
    // as resolved.
    var resolvedByUserID:
        String?


    // MARK: - Initialiser

    init(
        id: String? = nil,
        placeID: String,
        placeName: String,
        placeAddress: String,
        latitude: Double,
        longitude: Double,
        category: ReportCategory,
        details: String,
        createdAt: Date = Date(),
        isActive: Bool = true,
        confirmationCount: Int = 0,
        reporterUserID: String,
        reporterDisplayName: String =
            "Community User",
        verification:
            CommunityReportVerification =
                .community,
        organisationName: String? = nil,
        staffRole: String? = nil,
        resolvedAt: Date? = nil,
        resolvedByUserID: String? = nil
    ) {

        self.id =
            id

        self.placeID =
            placeID

        self.placeName =
            placeName

        self.placeAddress =
            placeAddress

        self.latitude =
            latitude

        self.longitude =
            longitude

        self.category =
            category

        self.details =
            details

        self.createdAt =
            createdAt

        self.isActive =
            isActive

        self.confirmationCount =
            confirmationCount

        self.reporterUserID =
            reporterUserID

        self.reporterDisplayName =
            reporterDisplayName

        self.verification =
            verification

        self.organisationName =
            organisationName

        self.staffRole =
            staffRole

        self.resolvedAt =
            resolvedAt

        self.resolvedByUserID =
            resolvedByUserID
    }


    // MARK: - Confirmation Total

    // Existing Firestore reports may not contain
    // confirmationCount.
    //
    // Treat those reports as having zero confirmations.
    var confirmationTotal:
        Int {

        confirmationCount ?? 0
    }


    // MARK: - People Experiencing Issue

    // The original reporter is also experiencing
    // the problem.
    //
    // Therefore:
    //
    // 0 confirmations = 1 person experiencing it
    // 3 confirmations = 4 people experiencing it
    var peopleExperiencingCount:
        Int {

        1 + confirmationTotal
    }


    // MARK: - Display Reporter Name

    var displayReporterName:
        String {

        let cleanedName =
            reporterDisplayName
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )


        if !cleanedName.isEmpty {

            return cleanedName
        }


        return verification.displayName
    }


    // MARK: - Source Label

    var sourceLabel:
        String {

        switch verification {

        case .community:

            return "Community User"


        case .verifiedStaff:

            if let organisationName {

                let cleanedOrganisation =
                    organisationName
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )


                if !cleanedOrganisation.isEmpty {

                    return cleanedOrganisation
                }
            }


            return "Verified Organisation"
        }
    }


    // MARK: - Verification Label

    var verificationLabel:
        String {

        verification.verificationLabel
    }


    // MARK: - Status Label

    var statusLabel:
        String {

        if isActive {

            return "Active"
        }


        return "Resolved"
    }


    // MARK: - Cleaned Details

    // Prevent blank descriptions from producing
    // an empty row in the interface.
    var cleanedDetails:
        String {

        let cleaned =
            details
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )


        if cleaned.isEmpty {

            return """
            No additional details provided.
            """
        }


        return cleaned
    }


    // MARK: - Staff Information

    // Description displayed for a verified
    // organisation staff member.
    var staffDescription:
        String? {

        guard verification ==
                .verifiedStaff
        else {

            return nil
        }


        if let staffRole {

            let cleanedRole =
                staffRole
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )


            if !cleanedRole.isEmpty {

                return cleanedRole
            }
        }


        return "Verified Staff"
    }
}
