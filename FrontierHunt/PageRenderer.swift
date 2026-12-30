//
//  PageRenderer.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 30/12/26.
//

import Foundation
import WebKit

struct RenderedPage {
    let url: URL
    let title: String
    let text: String
}

@MainActor
struct PageRenderer {
    func render(_ url:URL) async throws -> RenderedPage {
        let page = WebPage()
        
        for try await event in page.load(URLRequest(url: url)){
            if case .finished = event {break}
        }
        
        try await Task.sleep(for: .seconds(2))
        
        let finalURl = page.url ?? url
        let title = page.title
        
        var text = ""
        for attempt in 1...2{
            do{
                text = try await page.callJavaScript("return document.body ? document.body.innerText : ''") as? String ?? ""
                break
            } catch {
                print("Reading page text failed, attempt \(attempt):", error)
                try await Task.sleep(for: .seconds(1))
            }
        }
        return RenderedPage(url: finalURl, title: title, text: text)
        
//        let result = try await page.callJavaScript("""
//            return{
//                url: location.href
//                title: document.title
//                text: document.body ? document.body.innerText : ""
//            };            
//        """) as? [String: Any]
//        
//        let finalURL = (result?["url"] as? String).flatMap(URL.init(string:)) ?? url
//        return RenderedPage(url: finalURL, title: result?["title"] as? String ?? "", text: result?["text"] as? String ?? "")
    }
}


import Playgrounds

#Playground {
    let url = URL(string: "https://jobs.apple.com/en-us/details/200675982-3278/2027-apple-internship-information-systems-and-technology?team=STDNT")!
    let page = try await PageRenderer().render(url)
    let title = page.title
    let textLength = page.text.count
    let preview = String(page.text.prefix(300))
}
