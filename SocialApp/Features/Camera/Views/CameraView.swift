import SwiftUI

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var flashEnabled = false
    @State private var isFrontCamera = true
    @State private var shutterPressed = false

    var body: some View {
        ZStack {
            AppTheme.Colors.Camera.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer()
                viewfinder
                Spacer()
                bottomControls
            }
        }
        .statusBarHidden()
        .preferredColorScheme(.dark)
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.medium))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Close camera")

            Spacer()

            Button {
                flashEnabled.toggle()
            } label: {
                Image(systemName: flashEnabled ? "bolt.fill" : "bolt.slash")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .sensoryFeedback(.selection, trigger: flashEnabled)
            .accessibilityLabel(flashEnabled ? "Flash on" : "Flash off")
        }
        .foregroundStyle(AppTheme.Colors.Camera.foreground)
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.top, AppTheme.Spacing.sm)
    }

    private var viewfinder: some View {
        RoundedRectangle(cornerRadius: AppTheme.Layout.cornerRadius)
            .fill(AppTheme.Colors.Camera.foreground(opacity: 0.06))
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay {
                Image(systemName: "viewfinder")
                    .font(.system(size: 56, weight: .ultraLight))
                    .foregroundStyle(AppTheme.Colors.Camera.foreground(opacity: 0.2))
            }
            .overlay(alignment: .topLeading) {
                pipPlaceholder
                    .padding(AppTheme.Spacing.md)
            }
            .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
            .accessibilityLabel("Camera viewfinder")
    }

    private var pipPlaceholder: some View {
        RoundedRectangle(cornerRadius: AppTheme.Layout.pipCornerRadius)
            .fill(AppTheme.Colors.Camera.foreground(opacity: 0.08))
            .frame(width: AppTheme.Layout.pipWidth, height: AppTheme.Layout.pipWidth * 4 / 3)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Layout.pipCornerRadius)
                    .stroke(AppTheme.Colors.Camera.foreground(opacity: 0.15), lineWidth: 1)
            )
    }

    private var bottomControls: some View {
        HStack(alignment: .center) {
            RoundedRectangle(cornerRadius: AppTheme.Spacing.sm)
                .fill(AppTheme.Colors.Camera.foreground(opacity: 0.1))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(AppTheme.Colors.Camera.foreground(opacity: 0.5))
                }
                .accessibilityLabel("Photo library")

            Spacer()

            shutterButton

            Spacer()

            Button {
                withAnimation(.snappy(duration: 0.3)) {
                    isFrontCamera.toggle()
                }
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title2)
                    .foregroundStyle(AppTheme.Colors.Camera.foreground)
                    .frame(width: 44, height: 44)
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: isFrontCamera)
            .accessibilityLabel("Flip camera")
        }
        .padding(.horizontal, AppTheme.Spacing.huge)
        .padding(.bottom, AppTheme.Spacing.xxxl)
    }

    private var shutterButton: some View {
        Button {
            shutterPressed.toggle()
        } label: {
            ZStack {
                Circle()
                    .stroke(AppTheme.Colors.Camera.foreground, lineWidth: 4)
                    .frame(width: 72, height: 72)
                Circle()
                    .fill(AppTheme.Colors.Camera.foreground)
                    .frame(width: 60, height: 60)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(shutterPressed ? 0.88 : 1.0)
        .animation(.snappy(duration: 0.12), value: shutterPressed)
        .sensoryFeedback(.impact(weight: .medium), trigger: shutterPressed)
        .accessibilityLabel("Take a photo")
    }
}

#Preview {
    CameraView()
}
