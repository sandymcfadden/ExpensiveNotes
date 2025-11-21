//
//  Item.swift
//  ExpensiveNotes
//
//  Created by Sandy McFadden on 2025-11-21.
//

import Foundation
import SwiftData

@Model
final class Note {
    var title: String
    var body: String
    var timestamp: Date

    init(title: String, body: String, timestamp: Date = Date()) {
        self.title = title
        self.body = body
        self.timestamp = timestamp
    }

    // Helper to get the first line of the note body
    var firstLine: String {
        body.components(separatedBy: .newlines).first ?? ""
    }
}
