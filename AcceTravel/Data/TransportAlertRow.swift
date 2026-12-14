//
//  TransportAlertRow.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//
//  Displays one official Transport Victoria
//  GTFS-Realtime service alert.
//

import SwiftUI


// MARK: - Transport Alert Row

struct TransportAlertRow: View {

    let alert: TransportAlert


    var body: some View {

        VStack(
            alignment: .leading,
            spacing: 10
        ) {

            // MARK: Alert Heading

            HStack(
                alignment: .top,
                spacing: 10
            ) {

                Image(
                    systemName:
                        alert.accessibilityRelated
                        ? "figure.roll"
                        : "exclamationmark.triangle"
                )
                .font(
                    .title3
                )
                .accessibilityHidden(
                    true
                )


                VStack(
                    alignment: .leading,
                    spacing: 4
                ) {

                    Text(
                        alert.displayTitle
                    )
                    .font(
                        .headline
                    )


                    // Clearly indicate whether this is
                    // specifically an accessibility issue.
                    if alert.accessibilityRelated {

                        Label(
                            "Accessibility Issue",
                            systemImage:
                                "accessibility"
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


            // MARK: Alert Description

            Text(
                alert.displayDescription
            )
            .font(
                .body
            )


            // MARK: Alert Details

            VStack(
                alignment: .leading,
                spacing: 5
            ) {

                if alert.effect !=
                    "UNKNOWN_EFFECT" {

                    LabeledContent(
                        "Effect"
                    ) {

                        Text(
                            readableValue(
                                alert.effect
                            )
                        )
                    }
                }


                if alert.cause !=
                    "UNKNOWN_CAUSE" {

                    LabeledContent(
                        "Cause"
                    ) {

                        Text(
                            readableValue(
                                alert.cause
                            )
                        )
                    }
                }
            }
            .font(
                .caption
            )


            // MARK: Data Source

            Label(
                alert.source,
                systemImage:
                    "checkmark.seal"
            )
            .font(
                .caption
            )
            .foregroundStyle(
                .secondary
            )


            // MARK: Official Information Link

            if let officialURL =
                alert.officialURL {

                Link(
                    destination:
                        officialURL
                ) {

                    Label(
                        "More Information",
                        systemImage:
                            "arrow.up.right.square"
                    )
                }
                .font(
                    .subheadline
                )
            }
        }
        .padding(
            .vertical,
            4
        )
        .accessibilityElement(
            children:
                .combine
        )
    }


    // MARK: - Readable GTFS Value

    // Converts values such as:
    //
    // ACCESSIBILITY_ISSUE
    //
    // into:
    //
    // Accessibility Issue
    private func readableValue(
        _ value: String
    ) -> String {

        value
            .lowercased()
            .split(
                separator: "_"
            )
            .map {
                word in

                word.capitalized
            }
            .joined(
                separator: " "
            )
    }
}
