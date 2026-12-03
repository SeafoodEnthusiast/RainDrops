//
//  WelcomeView.swift
//  RainDrops
//
//  Created by Alessandro Moreno Lawadinata on 23/03/26.
//

import SwiftUI

struct WelcomeView: View {
    var onStart: () -> Void

    @State private var isAnimating = false
    @State private var appearAnimation = false

    var body: some View {
        ZStack {

      
            Image("rainy-morning")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

          
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.7)
                .ignoresSafeArea()

        
            Color(red: 0.6, green: 0.75, blue: 0.9)
                .opacity(0.15)
                .ignoresSafeArea()

   
            VStack(spacing: 0) {

                Spacer()

                // Icon
                Image(systemName: "cloud.rain.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.white)
                    .shadow(color: .white.opacity(0.4), radius: 20)
                    .scaleEffect(isAnimating ? 1.08 : 0.92)
                    .animation(
                        .easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                        value: isAnimating
                    )
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.1), value: appearAnimation)

                Spacer().frame(height: 28)

                // Judul
                Text("Rain Reveal")
                    .font(.system(size: 42, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.2), radius: 8)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.25), value: appearAnimation)

                Spacer().frame(height: 12)

                // Subjudul
                Text("Tap away the rain!")
                    .font(.system(size: 16, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .opacity(appearAnimation ? 1 : 0)
                    .offset(y: appearAnimation ? 0 : 20)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: appearAnimation)

                Spacer()

                // Tombol Liquid Glass
                Button(action: onStart) {
                    HStack(spacing: 10) {
                        Image(systemName: "hand.draw.fill")
                            .font(.system(size: 16))
                        Text("Tap to Start")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
                .opacity(appearAnimation ? 1 : 0)
                .scaleEffect(appearAnimation ? 1 : 0.8)
                .animation(.spring(duration: 0.6).delay(0.6), value: appearAnimation)

                Spacer().frame(height: 60)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            isAnimating = true
            appearAnimation = true
        }
    }
}

#Preview {
    WelcomeView(onStart: {})
}
