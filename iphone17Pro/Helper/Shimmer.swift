import SwiftUI

struct PulseShimmer: ViewModifier {
    @State private var opacity: Double = 0.3

    func body(content: Content) -> some View {
        content
            .overlay(
                content
                    .foregroundColor(.white)
                    .opacity(opacity)
            )
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 1.0)
                        .repeatForever(autoreverses: true)
                ) {
                    opacity = 0.6
                }
            }
    }
}

extension View {
    func pulseShimmer() -> some View {
        self.modifier(PulseShimmer())
    }
}

// Skeleton ile kullanımı
struct SkeletonModifier: ViewModifier {
    let isLoading: Bool
    func body(content: Content) -> some View {
        if isLoading {
            content
                .redacted(reason: .placeholder)
                .pulseShimmer()
        } else {
            content
        }
    }
}

extension View {
    func skeleton(_ isLoading: Bool) -> some View {
        self.modifier(SkeletonModifier(isLoading: isLoading))
    }
}
