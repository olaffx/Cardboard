//
//  OnboardingView.swift
//  Cardboard
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var page = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                TabView(selection: $page) {
                    onboardingPage(title: "Welcome to Cardboard!",
                                   text: "An iOS customization toolbox built on sandbox escapes.",
                                   symbol: "shippingbox").tag(0)
                    onboardingPage(title: "Features",
                                   text: "MobileGestalt tweaks, PosterBoard wallpapers, dialer themes, file browser, and more.",
                                   symbol: "sparkles").tag(1)
                    onboardingPage(title: "License & Credits",
                                   text: "GPL/AGPL components. Credits to lunginspector, skadz, forcequit, 0xjohnny, rooootdev, lostfnm, neonmodder123.",
                                   symbol: "doc.text").tag(2)
                }
                .tabViewStyle(.page)
                .frame(height: 320)

                Button(page == 2 ? "GET STARTED" : "NEXT") {
                    if page < 2 { page += 1 } else { hasOnboarded = true }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("WELCOME")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func onboardingPage(title: String, text: String, symbol: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: symbol).font(.system(size: 60)).foregroundStyle(.tint)
            Text(title).font(.title2.weight(.semibold))
            Text(text).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .padding()
    }
}
