//
//  SessionSummary.swift
//  
//
//  Created by Lujain on 13/07/1448 AH.
//

import Foundation

struct SessionSummary {
    let movements: Int
    let repetitions: Int
    let corrections: Int
    let focusPoints: [String]
    let isSaved: Bool
}

struct Feedback: Identifiable {
    let id = UUID()
    let stance: String
    let title: String?
    let description: String
}
