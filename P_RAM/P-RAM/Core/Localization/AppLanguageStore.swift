//
//  AppLanguageStore.swift
//  P-RAM
//
//  Created by Zehra Arslan on 20.09.2026.
//

import Foundation
import Observation

@Observable
final class AppLanguageStore {
    private let key = "appLanguage"

    var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: key)
        }
    }

    init() {
        let storedValue = UserDefaults.standard.string(forKey: key)
        self.language = AppLanguage(rawValue: storedValue ?? "") ?? .systemDefault
    }

    var locale: Locale? {
        language.locale
    }
}
