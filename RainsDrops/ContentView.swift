//
//  ContentView.swift
//  RainDrops
//
//  Created by Alessandro Moreno Lawadinata on 20/03/26.
//

import SwiftUI

struct ContentView: View {
    @State private var currentPage: AppPage = .welcome
    
    @State private var selectedPackage: NaturePackage = allPackages.randomElement()!
    
    enum AppPage{
        case welcome
        case rainTap
        case reveal
    }
    var body: some View {
        switch currentPage {
        case .welcome:
                    WelcomeView(onStart: {
                        selectedPackage = allPackages.randomElement()!
                        currentPage = .rainTap
                    })
                case .rainTap:
                    RainTapView(
                        onReveal: { currentPage = .reveal },
                        package: selectedPackage
                    )
                case .reveal:
                    RevealView(
                        onRestart: { currentPage = .welcome },
                        package: selectedPackage 
                    )
        }
    }
}

#Preview {
    ContentView()
}
