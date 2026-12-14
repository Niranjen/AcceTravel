//
//  UserAccessibilityPreferences.swift
//  AcceTravel
//
//  Created by Niranjen Renjit on 14/12/2026.
//

//
//  Stores accessibility preferences selected by the user.
//
//  Preferences are stored locally using SwiftData so that
//  accessibility choices remain available after the app
//  is closed and reopened.
//

import Foundation
import SwiftData
import SwiftUI

// MARK: - Accessibility Text Size Preference

/// Controls the optional app-specific text size.
///
/// "System Default" allows the application to follow the
/// Dynamic Type size already selected in iOS.
///
/// The remaining options allow the user to request a larger
/// size specifically inside this application.
enum AccessibilityTextSizePreference:
    String,
    CaseIterable,
    Identifiable {

    case system
    case large
    case extraLarge
    case veryLarge
    case accessibility
    case maximum

    var id: String {
        rawValue
    }

    /// Human-readable name displayed in Settings.
    var displayName: String {
        switch self {
        case .system:
            return "System Default"

        case .large:
            return "Large"

        case .extraLarge:
            return "Extra Large"

        case .veryLarge:
            return "Very Large"

        case .accessibility:
            return "Accessibility"

        case .maximum:
            return "Maximum"
        }
    }
}

// MARK: - Colour Vision Mode

/// Optional colour-vision preference used by the app.
///
/// Important information should never rely on colour alone.
/// These options allow the app's semantic colour palette
/// to be adjusted while labels and symbols remain visible.
enum ColourVisionMode:
    String,
    CaseIterable,
    Identifiable {

    case standard
    case protanopia
    case deuteranopia
    case tritanopia

    var id: String {
        rawValue
    }

    /// Human-readable name displayed in Settings.
    var displayName: String {
        switch self {
        case .standard:
            return "Standard"

        case .protanopia:
            return "Protanopia"

        case .deuteranopia:
            return "Deuteranopia"

        case .tritanopia:
            return "Tritanopia"
        }
    }

    /// Explanation displayed underneath the
    /// colour-vision preference.
    var description: String {
        switch self {
        case .standard:
            return "Uses the application's standard colour palette."

        case .protanopia:
            return "Adjusts colour choices for reduced sensitivity to red."

        case .deuteranopia:
            return "Adjusts colour choices for reduced sensitivity to green."

        case .tritanopia:
            return "Adjusts colour choices for reduced sensitivity to blue."
        }
    }
}

// MARK: - App Appearance Preference

/// Controls the overall Light or Dark appearance
/// used throughout the application.
///
/// The default option is `system`.
///
/// - System:
///   Does not force a colour scheme. The application
///   automatically follows the current appearance selected
///   in iPhone Settings.
///
/// - Light:
///   Overrides the current iPhone setting and forces
///   this application to display using Light Mode.
///
/// - Dark:
///   Overrides the current iPhone setting and forces
///   this application to display using Dark Mode.
enum AppAppearancePreference:
    String,
    CaseIterable,
    Identifiable {

    case system
    case light
    case dark

    var id: String {
        rawValue
    }

    // MARK: Display Name

    /// Human-readable name displayed in Settings.
    var displayName: String {
        switch self {
        case .system:
            return "System"

        case .light:
            return "Light"

        case .dark:
            return "Dark"
        }
    }

    // MARK: System Image

    /// SF Symbol displayed beside each appearance option.
    var systemImage: String {
        switch self {
        case .system:
            return "iphone"

        case .light:
            return "sun.max"

        case .dark:
            return "moon"
        }
    }

    // MARK: Description

    /// Explanation displayed underneath the appearance picker.
    var description: String {
        switch self {
        case .system:
            return """
            Automatically follows the Light or Dark appearance selected in iPhone Settings.
            """

        case .light:
            return """
            Always displays this application using Light Mode.
            """

        case .dark:
            return """
            Always displays this application using Dark Mode.
            """
        }
    }

    // MARK: SwiftUI Colour Scheme

    /// Converts the user's appearance preference into the
    /// value required by SwiftUI's `preferredColorScheme`.
    ///
    /// Returning `nil` for System is important.
    ///
    /// A nil preferred colour scheme means the application
    /// does not override iOS. Therefore:
    ///
    /// iPhone Light Mode -> app uses Light Mode
    ///
    /// iPhone Dark Mode -> app uses Dark Mode
    ///
    /// If the user manually chooses Light or Dark inside the
    /// app, that choice overrides the iPhone appearance.
    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system:

            // nil means:
            // "Follow the operating system appearance."
            return nil

        case .light:

            // Force the application to Light Mode.
            return .light

        case .dark:

            // Force the application to Dark Mode.
            return .dark
        }
    }
}

// MARK: - User Accessibility Preferences

/// Stores the user's accessibility and interface preferences.
///
/// SwiftData persists this model locally so the user's
/// selections remain available after the application closes.
@Model
final class UserAccessibilityPreferences {

    // MARK: - Identifier

    @Attribute(.unique)
    var id: UUID

    // MARK: - Mobility Preferences

    /// Avoid stairways where routing information permits.
    var avoidStairs: Bool

    /// Indicates that accessibility-aware wheelchair
    /// routing is important to the user.
    var requiresWheelchairRouting: Bool

    /// Maximum preferred route incline represented
    /// as a percentage.
    ///
    /// General formula:
    ///
    /// incline (%) =
    /// (vertical rise / horizontal distance) × 100
    var maximumInclinePercent: Double

    /// Indicates that smoother walking or wheelchair
    /// surfaces should be preferred where possible.
    var prefersSmoothSurfaces: Bool

    // MARK: - Facility Preferences

    /// Accessible toilet information is important
    /// to the user.
    var requiresAccessibleToilet: Bool

    /// Seating or rest areas are important to the user.
    var requiresSeating: Bool

    /// Accessible parking information is important
    /// to the user.
    var requiresAccessibleParking: Bool

    // MARK: - Sensory Preferences

    /// Prefer locations containing quieter spaces.
    var prefersQuietAreas: Bool

    /// Prefer locations that avoid designated
    /// smoking areas where possible.
    var avoidsSmokingAreas: Bool

    // MARK: - Visual Accessibility Preferences

    /// Raw value for the user's app-specific
    /// Dynamic Type preference.
    ///
    /// The raw String is persisted using SwiftData.
    ///
    /// "system" means the application follows the
    /// Dynamic Type size selected in iOS.
    var textSizePreferenceRawValue: String =
        "system"

    /// Requests stronger visual contrast throughout
    /// the application.
    var highContrastEnabled: Bool =
        false

    /// Requests additional symbols and visual indicators
    /// so meaning does not depend on colour alone.
    var differentiateWithoutColour: Bool =
        true

    /// Raw value representing the selected
    /// colour-vision mode.
    var colourVisionModeRawValue: String =
        "standard"

    /// Requests reduced animation and movement.
    var reduceMotionEnabled: Bool =
        false

    // MARK: - Appearance

    /// Raw value representing the selected app appearance.
    ///
    /// The default value is "system".
    ///
    /// This means that when the user has not manually
    /// selected Light or Dark inside the application,
    /// the app follows:
    ///
    /// iPhone Settings
    /// -> Display & Brightness
    /// -> Appearance
    ///
    /// For example:
    ///
    /// iPhone Dark Mode -> app Dark Mode
    ///
    /// iPhone Light Mode -> app Light Mode
    ///
    /// The raw String is persisted using SwiftData so the
    /// user's override remains selected after reopening
    /// the application.
    var appearancePreferenceRawValue: String =
        "system"

    // MARK: - Convenience Values

    /// Converts the persisted text-size String into
    /// the enum used by the application.
    var textSizePreference:
        AccessibilityTextSizePreference {

        get {
            AccessibilityTextSizePreference(
                rawValue:
                    textSizePreferenceRawValue
            )
            ?? .system
        }

        set {
            textSizePreferenceRawValue =
                newValue.rawValue
        }
    }

    /// Converts the persisted colour-vision String
    /// into the enum used by the application.
    var colourVisionMode:
        ColourVisionMode {

        get {
            ColourVisionMode(
                rawValue:
                    colourVisionModeRawValue
            )
            ?? .standard
        }

        set {
            colourVisionModeRawValue =
                newValue.rawValue
        }
    }

    /// Converts the persisted appearance String into
    /// the appearance option used by SwiftUI.
    ///
    /// If an invalid value is ever encountered,
    /// `.system` is used as the safe default.
    var appearancePreference:
        AppAppearancePreference {

        get {
            AppAppearancePreference(
                rawValue:
                    appearancePreferenceRawValue
            )
            ?? .system
        }

        set {
            appearancePreferenceRawValue =
                newValue.rawValue
        }
    }

    // MARK: - Initialiser

    init(
        avoidStairs: Bool = true,
        requiresWheelchairRouting: Bool = false,
        maximumInclinePercent: Double = 6,
        prefersSmoothSurfaces: Bool = false,
        requiresAccessibleToilet: Bool = false,
        requiresSeating: Bool = false,
        requiresAccessibleParking: Bool = false,
        prefersQuietAreas: Bool = false,
        avoidsSmokingAreas: Bool = false,
        textSizePreference:
            AccessibilityTextSizePreference = .system,
        highContrastEnabled: Bool = false,
        differentiateWithoutColour: Bool = true,
        colourVisionMode:
            ColourVisionMode = .standard,
        reduceMotionEnabled: Bool = false,
        appearancePreference:
            AppAppearancePreference = .system
    ) {
        self.id =
            UUID()

        // MARK: Mobility

        self.avoidStairs =
            avoidStairs

        self.requiresWheelchairRouting =
            requiresWheelchairRouting

        self.maximumInclinePercent =
            maximumInclinePercent

        self.prefersSmoothSurfaces =
            prefersSmoothSurfaces

        // MARK: Facilities

        self.requiresAccessibleToilet =
            requiresAccessibleToilet

        self.requiresSeating =
            requiresSeating

        self.requiresAccessibleParking =
            requiresAccessibleParking

        // MARK: Sensory

        self.prefersQuietAreas =
            prefersQuietAreas

        self.avoidsSmokingAreas =
            avoidsSmokingAreas

        // MARK: Visual Accessibility

        self.textSizePreferenceRawValue =
            textSizePreference.rawValue

        self.highContrastEnabled =
            highContrastEnabled

        self.differentiateWithoutColour =
            differentiateWithoutColour

        self.colourVisionModeRawValue =
            colourVisionMode.rawValue

        self.reduceMotionEnabled =
            reduceMotionEnabled

        // MARK: Appearance

        // `.system` is the default value.
        //
        // This means new users automatically follow the
        // Light/Dark appearance selected in iOS unless
        // they explicitly choose an app-specific override.
        self.appearancePreferenceRawValue =
            appearancePreference.rawValue
    }
}

