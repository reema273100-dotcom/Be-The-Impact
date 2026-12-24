//
//  SessionSummaryViewModel.swift
//  
//
//  Created by Lujain on 13/07/1448 AH.
//
import Foundation
import Observation

@Observable
class SessionSummaryViewModel {
    
    // MARK: - Properties
    var summary = SessionSummary(
        movements: 33,
        repetitions: 2,
        corrections: 6,
        focusPoints: [
            """
            During stance one
            You stood correctly at the beginning,
            looked in the right direction.
            """
        ],
        isSaved: true
        
    )
}
