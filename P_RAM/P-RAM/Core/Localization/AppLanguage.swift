//
//  AppLanguage.swift
//  P-RAM
//
//  Created by Zehra Arslan on 20.09.2026.
//

import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case systemDefault = "system"
    case turkish = "tr"
    case english = "en"

    var id: String {
        rawValue
    }

    var locale: Locale? {
        switch self {
        case .systemDefault:
            nil
        case .turkish:
            Locale(identifier: "tr")
        case .english:
            Locale(identifier: "en")
        }
    }
}
