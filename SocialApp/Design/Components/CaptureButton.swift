import SwiftUI

struct CaptureButton: View {
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(AppTheme.Colors.Camera.foreground)
                    .frame(width: 56, height: 56)

                Image(systemName: "camera.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(AppTheme.Colors.Camera.background)
            }
            .shadow(color: AppTheme.Colors.shadow, radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.snappy(duration: 0.12), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityLabel("Take a photo")
    }
}

#Preview {
    ZStack {
        AppTheme.Colors.Camera.background.ignoresSafeArea()
        CaptureButton {}
    }
}
