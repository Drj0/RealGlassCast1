//
//  FavoriteCity.swift
//  RealGlassCast
//
//  Created by Dheeraj on 18/01/26.
//

import Foundation
import SwiftData

/// SwiftData model for saved favorite cities
@Model
final class FavoriteCity {
    var id: UUID
    var name: String
    var country: String
    var latitude: Double
    var longitude: Double
    var addedAt: Date
    var userEmail: String?  // nil for guest users
    
    init(
        id: UUID = UUID(),
        name: String,
        country: String,
        latitude: Double,
        longitude: Double,
        addedAt: Date = Date(),
        userEmail: String? = nil
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
        self.addedAt = addedAt
        self.userEmail = userEmail
    }
}

/// Extension for display helpers
extension FavoriteCity {
    var displayName: String {
        "\(name), \(country)"
    }
}
