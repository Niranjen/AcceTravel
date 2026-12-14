//
//  AccessibilityStatusRow.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//

//
//  Reusable SwiftUI component used to display
//  the status of one accessibility feature.
//
//  The row supports the application's visual
//  accessibility preferences, including:
//
//  - high contrast
//  - differentiate without colour
//  - protanopia
//  - deuteranopia
//  - tritanopia
//
//  Accessibility information never relies on colour
//  alone. Every status is also represented using
//  text and a distinct SF Symbol.
//

import SwiftUI


// MARK: - Accessibility Status Row

struct AccessibilityStatusRow: View {

    // MARK: - Accessibility Environment

    // App-wide visual accessibility settings supplied
    // by AppAccessibilityEnvironment.
    //
    // Changing the colour-vision preference in Settings
    // automatically causes this view to redraw.
    @Environment(\.appVisualAccessibility)
    private var visualAccessibility


    // MARK: - Row Information

    // Name of the accessibility feature.
    //
    // Examples:
    //
    // Wheelchair access
    // Accessible toilets
    // Tactile information
    let title: String


    // Current known availability of the feature.
    //
    // Possible values are:
    //
    // available
    // limited
    // unavailable
    // unknown
    let status: AccessibilityAvailability


    // MARK: - View

    var body: some View {

        HStack(
            spacing: 12
        ) {

            // MARK: Feature Name

            Text(title)
                .fontWeight(
                    visualAccessibility.highContrast
                        ? .semibold
                        : .regular
                )


            Spacer(
                minLength: 12
            )


            // MARK: Status Indicator

            // The status always includes:
            //
            // 1. a symbol
            // 2. written text
            // 3. colour
            //
            // This ensures that the meaning does not
            // depend on colour alone.
            HStack(
                spacing: 6
            ) {

                Image(
                    systemName:
                        statusSymbol
                )
                .font(
                    .body.weight(
                        visualAccessibility.highContrast
                            ? .bold
                            : .semibold
                    )
                )
                .frame(
                    width: 20
                )


                Text(
                    status.displayText
                )
                .fontWeight(
                    visualAccessibility.highContrast
                        ? .semibold
                        : .regular
                )
            }
            .foregroundStyle(
                statusColour
            )
            .padding(
                .horizontal,
                visualAccessibility.differentiateWithoutColour
                    ? 9
                    : 0
            )
            .padding(
                .vertical,
                visualAccessibility.differentiateWithoutColour
                    ? 5
                    : 0
            )

            // When "Differentiate without colour" is
            // enabled, place the status inside a bordered
            // capsule.
            //
            // This gives the status another visible shape
            // difference instead of relying only on colour.
            .background {

                if visualAccessibility
                    .differentiateWithoutColour {

                    Capsule()
                        .fill(
                            statusColour
                                .opacity(
                                    visualAccessibility.highContrast
                                        ? 0.20
                                        : 0.10
                                )
                        )
                }
            }
            .overlay {

                if visualAccessibility
                    .differentiateWithoutColour {

                    Capsule()
                        .stroke(
                            statusColour,
                            lineWidth:
                                visualAccessibility.highContrast
                                ? 2
                                : 1
                        )
                }
            }
        }
        .padding(
            .vertical,
            2
        )

        // MARK: VoiceOver

        // Treat the entire row as one accessibility
        // element.
        //
        // VoiceOver will therefore announce something
        // similar to:
        //
        // "Wheelchair access, Available"
        //
        // instead of reading the title, icon and status
        // separately.
        .accessibilityElement(
            children:
                .ignore
        )
        .accessibilityLabel(
            "\(title), \(status.displayText)"
        )
    }


    // MARK: - Status Symbol

    // Use a different symbol for each state.
    //
    // This is especially important for people who
    // cannot reliably distinguish status colours.
    private var statusSymbol:
        String {

        switch status {

        case .available:

            // Positive accessibility information.
            return "checkmark.circle.fill"


        case .limited:

            // The feature exists but may have
            // restrictions or limitations.
            return "exclamationmark.triangle.fill"


        case .unavailable:

            // The feature is explicitly reported
            // as unavailable.
            return "xmark.octagon.fill"


        case .unknown:

            // There is not enough reliable information
            // to determine the feature's availability.
            return "questionmark.circle.fill"
        }
    }


    // MARK: - Status Colour

    // Select the colour palette according to the
    // user's colour-vision preference.
    //
    // The palettes are intentionally different so that
    // changing the setting creates a visible change
    // throughout accessibility status rows.
    //
    // Text and symbols remain the primary indicators,
    // so meaning never depends only on these colours.
    private var statusColour:
        Color {

        switch visualAccessibility
            .colourVisionMode {

        // MARK: Standard Vision

        case .standard:

            switch status {

            case .available:
                return .green

            case .limited:
                return .orange

            case .unavailable:
                return .red

            case .unknown:
                return .secondary
            }


        // MARK: Protanopia

        // Protanopia involves reduced sensitivity
        // to red.
        //
        // Avoid using a red/green pair as the primary
        // distinction.
        case .protanopia:

            switch status {

            case .available:
                return .blue

            case .limited:
                return .yellow

            case .unavailable:
                return .purple

            case .unknown:
                return .secondary
            }


        // MARK: Deuteranopia

        // Deuteranopia involves reduced sensitivity
        // to green.
        //
        // Use blue, orange and purple rather than
        // relying on green versus red.
        case .deuteranopia:

            switch status {

            case .available:
                return .blue

            case .limited:
                return .orange

            case .unavailable:
                return .purple

            case .unknown:
                return .secondary
            }


        // MARK: Tritanopia

        // Tritanopia affects blue-yellow distinction.
        //
        // This palette therefore avoids using blue
        // versus yellow as the primary status pair.
        case .tritanopia:

            switch status {

            case .available:
                return .green

            case .limited:
                return .orange

            case .unavailable:
                return .pink

            case .unknown:
                return .secondary
            }
        }
    }
}
