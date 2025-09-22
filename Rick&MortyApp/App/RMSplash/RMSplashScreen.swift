//
//  RMSplashScreen.swift
//  Rick&MortyApp
//
//  Created by Alejandro Velasco on 20/09/25.
//

import SwiftUI

struct RMSplashScreenView: View {
    @State private var isAnimating = false
    @State private var navigateToMain = false
    @State private var particleOffsets: [CGSize] = Array(repeating: .zero, count: 20)
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.green, Color.yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .opacity(isAnimating ? 1 : 0)
                .animation(.easeIn(duration: 1.0), value: isAnimating)
            
            ForEach(0..<particleOffsets.count, id: \.self) { index in
                Circle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: CGFloat.random(in: 5...15), height: CGFloat.random(in: 5...15))
                    .offset(particleOffsets[index])
                    .animation(.easeInOut(duration: Double.random(in: 2...4)).repeatForever(autoreverses: true), value: particleOffsets[index])
            }
            
            VStack(spacing: 20) {
                Image("SplashImage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.2 : 0.5)
                    .opacity(isAnimating ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.6), value: isAnimating)
                
                Image("SplashLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 500, height: 130)
                    .opacity(isAnimating ? 1 : 0)
                    .scaleEffect(isAnimating ? 1 : 0.8)
                    .animation(
                        .interpolatingSpring(stiffness: 70, damping: 7)
                        .delay(0.5),
                        value: isAnimating
                    )
            }
        }
        .onAppear {
            isAnimating = true
            for i in 0..<particleOffsets.count {
                particleOffsets[i] = CGSize(width: CGFloat.random(in: -150...150), height: CGFloat.random(in: -300...300))
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
                navigateToMain = true
            }
        }
        .fullScreenCover(isPresented: $navigateToMain) {
            MainTabView()
        }
    }
}
