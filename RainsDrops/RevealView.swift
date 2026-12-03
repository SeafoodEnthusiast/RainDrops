//
//  RevealView.swift
//  RainDrops
//
//  Created by Alessandro Moreno Lawadinata on 23/03/26.
//

import SwiftUI

struct RevealView: View{
    var onRestart: () -> Void
    var package: NaturePackage
    
    @State private var showContent = false
    @StateObject private var audioManager = AudioManager()
    var body: some View {
        ZStack {
            // Layer 1
            Image(package.imageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            // Layer 2
            Color.black.opacity(0.2)
                .ignoresSafeArea()
            // Layer 3
            VStack{
                Spacer()
                        .frame(height: 280)
                VStack(spacing: 10){
                    Text(package.quote)
                        .padding(.vertical, 32)
                        .padding(.horizontal, 24)
                        .font(.system(size: 30, design: .rounded))
                        .foregroundStyle(.white.opacity(0.85))
                        .shadow(color: .black.opacity(0.8), radius: 8)
                        .shadow(color: .black.opacity(0.8), radius: 16)
                        .opacity(showContent ? 1.0 : 0.0)
                        .offset(y: showContent ? 0 : 20)
                        .animation(.easeOut(duration: 0.7).delay(0.35), value: showContent)
                }
                
                
                Spacer()
                
            
                Button(action: onRestart) {
                    HStack(spacing: 10) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 15))
                        Text("Try Again")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .glassEffect(.regular.interactive(), in: Capsule())
                }
                .opacity(showContent ? 1.0 : 0.0)
                .scaleEffect(showContent ? 1.0 : 0.8)
                .animation(.spring(duration: 0.6).delay(0.5), value: showContent)
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            withAnimation(.spring(duration: 0.6)) {
                showContent = true
            }
            audioManager.playFanfare(maxDuration: 4.0)
        }
    }
    
}


#Preview {
    RainTapView(onReveal: {}, package: allPackages[0])
}
