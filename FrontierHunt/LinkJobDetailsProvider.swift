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
        
        let page: RenderedPage
        do{
            page = try await PageRenderer().render(url)
        } catch {
            throw ProviderError.pageUnavailable
        }
        
        var details = try await details(fromText: page.text, title: page.title, link: page.url.absoluteString)
        details.resolvedLink = page.url.absoluteString
        return details
    }
    
    func details(fromText rawText: String, title: String, link: String) async throws -> JobDetails {
        let text = PageTextExtractor.text(from: rawText)
        var details = JobDetails(linkType: LinkType.detect(from: link))
        
        if details.linkType == .form{
            details.company = title
            return details
        }
        guard JobExtractor.isAvaiable, text.count >= 200 else {
            details.role = title
            return details
        }
        
        let job = try await JobExtractor().extract(from: text)
        let source = (text + " " + title).lowercased()
        
        
        if let role = job.role, source.contains(role.lowercased()){
            details.role = role
        } else {
            details.role = title
        }
        
        if let company = job.company, source.contains(company.lowercased()){
            details.company = company
        }
        
        details.hardSkills = job.hardSkills.filter{ source.contains($0.lowercased())}
        details.softSkills = job.softSkills
        details.minYearsExperience = job.minYearsExperience.flatMap{ $0 > 0 ? $0 : nil}
        details.processNotes = job.processNotes ?? ""
        return details
    }
}

#Playground {
    let details = try await LinkJobDetailsProvider().details(for: "https://karir.polytron.co.id/Karir_detil/pekerjaan/19/886")
}
