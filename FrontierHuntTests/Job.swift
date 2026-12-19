//
//  Job.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 19/12/26.
//

import Testing
import Foundation
import SwiftData
@testable import FrontierHunt

struct StageTests{
    @Test func acceptedFirstRejectedLast() {
        let stored = Stage.allCases.sorted {$0.rawValue > $1.rawValue}
        #expect(stored.first== .accepted)
        #expect(stored.last== .rejected)
    }
}




