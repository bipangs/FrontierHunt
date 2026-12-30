//
//  String+List.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 29/12/26.
//

import Foundation

extension String{
    var commaSeparatedList: [String]{
        split(separator: ",").map{
            $0.trimmingCharacters(in: .whitespaces)
        }.filter{!$0.isEmpty}
    }
}
