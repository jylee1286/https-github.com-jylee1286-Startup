//
//  ColorScheme.swift
//  Startup
//
//  Created by Jeremy Lee on 11/14/25.
//

import SwiftUI

extension Color {
    // Natural soft color palette
    static let appBeige = Color(red: 0.96, green: 0.95, blue: 0.91)
    static let appSoftGreen = Color(red: 0.65, green: 0.78, blue: 0.65)
    static let appMediumGreen = Color(red: 0.52, green: 0.70, blue: 0.55)
    static let appDeepGreen = Color(red: 0.35, green: 0.55, blue: 0.40)
    static let appLightYellow = Color(red: 0.98, green: 0.96, blue: 0.85)
    static let appCream = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let appEarthBrown = Color(red: 0.70, green: 0.65, blue: 0.58)

    // Backgrounds
    static let appBackground = Color.appBeige
    static let appCardBackground = Color.appCream

    // Accents
    static let appPrimary = Color.appMediumGreen
    static let appSecondary = Color.appSoftGreen
    static let appAccent = Color.appDeepGreen
}
