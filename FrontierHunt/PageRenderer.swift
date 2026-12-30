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
        
        let result = try await page.callJavaScript("""
            return{
                url: location.href
                title: document.title
                text: document.body ? document.body.innerText : ""
            };            
        """) as? [String: Any]
        
        let finalURL = (result?["url"] as? String).flatMap(URL.init(string:)) ?? url
        return RenderedPage(url: finalURL, title: result?["title"] as? String ?? "", text: result?["text"] as? String ?? "")
    }
}
