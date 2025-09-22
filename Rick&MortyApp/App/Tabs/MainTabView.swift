//
//  MainTabView.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var authViewModel = RMAuthViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RMCharactersListView()
                .tabItem {
                    Label("Characters", systemImage: "list.clipboard")
                }
                .tag(0)
            
            ProtectedFavoritesView(authViewModel: authViewModel)
                .tabItem {
                    Label("Favorites", systemImage: "star.fill")
                }
                .tag(1)
        }
    }
}

struct ProtectedFavoritesView: View {
    @ObservedObject var authViewModel: RMAuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                NavigationStack {
                    RMFavoritesView()
                }
            } else if authViewModel.isAuthenticating {
                ProgressView("Autenticando")
            } else {
                ProgressView("Autenticando")
                    .onAppear {
                        authViewModel.authenticate()
                    }
            }
        }
    }
}
