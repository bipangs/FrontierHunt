//
//  FrontierHuntTests.swift
//  FrontierHuntTests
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
        #expect(stored.first == .accepted)
        #expect(stored.last == .rejected)
    }
}

struct LinkTypeTests{
    @Test(arguments: zip(
        [
            "https://forms.gle/abc123",
            "https://docs.google.com/forms/d/e/xyz/viewform",
            "https://www.linkedin.com/jobs/view/12345",
            "https://jobs.apple.com/en-us/details/123",
            "https://career.grab.com/job/456",
            "https://example.com",
            "not a link"
        ],
        [LinkType.form, .form, .jobPost, .jobPost, .jobPost, .other, .other]
    ))
    func detectsLinkType(link: String, expected: LinkType){
        #expect(LinkType.detect(from: link) == expected)
    }
}

@MainActor
struct JobTests {
    let container: ModelContainer
    
    init() throws {
        let schema = Schema(versionedSchema: SchemaV2.self)
        container = try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        )
    }
    
    @Test func movingStageRecordsAStep() {
        let job = Job(company: "BCA", role: "iOS Engineer")
        container.mainContext.insert(job)
        
        job.move(to: .applied)
        job.move(to: .interview, note: "HR call")
        
        #expect(job.stage == .interview)
        #expect(job.steps?.count == 2)
        #expect(job.sortedSteps.last?.note == "HR call")
    }
    
    @Test func applyNeverOverwritesWithEmptyValues() {
        let job = Job(company: "BCA", role: "iOS Engineer")
        container.mainContext.insert(job)
        
        job.apply(JobDetails(company: "", role: "Senior iOS Engineer", linkType: .jobPost))
        
        #expect(job.company == "BCA")
        #expect(job.role == "Senior iOS Engineer")
    }
    
    @Test(arguments: Stage.allCases)
    func stageRoundTrips(stage: Stage) {
        let job = Job(company: "BCA")
        container.mainContext.insert(job)
        job.stage = stage
        #expect(job.stage == stage)
    }
    
    @Test func deleteCVProfileAlsoCVEntries(){
        let profile = CVProfile(fullName: "Ivan", headline: "iOS Engineer", summary: "I love coding using swift", skills: ["Swift", "SwiftUI"])
        profile.entries = [CVEntry(kind: .experience, title: "iOS Engineer", organization: "Apple", startDate: Date(), bulletPoints: ["Making an app"])]
        
        #expect(try container.mainContext.fetchCount(FetchDescriptor<CVEntry>())==1)
        
        container.mainContext.delete(profile)
        try container.mainContext.save()

        #expect(try container.mainContext.fetchCount(FetchDescriptor<CVEntry>())==0)
        
        
    }
}

struct PageTextExtractorTests{
    @Test func scriptTags() {
        #expect(PageTextExtractor.text(from: "<p>Hello <b>World</b></p>") == "Hello World")
    }
    
    @Test func removesScriptsandStyles(){
        let html = "<script>var a = 1 </script><style>p{}</style><p>iOS Engineer</p>"
        #expect(PageTextExtractor.text(from: html) == "iOS Engineer")
    }
    
    @Test func decodesEntities(){
        #expect(PageTextExtractor.text(from: "R&amp;D&nbsp;team") == "R&D team")
    }
    
    @Test func respectsLimit() {
        let long = String (repeating: "a", count: 5000)
        #expect(PageTextExtractor.text(from: long, limit: 100).count <= 100)
    }
    
    @Test func readsTitle() {
        #expect(PageTextExtractor.text(from: "<title>iOS Engineer at BCA</title>") == "iOS Engineer at BCA")
    }
}

struct StringListTests {
    @Test func splitAndtrims(){
        #expect("Swift, SwiftUI, SQL".commaSeparatedList == ["Swift", "SwiftUI", "SQL"])
    }
    
    @Test func dropEmptyParts(){
        #expect("Swift,, ,".commaSeparatedList == ["Swift"])
    }
    
    @Test func emptyTextGivesEmptyList(){
        #expect("".commaSeparatedList.isEmpty)
    }
}

struct LinkJobDetailsProviderTests {
    let provider = LinkJobDetailsProvider()
    
    @Test func rejectsInvalidLink() async {
        await #expect(throws: ProviderError.invalidLink){
            try await provider.details(for: "not a link")
        }
    }
    
    @Test func formUsesTitleAsCompany() async throws {
        let details = try await provider.details(
            fromText: "",
            title: "BCA Job Fair Registration",
            link: "https://forms.gle/abc123"
        )
        #expect(details.linkType == .form)
        #expect(details.company == "BCA Job Fair Registration")
    }
    
    @Test func shortPageFallsBackToTitle() async throws {
        let details = try await provider.details(
            fromText: "Apply now",
            title: "Astra Graduate Development Program",
            link: "https://example.com/careers/agdp"
        )
        #expect(details.role == "Astra Graduate Development Program")
        #expect(details.hardSkills.isEmpty)
    }
}
