//
//  AppUserProfile.swift
//  AcceTravel
//
//  Created by Niranjen Renjit
//
//  Public-facing information associated with
//  a Firebase Authentication user.
//

import Foundation


// MARK: - App User Profile

struct AppUserProfile: Identifiable {

    // Firebase Authentication user UID.
    let id: String

    let displayName: String

    let email: String
}

