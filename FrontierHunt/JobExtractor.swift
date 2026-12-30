//
//  JobExtractor.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 29/12/26.
//

import Foundation
import FoundationModels

@Generable
struct ExtractedJob {
    @Guide(description: "The Job title, for example iOS Engineer")
    var role: String?
    
    @Guide(description: "The company that is hiring")
    var company: String?
    
    @Guide(description: "Technical Skills the job asks for, as short names like Swift or SQL")
    var hardSkills: [String]
    
    @Guide(description: "Soft Skills the job asks for, like communication or teamwork")
    var softSkills: [String]
    
    @Guide(description: "Minimum years of experience required, or 0 if not mentioned, for example Fresh Graduate is 0 years or 1-3 years")
    var minYearsExperience: Int?
    
    @Guide(description: "A one sentence summary of the hiring process, or empty if not mentioned")
    var processNotes: String?
    
    
}

struct JobExtractor{
    static var isAvaiable: Bool{
        SystemLanguageModel.default.isAvailable
    }
    
    func extract(from pageText: String) async throws -> ExtractedJob {
        let session = LanguageModelSession(instructions: """
                                           You read job postings and pull out the facts. Only use information that appears in the text. Never invent skills, numbers, or company names.
                                           """)
        
        let response = try await session.respond(to: "Job posting:\n\(pageText)", generating: ExtractedJob.self, options: GenerationOptions(samplingMode: .greedy))
        return response.content
    }
}


import Playgrounds

#Playground {
    let text = "iOS Engineer at Bank Central Asia. Requirements: 2+ years of Swift and SwiftUI, experience with REST APIs, good communication and teamwork. Process: online test, then two interviews."
    let job = try await JobExtractor().extract(from: text)
}
