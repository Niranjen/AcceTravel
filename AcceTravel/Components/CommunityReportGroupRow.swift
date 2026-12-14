//
//  CommunityReportGroupRow.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//
//  Displays a compact summary of active community
//  reports belonging to the same issue category.
//
//  Reports are grouped so the Place Detail screen
//  does not become cluttered when several users
//  report similar accessibility problems.
//
//  The row also displays the number of additional
//  confirmations attached to reports in the group.
//

import SwiftUI


// MARK: - Community Report Group Row

struct CommunityReportGroupRow: View {

    // MARK: Report Group

    // Group of active reports belonging to the
    // same issue category.
    //
    // Examples:
    //
    // Lift problem
    // Ramp blocked
    // Safety concern
    let group:
        CommunityReportGroup


    var body: some View {

        HStack(
            alignment:
                .top,
            spacing:
                12
        ) {

            // MARK: Category Icon

            // Display the SF Symbol associated
            // with the report category.
            Image(
                systemName:
                    group.category
                        .systemImage
            )
            .font(
                .title3
            )
            .frame(
                width:
                    28
            )
            .accessibilityHidden(
                true
            )


            // MARK: Group Information

            VStack(
                alignment:
                    .leading,
                spacing:
                    5
            ) {

                // Display the report category.
                Text(
                    group.category.rawValue
                )
                .font(
                    .headline
                )


                // Show how many original reports
                // currently exist in this category.
                Text(
                    reportSummaryText
                )
                .font(
                    .subheadline
                )
                .foregroundStyle(
                    .secondary
                )


                // Show how many additional users
                // confirmed reports in this group.
                if group.confirmationCount > 0 {

                    Label(
                        confirmationText,
                        systemImage:
                            "person.badge.checkmark"
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        .secondary
                    )
                }


                // Display the age of the most
                // recent report in this category.
                if let latestDate =
                    group.latestReportDate {

                    Text(
                        "Latest report \(relativeDate(for: latestDate))"
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        .secondary
                    )
                }


                // If verified staff reports are
                // included later, clearly indicate
                // that verified information exists
                // inside this category.
                if group.verifiedReportCount > 0 {

                    Label(
                        verifiedReportText,
                        systemImage:
                            "checkmark.seal"
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        .secondary
                    )
                }
            }


            Spacer()
        }
        .padding(
            .vertical,
            4
        )


        // Read the summary as a single logical
        // accessibility element with VoiceOver.
        .accessibilityElement(
            children:
                .combine
        )
    }


    // MARK: - Report Summary

    // Generate grammatically-correct report count text.
    private var reportSummaryText:
        String {

        if group.reportCount == 1 {

            return "1 active report"
        }


        return "\(group.reportCount) active reports"
    }


    // MARK: - Confirmation Text

    // Confirmations are additional users who selected
    // "I'm experiencing this too".
    //
    // We describe these separately from reports because
    // a confirmation is not another report document.
    private var confirmationText:
        String {

        if group.confirmationCount == 1 {

            return "1 additional confirmation"
        }


        return """
        \(group.confirmationCount) additional confirmations
        """
    }


    // MARK: - Verified Report Text

    // Generate grammatically-correct verified
    // staff report information.
    private var verifiedReportText:
        String {

        if group.verifiedReportCount == 1 {

            return "1 verified staff report"
        }


        return """
        \(group.verifiedReportCount) verified staff reports
        """
    }


    // MARK: - Relative Date

    // Convert an absolute Date into readable text.
    //
    // Examples:
    //
    // "3 minutes ago"
    // "1 hour ago"
    // "yesterday"
    private func relativeDate(
        for date: Date
    ) -> String {

        let formatter =
            RelativeDateTimeFormatter()


        formatter.unitsStyle =
            .full


        return formatter
            .localizedString(
                for:
                    date,
                relativeTo:
                    Date()
            )
    }
}

