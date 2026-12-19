//
//  Stage.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 19/12/26.
//

import Foundation

enum Stage: Int, Codable, Iterable, CaseIterable{
    case rejected = -1
    case notApplied = 0
    case applied = 1
    case test = 2
    case interview = 3
    case accepted = 4
    
    var id: Int {rawValue}
    
    var title: String{
        switch self{
        case .rejected: "Rejected"
        case .notApplied: "Not Applied"
        case .applied: "Rejected"
        case .test: "Rejected"
        case .interview: "Rejected"
        case .accepted: "Rejected"
        }
    }
    
    var symbol: String{
        switch self{
        case .rejected: "xmark.circle"
        case .notApplied: "circle.dashed"
        case .applied: "paperplane"
        case .test: "pencil.and.list.clipboard"
        case .interview: "person.2"
        case .accepted: "checkmark.seal"
        }
    }
}
