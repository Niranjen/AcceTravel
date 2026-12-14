//
//  AppAccessibilityEnvironment.swift
//  AcceTravel
//
//  Created by Niranjen Renjit
//
//
//  Provides app-wide visual accessibility settings.
//
//  The user's choices are stored in
//  UserAccessibilityPreferences and injected into the
//  SwiftUI environment near the root of the application.
//
//  Individual views can then read these values without
//  repeatedly querying SwiftData.
//

// Imports SwiftUI.
//
// SwiftUI provides:
// - View
// - ViewModifier
// - Environment
// - EnvironmentKey
// - EnvironmentValues
// - DynamicTypeSize
// - ColorScheme
// - accessibility environment values
import SwiftUI


// MARK: - App Visual Accessibility Settings

/// Contains the effective visual-accessibility settings
/// that can be read by any SwiftUI view in the application.
///
/// These are the final settings after combining:
///
/// - preferences selected inside this application; and
/// - relevant accessibility preferences configured in iOS.
struct AppVisualAccessibilitySettings {

    // MARK: High Contrast

    /// Indicates whether stronger visual contrast
    /// should be used throughout the application.
    let highContrast:
        Bool


    // MARK: Differentiate Without Colour

    /// Indicates whether the application should provide
    /// additional symbols, labels or other indicators so
    /// information does not depend only on colour.
    let differentiateWithoutColour:
        Bool


    // MARK: Reduce Motion

    /// Indicates whether non-essential animations
    /// and movement should be reduced.
    let reduceMotion:
        Bool


    // MARK: Colour Vision

    /// Stores the colour-vision mode selected by the user.
    ///
    /// Possible values include:
    ///
    /// - standard
    /// - protanopia
    /// - deuteranopia
    /// - tritanopia
    let colourVisionMode:
        ColourVisionMode


    // MARK: Appearance

    /// Stores the user's selected appearance preference.
    ///
    /// Possible values are:
    ///
    /// - System
    /// - Light
    /// - Dark
    let appearancePreference:
        AppAppearancePreference


    // MARK: - Default Settings

    /// Provides safe default accessibility values before
    /// a UserAccessibilityPreferences object has been created.
    ///
    /// Importantly, appearance defaults to `.system`.
    ///
    /// This means that a new installation does not force
    /// Light or Dark Mode and instead follows the iPhone.
    static let standard =
        AppVisualAccessibilitySettings(

            // High Contrast is not forced by default.
            highContrast:
                false,

            // Additional non-colour differentiation is not
            // forced here before preferences have loaded.
            differentiateWithoutColour:
                false,

            // Animation is not disabled by default.
            reduceMotion:
                false,

            // Use the normal application colour palette.
            colourVisionMode:
                .standard,

            // Follow the Light/Dark appearance configured
            // in iOS by default.
            appearancePreference:
                .system
        )
}


// MARK: - Environment Key

/// Defines a custom SwiftUI Environment key.
///
/// This allows AppVisualAccessibilitySettings to be
/// passed through the entire SwiftUI view hierarchy.
private struct AppVisualAccessibilitySettingsKey:
    EnvironmentKey {

    /// Value used when no explicit visual-accessibility
    /// settings have been placed into the environment.
    static let defaultValue =
        AppVisualAccessibilitySettings
            .standard
}


// MARK: - Environment Access

/// Adds the custom visual-accessibility property to
/// SwiftUI's standard EnvironmentValues.
extension EnvironmentValues {

    /// Allows descendant views to access the application's
    /// effective visual-accessibility settings.
    ///
    /// A child view can read this using:
    ///
    ///     @Environment(\.appVisualAccessibility)
    ///     private var accessibility
    ///
    var appVisualAccessibility:
        AppVisualAccessibilitySettings {

        // MARK: Getter

        /// Retrieves the current value associated with
        /// AppVisualAccessibilitySettingsKey.
        get {

            self[
                AppVisualAccessibilitySettingsKey
                    .self
            ]
        }


        // MARK: Setter

        /// Allows the root application hierarchy to place
        /// new visual-accessibility settings into the
        /// SwiftUI environment.
        set {

            self[
                AppVisualAccessibilitySettingsKey
                    .self
            ] =
                newValue
        }
    }
}


// MARK: - App Accessibility Modifier

/// Applies the user's visual-accessibility preferences
/// to the entire application.
///
/// This modifier should be attached close to the root
/// of the app so every screen receives the same settings.
///
/// It handles:
///
/// - Dynamic Type
/// - Light/Dark/System appearance
/// - High Contrast
/// - Differentiate Without Colour
/// - Reduce Motion
/// - Colour-vision preferences
struct AppAccessibilityModifier:
    ViewModifier {

    // MARK: - Stored Preferences

    /// The UserAccessibilityPreferences object loaded
    /// from SwiftData.
    ///
    /// This may temporarily be nil during the first app
    /// launch before Settings creates the initial record.
    let preferences:
        UserAccessibilityPreferences?


    // MARK: - System Accessibility Settings

    /// Reads the Dynamic Type size currently configured
    /// in iOS.
    ///
    /// This is needed because selecting "System Default"
    /// inside the app should continue following the
    /// user's iPhone text-size setting.
    @Environment(\.dynamicTypeSize)
    private var systemDynamicTypeSize


    /// Reads Apple's system-level Reduce Motion setting.
    ///
    /// If the user enables Reduce Motion in iPhone Settings,
    /// the application can respect it automatically.
    @Environment(\.accessibilityReduceMotion)
    private var systemReduceMotion


    /// Reads Apple's system-level
    /// Differentiate Without Colour setting.
    ///
    /// This allows the app to respect the user's existing
    /// iPhone accessibility configuration.
    @Environment(\.accessibilityDifferentiateWithoutColor)
    private var systemDifferentiateWithoutColour


    /// Reads the current system contrast preference.
    ///
    /// `.increased` means the user has enabled
    /// Increase Contrast in iOS accessibility settings.
    @Environment(\.colorSchemeContrast)
    private var systemContrast


    // MARK: - Effective Text Size

    /// Determines the Dynamic Type size that should
    /// actually be applied to the app.
    ///
    /// This combines the app-specific text-size preference
    /// with the current iOS Dynamic Type setting.
    private var effectiveDynamicTypeSize:
        DynamicTypeSize {

        // If the preference object has not loaded yet,
        // continue using the Dynamic Type size from iOS.
        guard let preferences else {

            return systemDynamicTypeSize
        }


        // Determine which Dynamic Type size should be used
        // based on the user's app-specific preference.
        switch preferences
            .textSizePreference {

        // Follow the Dynamic Type size selected in iOS.
        case .system:

            return systemDynamicTypeSize


        // Request a larger app-specific text size.
        case .large:

            return .xLarge


        // Request an even larger text size.
        case .extraLarge:

            return .xxLarge


        // Request the largest normal Dynamic Type size.
        case .veryLarge:

            return .xxxLarge


        // Request an Accessibility Dynamic Type size.
        case .accessibility:

            return .accessibility2


        // Request the application's maximum supported
        // accessibility text size.
        case .maximum:

            return .accessibility5
        }
    }


    // MARK: - Effective High Contrast

    /// Determines whether stronger contrast should
    /// actually be enabled.
    ///
    /// High Contrast becomes active when either:
    ///
    /// 1. the user enables it inside this app; or
    /// 2. Increase Contrast is enabled in iOS.
    private var effectiveHighContrast:
        Bool {

        // Check the app-specific preference.
        preferences?
            .highContrastEnabled == true

        ||

        // Also respect the system preference.
        systemContrast == .increased
    }


    // MARK: - Effective Colour Differentiation

    /// Determines whether the interface should provide
    /// extra non-colour indicators.
    ///
    /// The feature is active if either the app preference
    /// or iOS requests it.
    private var effectiveDifferentiateWithoutColour:
        Bool {

        // Check the app-specific preference.
        preferences?
            .differentiateWithoutColour == true

        ||

        // Also respect the iPhone accessibility setting.
        systemDifferentiateWithoutColour
    }


    // MARK: - Effective Reduce Motion

    /// Determines whether non-essential animation
    /// should be disabled.
    ///
    /// Reduce Motion becomes active when either:
    ///
    /// 1. the app's Reduce Motion option is enabled; or
    /// 2. Reduce Motion is enabled in iOS.
    private var effectiveReduceMotion:
        Bool {

        // Check the app-specific setting.
        preferences?
            .reduceMotionEnabled == true

        ||

        // Also respect the system-level setting.
        systemReduceMotion
    }


    // MARK: - Preferred Colour Scheme

    /// Determines whether SwiftUI should force a particular
    /// Light/Dark appearance.
    ///
    /// The appearance conversion itself is handled by
    /// AppAppearancePreference in
    /// UserAccessibilityPreferences.swift.
    ///
    /// The possible results are:
    ///
    /// System -> nil
    ///
    /// Light -> .light
    ///
    /// Dark -> .dark
    ///
    /// Returning nil is particularly important because
    /// nil tells SwiftUI not to override the operating
    /// system's appearance.
    ///
    /// Therefore:
    ///
    /// iPhone Light Mode
    /// + app setting System
    /// = app Light Mode
    ///
    /// iPhone Dark Mode
    /// + app setting System
    /// = app Dark Mode
    private var preferredAppColourScheme:
        ColorScheme? {

        // If no preference object exists yet, return nil.
        //
        // nil means the app follows the current
        // iPhone appearance.
        guard let preferences else {

            return nil
        }


        // Read the appearance selected by the user.
        //
        // `preferredColorScheme` is the computed property
        // defined in UserAccessibilityPreferences.swift.
        return preferences
            .appearancePreference
            .preferredColorScheme
    }


    // MARK: - Environment Settings

    /// Builds the final accessibility settings object
    /// that will be inserted into SwiftUI's environment.
    ///
    /// Child views can then read these settings without
    /// querying SwiftData individually.
    private var visualSettings:
        AppVisualAccessibilitySettings {

        AppVisualAccessibilitySettings(

            // Use the final combined High Contrast value.
            highContrast:
                effectiveHighContrast,

            // Use the final combined
            // Differentiate Without Colour value.
            differentiateWithoutColour:
                effectiveDifferentiateWithoutColour,

            // Use the final combined Reduce Motion value.
            reduceMotion:
                effectiveReduceMotion,

            // Use the user's selected colour-vision mode.
            //
            // If preferences are unavailable, fall back
            // to the standard colour palette.
            colourVisionMode:
                preferences?
                    .colourVisionMode
                ?? .standard,

            // Store the selected appearance preference.
            //
            // If preferences have not loaded yet,
            // System is used as the default.
            appearancePreference:
                preferences?
                    .appearancePreference
                ?? .system
        )
    }


    // MARK: - View

    /// Applies all effective accessibility preferences
    /// to the supplied root view content.
    func body(
        content:
            Content
    ) -> some View {

        // Start with the application's existing view content.
        content


            // MARK: Dynamic Type

            // Applies the final Dynamic Type size to every
            // child view beneath this modifier.
            .dynamicTypeSize(
                effectiveDynamicTypeSize
            )


            // MARK: Light / Dark / System Appearance

            // Applies the appearance selected by the user.
            //
            // System:
            //
            // preferredAppColourScheme = nil
            //
            // Therefore SwiftUI follows:
            //
            // iPhone Settings
            // -> Display & Brightness
            // -> Appearance
            //
            // Light:
            //
            // preferredAppColourScheme = .light
            //
            // The app remains Light even if the iPhone
            // itself is using Dark Mode.
            //
            // Dark:
            //
            // preferredAppColourScheme = .dark
            //
            // The app remains Dark even if the iPhone
            // itself is using Light Mode.
            .preferredColorScheme(
                preferredAppColourScheme
            )


            // MARK: Custom Accessibility Environment

            // Makes the final accessibility values available
            // to all descendant SwiftUI views.
            .environment(
                \.appVisualAccessibility,
                visualSettings
            )


            // MARK: High Contrast

            // Applies additional visible contrast when
            // effectiveHighContrast is true.
            //
            // Normal:
            //
            // contrast = 1.0
            //
            // High Contrast:
            //
            // contrast = 1.20
            .contrast(
                effectiveHighContrast
                    ? 1.20
                    : 1.0
            )


            // MARK: Reduce Motion

            // Intercepts SwiftUI transactions.
            //
            // A transaction contains information about
            // animations associated with a state change.
            .transaction {
                transaction in

                // Check whether Reduce Motion is active.
                if effectiveReduceMotion {

                    // Remove the implicit animation.
                    //
                    // This reduces non-essential movement
                    // throughout views using this modifier.
                    transaction.animation =
                        nil
                }
            }
    }
}
