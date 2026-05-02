import SwiftUI

enum AppTheme {

    // MARK: - Layout

    enum Layout {
        static let cornerRadius: CGFloat = 20
        static let cornerRadiusSmall: CGFloat = 10
        static let pipCornerRadius: CGFloat = 12
        static let pipWidth: CGFloat = 110
    }

    // MARK: - Spacing

    enum Spacing {
        static let xxxs: CGFloat = 2
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 6
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let xxxl: CGFloat = 32
        static let huge: CGFloat = 40

        static let screenHorizontal: CGFloat = lg
    }

    // MARK: - Colors

    enum Colors {
        static let placeholder = Color(UIColor.quaternarySystemFill)
        static let secondaryPlaceholder = Color(UIColor.tertiarySystemFill)

        static let accent = Color.accentColor
        static let onAccent = Color.white

        static let badge = Color(UIColor.label)
        static let onBadge = Color(UIColor.systemBackground)

        static let buttonPrimary = Color(UIColor.label)
        static let onButtonPrimary = Color(UIColor.systemBackground)

        static let overlay = Color.black.opacity(0.85)
        static let onOverlay = Color.white
        static let overlayElement = Color.white.opacity(0.15)

        static let pipBorder = Color.black.opacity(0.4)
        static let shadow = Color.black.opacity(0.15)
        static let shadowMedium = Color.black.opacity(0.2)

        static let subtleFill = Color(UIColor.secondaryLabel).opacity(0.12)

        static let friendIndicator = Color.green

        enum Camera {
            static let background = Color.black
            static let foreground = Color.white

            static func foreground(opacity: Double) -> Color {
                Color.white.opacity(opacity)
            }
        }
    }

    // MARK: - Typography

    enum Typography {
        static let largeTitle = Font.title2.weight(.black)
        static let title = Font.title3.weight(.semibold)
        static let headline = Font.headline
        static let body = Font.subheadline
        static let bodyEmphasis = Font.subheadline.weight(.semibold)
        static let caption = Font.caption
        static let captionEmphasis = Font.caption.weight(.medium)
        static let badge = Font.caption2.weight(.medium)
        static let badgeBold = Font.caption2.weight(.bold)
        static let reaction = Font.callout
    }
}
