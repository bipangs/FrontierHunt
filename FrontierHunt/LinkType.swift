//
//  LinkType.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 19/12/26.
//

import Foundation


enum LinkType: String, Codable, CaseIterable{
    case jobPost
    case form
    case other
    
    static func detect(from urlString: String) -> LinkType{
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let host = url.host()?.lowercased()
                else {return .other}
        let path = url.path().lowercased()
        
        if host == "forms.gle" {return .form}
        
        if host.hasSuffix("google.com") && path.hasPrefix("/forms"){return .form}
        if host.hasSuffix("typeform.com") || host.hasSuffix("forms.office.com") {return .form}
        
        let jobHosts = ["linkedin.com", "jobstreet.co.id", "glints.com", "kalibrr.com", "indeed.com"]
        
        if jobHosts.contains(where: {host == $0 || host.hasSuffix("."+$0)}) {return .jobPost}
        if path.contains("/jobs") || path.contains("/career") || path.contains("/careers") {return .jobPost}
        
        let jobPrefixes = ["jobs.", "career.", "careers."]
        if jobPrefixes.contains(where: {host.hasPrefix($0)}) {return .jobPost}
        
        return .other
    }
}
