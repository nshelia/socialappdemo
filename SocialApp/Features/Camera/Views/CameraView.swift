import SwiftUI

struct CameraView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var flashEnabled = false
    @State private var isFrontCamera = true
    @State private var shutterPressed = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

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

            Spacer()

            Button {
                flashEnabled.toggle()
            } label: {
                Image(systemName: flashEnabled ? "bolt.fill" : "bolt.slash")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .sensoryFeedback(.selection, trigger: flashEnabled)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var viewfinder: some View {
        RoundedRectangle(cornerRadius: AppTheme.cornerRadius)
            .fill(.white.opacity(0.06))
            .aspectRatio(3 / 4, contentMode: .fit)
            .overlay {
                Image(systemName: "viewfinder")
                    .font(.system(size: 56, weight: .ultraLight))
                    .foregroundStyle(.white.opacity(0.2))
            }
            .overlay(alignment: .topLeading) {
                pipPlaceholder
                    .padding(12)
            }
            .padding(.horizontal, 16)
    }

    private var pipPlaceholder: some View {
        RoundedRectangle(cornerRadius: AppTheme.pipCornerRadius)
            .fill(.white.opacity(0.08))
            .frame(width: AppTheme.pipWidth, height: AppTheme.pipWidth * 4 / 3)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.pipCornerRadius)
                    .stroke(.white.opacity(0.15), lineWidth: 1)
            )
    }

    private var bottomControls: some View {
        HStack(alignment: .center) {
            RoundedRectangle(cornerRadius: 8)
                .fill(.white.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: "photo")
                        .foregroundStyle(.white.opacity(0.5))
                }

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
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .sensoryFeedback(.impact(flexibility: .soft), trigger: isFrontCamera)
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 32)
    }

    private var shutterButton: some View {
        Button {
            shutterPressed.toggle()
        } label: {
            ZStack {
                Circle()
                    .stroke(.white, lineWidth: 4)
                    .frame(width: 72, height: 72)
                Circle()
                    .fill(.white)
                    .frame(width: 60, height: 60)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(shutterPressed ? 0.88 : 1.0)
        .animation(.snappy(duration: 0.12), value: shutterPressed)
        .sensoryFeedback(.impact(weight: .medium), trigger: shutterPressed)
    }
}

#Preview {
    CameraView()
}
