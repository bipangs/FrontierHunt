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
//
//@MainActor
//struct JobTests {
//    let container
//}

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
