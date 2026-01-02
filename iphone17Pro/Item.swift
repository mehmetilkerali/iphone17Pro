//
//  Item.swift
//  iphone17Pro
//
//  Created by arneca on 3.01.2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
