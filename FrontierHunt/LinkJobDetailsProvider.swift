//
//  LinkJobDetailsProvider.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 29/12/26.
//

import Foundation
import Playgrounds

enum ProviderError:LocalizedError{
    case invalidLink
    case pageUnavailable
    
    var errorDescription: String?{
        switch self {
        case .invalidLink: "That doesn't looked like a valid link."
        case .pageUnavailable: "Couldn't open this page. you can fill in the details."
        }
    }
}

struct LinkJobDetailsProvider: JobDetailsProvider{
    
    func details(for link:String) async throws -> JobDetails {
        let trimmed = link.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), url.scheme?.hasPrefix("http") == true else { throw ProviderError.invalidLink }
        
        var request = URLRequest(url: url)
        request.setValue("Mozzila/5.0 (Iphone; CPU iPhone OS 26_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Mobile/15E148 Safari604.1", forHTTPHeaderField: "User-Agent")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            throw ProviderError.pageUnavailable
        }
        
        let html = String(decoding: data, as: UTF8.self)
        return try await details(fromHTML: html, link: trimmed)
    }
    
    
    func details(fromHTML html: String, link: String) async throws -> JobDetails{
        let title = PageTextExtractor.title(from: html) ?? ""
        let text = PageTextExtractor.text(from: html)
        
        var details = JobDetails(linkType: LinkType.detect(from: link))
        
        if details.linkType == .form{
            details.company = title
            return details
        }
        
        
        guard JobExtractor.isAvaiable, !text.isEmpty else{
            details.role = title
            return details
        }
        
        let job = try await JobExtractor().extract(from: text)
        details.role = job.role
        details.company = job.company
        details.hardSkills = job.hardSkills
        details.softSkills = job.softSkills
        details.minYearsExperience = job.minYearsExperience
        details.processNotes = job.processNotes
        return details
    }
}


#Playground {
    let details = try await LinkJobDetailsProvider().details(for: "https://karir.polytron.co.id/Karir_detil/pekerjaan/19/886")
}
