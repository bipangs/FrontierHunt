//
//  JobDetailsProvider.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 20/12/26.
//

import Foundation


struct JobDetails{
    var company: String = ""
    var role: String = ""
    var hardSkills: [String] = []
    var softSkills: [String] = []
    var minYearsExperience: Int? = nil
    var processNotes: String = ""
    var linkType: LinkType = .other
    var resolvedLink: String? = nil
}

protocol JobDetailsProvider{
    func details(for link: String ) async throws -> JobDetails
}

struct ManualJobDetailsProvider: JobDetailsProvider {
    func details(for link: String ) async throws -> JobDetails{
        JobDetails(linkType: LinkType.detect(from: link))
    }
}
