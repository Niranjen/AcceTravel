//
//  CommunityReportRow.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//
//  Displays one community or verified staff report.
//
//  Signed-in users who did not create the original
//  report can confirm that they are experiencing
//  the same issue.
//
//  A user can also remove their confirmation if
//  they selected it accidentally.
//

import SwiftUI
import FirebaseAuth


// MARK: - Community Report Row

struct CommunityReportRow: View {

    // MARK: Shared Report Store

    // Provides access to community report operations,
    // including checking and changing confirmations.
    @EnvironmentObject
    private var reportStore:
        ReportStore


    // MARK: Report

    // The report displayed by this row.
    let report:
        CommunityReport


    // MARK: Confirmation State

    // Number of additional users who have confirmed
    // that they are experiencing this issue.
    //
    // The original reporter is not included in this
    // number because they already count separately.
    @State
    private var confirmationCount:
        Int


    // True when the currently signed-in user has
    // already confirmed this report.
    @State
    private var isConfirmed =
        false


    // Indicates that Firestore is being checked to
    // determine whether the current user has already
    // confirmed the report.
    @State
    private var isCheckingConfirmation =
        false


    // Prevents the confirmation button from being
    // pressed repeatedly while Firebase is updating.
    @State
    private var isUpdatingConfirmation =
        false


    // Stores a readable confirmation-related error.
    @State
    private var confirmationError:
        String?


    // MARK: - Initialiser

    init(
        report: CommunityReport
    ) {

        self.report =
            report


        // Reports created before the confirmation
        // feature may not have confirmationCount.
        //
        // confirmationTotal safely returns zero
        // for those older reports.
        _confirmationCount =
            State(
                initialValue:
                    report.confirmationTotal
            )
    }


    // MARK: - Current Firebase User

    // Return the Firebase account currently signed
    // into the application.
    private var currentUser:
        User? {

        Auth.auth()
            .currentUser
    }


    // MARK: - Original Reporter Check

    // The person who created the report already counts
    // as experiencing the issue, so they should not
    // receive an additional confirmation button.
    private var isOriginalReporter:
        Bool {

        guard let currentUser else {

            return false
        }


        return currentUser.uid ==
            report.reporterUserID
    }


    var body: some View {

        VStack(
            alignment:
                .leading,
            spacing:
                10
        ) {

            // MARK: Report Heading

            HStack(
                alignment:
                    .top,
                spacing:
                    10
            ) {

                // Display the symbol associated with
                // the report category.
                Image(
                    systemName:
                        report.category
                            .systemImage
                )
                .font(
                    .title3
                )
                .accessibilityHidden(
                    true
                )


                VStack(
                    alignment:
                        .leading,
                    spacing:
                        4
                ) {

                    // Display the type of issue.
                    Text(
                        report.category.rawValue
                    )
                    .font(
                        .headline
                    )


                    // Display whether the report is
                    // currently active or resolved.
                    Text(
                        report.statusLabel
                    )
                    .font(
                        .caption
                    )
                    .foregroundStyle(
                        .secondary
                    )
                }


                Spacer()
            }


            // MARK: Description

            // Display the description supplied by
            // the original reporter.
            Text(
                report.cleanedDetails
            )


            // MARK: Reporter Information

            VStack(
                alignment:
                    .leading,
                spacing:
                    5
            ) {

                // Display whether the report came from
                // a normal community user or a verified
                // organisation.
                Label(
                    report.sourceLabel,
                    systemImage:
                        report.verification ==
                            .verifiedStaff
                        ? "checkmark.seal"
                        : "person.2"
                )


                // Clearly distinguish verified and
                // unverified information.
                Label(
                    report.verificationLabel,
                    systemImage:
                        report.verification ==
                            .verifiedStaff
                        ? "checkmark.circle"
                        : "exclamationmark.bubble"
                )


                // Verified organisation reports can
                // optionally display the staff role.
                if let staffDescription =
                    report.staffDescription {

                    Label(
                        staffDescription,
                        systemImage:
                            "person.text.rectangle"
                    )
                }


                // Show how long ago the report
                // was originally submitted.
                Label(
                    relativeDateText,
                    systemImage:
                        "clock"
                )
            }
            .font(
                .caption
            )
            .foregroundStyle(
                .secondary
            )


            // MARK: Confirmation Section

            // Resolved reports no longer accept
            // confirmations.
            if report.isActive {

                Divider()


                // Display the total number of people
                // currently represented by this issue.
                //
                // This includes:
                //
                // 1 original reporter
                // +
                // additional confirmations.
                Label(
                    peopleExperiencingText,
                    systemImage:
                        "person.2.fill"
                )
                .font(
                    .subheadline
                )


                confirmationControls
            }


            // MARK: Confirmation Error

            if let confirmationError {

                Label(
                    confirmationError,
                    systemImage:
                        "exclamationmark.triangle"
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    .red
                )
            }
        }
        .padding(
            .vertical,
            5
        )


        // Keep the report's elements accessible
        // while still allowing the confirmation
        // button to remain independently selectable.
        .accessibilityElement(
            children:
                .contain
        )


        // Check whether the current account has
        // previously confirmed this report when
        // the row appears.
        .task(
            id:
                confirmationTaskID
        ) {

            await loadConfirmationState()
        }
    }


    // MARK: - Confirmation Controls

    @ViewBuilder
    private var confirmationControls:
        some View {

        // MARK: Signed Out

        if currentUser == nil {

            // Logged-out users may read the report
            // and confirmation count, but cannot
            // contribute a confirmation.
            Text(
                """
                Sign in to confirm that you are experiencing this issue.
                """
            )
            .font(
                .caption
            )
            .foregroundStyle(
                .secondary
            )


        // MARK: Original Reporter

        } else if isOriginalReporter {

            // The person who submitted the report
            // already represents one affected person.
            Label(
                "You reported this issue",
                systemImage:
                    "checkmark.circle"
            )
            .font(
                .caption
            )
            .foregroundStyle(
                .secondary
            )


        // MARK: Other Signed-In User

        } else if report.id != nil {

            Button {

                Task {

                    await toggleConfirmation()
                }

            } label: {

                HStack {

                    // Show progress while the backend
                    // transaction is running.
                    if isUpdatingConfirmation {

                        ProgressView()
                            .padding(
                                .trailing,
                                4
                            )
                    }


                    Label(
                        isConfirmed
                        ? "Remove my confirmation"
                        : "I'm experiencing this too",

                        systemImage:
                            isConfirmed
                            ? "checkmark.circle.fill"
                            : "person.badge.plus"
                    )
                }
            }

            // Disable the button while Firebase is
            // checking or changing confirmation state.
            .disabled(
                isUpdatingConfirmation ||
                isCheckingConfirmation
            )
        }
    }


    // MARK: - People Experiencing Text

    // The original reporter is the first person
    // experiencing the issue.
    //
    // confirmationCount contains only additional
    // users who pressed the confirmation button.
    private var peopleExperiencingText:
        String {

        let total =
            1 +
            confirmationCount


        if total == 1 {

            return "1 person experiencing this"
        }


        return "\(total) people experiencing this"
    }


    // MARK: - Confirmation Task Identifier

    // SwiftUI reruns the confirmation check when
    // either the report or authenticated user changes.
    private var confirmationTaskID:
        String {

        let reportID =
            report.id ??
            "no-report-id"


        let userID =
            currentUser?
                .uid ??
            "signed-out"


        return "\(reportID)-\(userID)"
    }


    // MARK: - Load Confirmation State

    @MainActor
    private func loadConfirmationState()
        async {

        // Start with the confirmation count stored
        // on the report itself.
        confirmationCount =
            report.confirmationTotal


        // A confirmation cannot be checked without
        // both a Firestore report ID and signed-in user.
        guard
            let reportID =
                report.id,
            let currentUser
        else {

            isConfirmed =
                false

            return
        }


        // The original reporter does not need a
        // separate confirmation document.
        guard !isOriginalReporter else {

            isConfirmed =
                false

            return
        }


        isCheckingConfirmation =
            true

        confirmationError =
            nil


        defer {

            isCheckingConfirmation =
                false
        }


        do {

            // Check whether this user's UID already
            // exists inside the report's confirmations
            // subcollection.
            isConfirmed =
                try await reportStore
                    .hasConfirmed(
                        reportID:
                            reportID,

                        userID:
                            currentUser.uid
                    )

        } catch {

            confirmationError =
                """
                Confirmation status could not be loaded.
                """
        }
    }


    // MARK: - Toggle Confirmation

    @MainActor
    private func toggleConfirmation()
        async {

        // Prevent duplicate requests while the
        // previous request is still running.
        guard !isUpdatingConfirmation else {

            return
        }


        // Firestore reports require a document ID
        // before they can be confirmed.
        guard let reportID =
            report.id
        else {

            confirmationError =
                """
                This report cannot be confirmed.
                """

            return
        }


        // A Firebase account is required.
        guard currentUser != nil else {

            confirmationError =
                """
                Sign in before confirming this report.
                """

            return
        }


        // The original reporter already counts
        // as experiencing the problem.
        guard !isOriginalReporter else {

            return
        }


        isUpdatingConfirmation =
            true

        confirmationError =
            nil


        defer {

            isUpdatingConfirmation =
                false
        }


        do {

            // The Cloud Function securely creates or
            // removes this user's confirmation and
            // returns the updated confirmation count.
            let result =
                try await reportStore
                    .toggleConfirmation(
                        reportID:
                            reportID
                    )


            // Update the interface immediately
            // using the backend response.
            isConfirmed =
                result.confirmed


            confirmationCount =
                result.confirmationCount

        } catch {

            confirmationError =
                error.localizedDescription
        }
    }


    // MARK: - Relative Date

    private var relativeDateText:
        String {

        let formatter =
            RelativeDateTimeFormatter()


        formatter.unitsStyle =
            .full


        let value =
            formatter.localizedString(
                for:
                    report.createdAt,

                relativeTo:
                    Date()
            )


        if report.isActive {

            return "Reported \(value)"
        }


        return "Reported \(value) • Resolved"
    }
}


