import SwiftUI

extension View {
    func scrollHidesContent(
        isVisible: Binding<Bool>,
        showThreshold: CGFloat = -60,
        hideThreshold: CGFloat = 50
    ) -> some View {
        modifier(ScrollHideModifier(
            isVisible: isVisible,
            showThreshold: showThreshold,
            hideThreshold: hideThreshold
        ))
    }
}

private struct ScrollHideModifier: ViewModifier {
    @Binding var isVisible: Bool
    let showThreshold: CGFloat
    let hideThreshold: CGFloat

    @State private var lastScrollOffset: CGFloat = 0
    @State private var accumulatedScroll: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { _, scrolled in
                let delta = scrolled - lastScrollOffset
                lastScrollOffset = scrolled

                guard abs(delta) > 0.5, abs(delta) < 50 else { return }

                if scrolled < 5 {
                    if !isVisible {
                        withAnimation(.easeInOut(duration: 0.2)) { isVisible = true }
                        accumulatedScroll = 0
                    }
                    return
                }

                if (delta > 0 && accumulatedScroll < 0) || (delta < 0 && accumulatedScroll > 0) {
                    accumulatedScroll = 0
                }
                accumulatedScroll += delta

                if isVisible && accumulatedScroll > hideThreshold {
                    accumulatedScroll = 0
                    withAnimation(.easeInOut(duration: 0.2)) { isVisible = false }
                } else if !isVisible && accumulatedScroll < showThreshold {
                    accumulatedScroll = 0
                    withAnimation(.easeInOut(duration: 0.2)) { isVisible = true }
                }
            }
    }
}
