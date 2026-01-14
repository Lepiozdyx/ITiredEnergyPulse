import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            // Background: Blurred LaunchIcon
            GeometryReader { geometry in
                Image("LaunchIcon")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .blur(radius: 20)
                    .overlay(Color.black.opacity(0.4))
            }
            .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Centered Lightning Icon
                Image("LightningIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 180)
                    .shadow(color: DesignSystem.Colors.yellow.opacity(0.5), radius: 30)
                
                // Loading Indicator
                ProgressView()
                    .tint(DesignSystem.Colors.yellow)
                    .scaleEffect(1.5)
                
                Spacer()
            }
        }
    }
}

