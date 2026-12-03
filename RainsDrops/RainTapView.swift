//
//  RainTapView.swift
//  RainDrops
//
//  Created by Alessandro Moreno Lawadinata on 23/03/26.


import SwiftUI

struct TapPoint: Identifiable {
    let id = UUID()
    let position: CGPoint
    let radius: CGFloat
}

struct RainTapView: View {
    var onReveal: () -> Void

    var package: NaturePackage
    
    @State private var tapPoints: [TapPoint] = []
    @State private var hasStarted: Bool = false
    @State private var isRevealing: Bool = false
    @State private var lastPoint: CGPoint? = nil
    @State private var wipedZones: Set<String> = []
    private let zoneSize: CGFloat = 50
    @StateObject private var audioManager = AudioManager()
    
    private var topInset: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first?.safeAreaInsets.top ?? 0
    }

    var body: some View {
        ZStack {

            // LAYER 1
            Image(package.imageName)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            // LAYER 2
            ZStack {
                Image(package.imageName)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .blur(radius: 20)

                Color(red: 0.7, green: 0.82, blue: 0.95)
                    .opacity(0.45)
                    .ignoresSafeArea()
            }
            .mask(
                Canvas { context, size in
                    context.fill(
                        Path(CGRect(origin: .zero, size: size)),
                        with: .color(.white)
                    )

                    
                    for point in tapPoints {
                        let rect = CGRect(
                            x: point.position.x - point.radius,
                            y: point.position.y - point.radius,
                            width: point.radius * 2,
                            height: point.radius * 2
                        )
                        context.blendMode = .destinationOut
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(.white)
                        )
                    }
                }
                    .ignoresSafeArea()
            )
            

            // LAYER 3
            if !hasStarted {
                Text("Wipe the screen")
                    .font(.system(size: 24, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.4), radius: 6)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard !isRevealing else { return }
                    hasStarted = true
                    audioManager.playWipeSound()
                    
                    let currentPoint = value.location
                    if let last = lastPoint {
                        let dx = currentPoint.x - last.x
                        let dy = currentPoint.y - last.y
                        let distance = sqrt(dx*dx + dy*dy)
                        guard distance > 12 else { return }
                    }

                    lastPoint = currentPoint
                    let correctedPoint = CGPoint(
                        x: currentPoint.x,
                        y: currentPoint.y + topInset
                    )
                    addWipePoint(at: correctedPoint)
                }
        )
        .onAppear {
            audioManager.startRain()
        }
    }

    private func addWipePoint(at location: CGPoint) {
        let newPoint = TapPoint(position: location, radius: 40)
        tapPoints.append(newPoint)

        triggerHaptic()

        let screenBounds = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.screen.bounds ?? UIScreen.main.bounds
        let screenWidth = screenBounds.width
        let screenHeight = screenBounds.height


        let minX = Int((location.x - 40) / zoneSize)
        let maxX = Int((location.x + 40) / zoneSize)
        let minY = Int((location.y - 40) / zoneSize)
        let maxY = Int((location.y + 40) / zoneSize)

        for col in minX...maxX {
            for row in minY...maxY {
                guard col >= 0 && row >= 0 else { continue }
                let centerX = CGFloat(col) * zoneSize + zoneSize / 2
                let centerY = CGFloat(row) * zoneSize + zoneSize / 2
                let dx = centerX - location.x
                let dy = centerY - location.y

                if sqrt(dx*dx + dy*dy) <= 40 {
                    wipedZones.insert("\(col),\(row)")
                }
            }
        }

        let totalZones = Int(screenWidth / zoneSize) * Int(screenHeight / zoneSize)
        let coverage = Double(wipedZones.count) / Double(totalZones)

        print("Coverage zone: \(Int(coverage * 100))%") 

        if coverage >= 0.95 && !isRevealing {
            isRevealing = true
            audioManager.stopRain()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                onReveal()
            }
        }
    }

    private func triggerHaptic() {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
    }
}

#Preview {
    RainTapView(onReveal: {}, package: allPackages[0])
}
