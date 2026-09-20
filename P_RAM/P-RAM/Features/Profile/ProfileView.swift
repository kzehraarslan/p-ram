//
//  ProfileView.swift
//  P-RAM
//
//  Created by Zehra Arslan on 16.09.2026.
//

import SwiftUI

struct ProfileView: View {
    @Environment(AppLanguageStore.self) private var languageStore

    var body: some View {
        @Bindable var languageStore = languageStore

        NavigationStack {
            Form {
                Section("Language") {
                    Picker("Language", selection: $languageStore.language) {
                        Text("System Default")
                            .tag(AppLanguage.systemDefault)

                        Text("Turkish")
                            .tag(AppLanguage.turkish)

                        Text("English")
                            .tag(AppLanguage.english)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}
