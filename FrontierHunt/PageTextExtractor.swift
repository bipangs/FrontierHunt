//
//  PageTextExtractor.swift
//  FrontierHunt
//
//  Created by Ignatius Ivan Wijaya on 29/12/26.
//

import Foundation
enum PageTextExtractor {
    
    static func title(from html: String) -> String? {
        guard let match = html.firstMatch(of: #/<title[^>]*>([\s\S]*?)</title>/#.ignoresCase()) else { return nil }
        return clean(String(match.1))
    }
    
    static func text(from html: String, limit: Int = 3000) -> String {
        var text = html
        text = text.replacing(#/<script[\s\S]*?</script>/#.ignoresCase(), with: " ")
        text = text.replacing(#/<style[\s\S]*?</style>/#.ignoresCase(), with: " ")
        text = text.replacing(#/<[^>]+>/#, with: " ")
        return String(clean(text).prefix(limit))
    }
    
    private static func clean(_ text: String) -> String {
        var result = text
        let entities = ["&amp;": "&", "&nbsp;": " ", "&lt": "<", "&gt": ">", "&quot;":"\"", "&#39":"'"]
        for (code, character) in entities {
            result = result.replacingOccurrences(of: code, with: character)
        }
        return result.replacing(#/\s+/#, with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
