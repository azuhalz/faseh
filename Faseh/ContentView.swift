//
//  ContentView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct ContentView: View {
    @State private var authViewModel = AuthViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if authViewModel.isLoading {
                    ProgressView()
                        .tint(Color("PrimaryBlue"))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color("AppBackground"))
                } else if authViewModel.isAuthenticated {
                    HomeView()
                } else {
                    LoginView()
                }
            }
        }
        .id(authViewModel.isAuthenticated)
        .environment(authViewModel)
    }
}

#Preview {
    ContentView()
}
