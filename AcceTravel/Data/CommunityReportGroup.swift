//
//  CommunityReportGroup.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.

//  Groups active community reports belonging to the
//  same issue category.
//
//  This keeps the Place Detail screen readable when
//  many users report similar accessibility problems.
//
//  The group also combines confirmation information
//  from all reports in the same category.
//

import Foundation


// MARK: - Community Report Group

struct CommunityReportGroup:
    Identifiable {

    // MARK: Group Information

    // The issue category shared by all reports
    // contained in this group.
    //
    // Examples:
    //
    // Lift problem
    // Ramp blocked
    // Safety concern
    let category:
        ReportCategory


    // All active reports belonging to this category.
    //
    // Reports are stored newest first.
    let reports:
        [CommunityReport]


    // MARK: Identifier

    // Only one group for each category appears on
    // a particular Place Detail screen.
    //
    // The category name can therefore safely be
    // used as the SwiftUI identifier.
    var id: String {

        category.rawValue
    }


    // MARK: Report Count

    // Number of individual active reports currently
    // contained in this group.
    var reportCount: Int {

        reports.count
    }


    // MARK: Latest Report

    // The most recently-submitted report in
    // this category.
    //
    // Reports are sorted newest first, so the
    // first report is always the latest one.
    var latestReport:
        CommunityReport? {

        reports.first
    }


    // MARK: Latest Report Date

    // Date of the newest report.
    //
    // Used to display information such as:
    //
    // "Latest report 5 minutes ago"
    var latestReportDate:
        Date? {

        latestReport?
            .createdAt
    }


    // MARK: Community Report Count

    // Number of reports submitted by ordinary
    // community users.
    var communityReportCount: Int {

        reports.filter {
            report in

            report.verification ==
                .community
        }
        .count
    }


    // MARK: Verified Report Count

    // Number of reports submitted by verified staff.
    //
    // This will become useful when the verified
    // organisation reporting feature is added.
    var verifiedReportCount: Int {

        reports.filter {
            report in

            report.verification ==
                .verifiedStaff
        }
        .count
    }


    // MARK: Confirmation Count

    // Total number of additional confirmations
    // attached to every report in this category.
    //
    // Example:
    //
    // Report A = 2 confirmations
    // Report B = 3 confirmations
    //
    // Group total = 5 confirmations
    var confirmationCount: Int {

        reports.reduce(
            0
        ) {
            total,
            report in

            total +
                report.confirmationTotal
        }
    }


    // MARK: People Experiencing Count

    // Approximate total represented by:
    //
    // original reports
    // +
    // additional confirmations.
    //
    // For example:
    //
    // 2 reports
    // 3 confirmations
    //
    // = 5 report/confirmation interactions.
    //
    // This value should not be treated as a guaranteed
    // unique-person count across the whole category,
    // because one user could potentially interact with
    // more than one report in the category.
    var peopleExperiencingCount: Int {

        reportCount +
            confirmationCount
    }


    // MARK: Has Confirmations

    // Convenience value used by SwiftUI when deciding
    // whether confirmation information should appear.
    var hasConfirmations: Bool {

        confirmationCount > 0
    }


    // MARK: Has Verified Reports

    // Convenience value used when displaying
    // verified staff information.
    var hasVerifiedReports: Bool {

        verifiedReportCount > 0
    }


    // MARK: Initialiser

    init(
        category: ReportCategory,
        reports: [CommunityReport]
    ) {

        self.category =
            category


        // Always keep reports ordered from newest
        // to oldest.
        self.reports =
            reports.sorted {
                first,
                second in

                first.createdAt >
                    second.createdAt
            }
    }
}
