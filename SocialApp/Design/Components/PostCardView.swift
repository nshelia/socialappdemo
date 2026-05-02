import SwiftUI

struct PostCardView: View {
    let post: Post

    @State private var showFrontCamera = true

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PostCardHeader(post: post)
            photoContainer
            PostCardFooter(post: post)
        }
        .padding(.bottom, AppTheme.Spacing.sm)
        .accessibilityElement(children: .contain)
    }

    private var photoContainer: some View {
        ZStack(alignment: .topLeading) {
            mainImage

            pipImage
                .padding(AppTheme.Spacing.md)

            if let location = post.location {
                locationBadge(location)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(AppTheme.Spacing.md)
            }
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .clipShape(.rect(cornerRadius: AppTheme.Layout.cornerRadius))
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        .accessibilityLabel(photoAccessibilityLabel)
    }

    private var mainImage: some View {
        CachedAsyncImage(url: showFrontCamera ? post.frontImageURL : post.backImageURL) { phase in
            if case .success(let image) = phase {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(AppTheme.Colors.placeholder)
                    .overlay { ProgressView().tint(.secondary) }
            }
        }
    }

    private var pipImage: some View {
        let pipHeight = AppTheme.Layout.pipWidth * 4 / 3

        return CachedAsyncImage(url: showFrontCamera ? post.backImageURL : post.frontImageURL) { phase in
            if case .success(let image) = phase {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: AppTheme.Layout.pipWidth, height: pipHeight)
                    .clipped()
            } else {
                Rectangle()
                    .fill(AppTheme.Colors.secondaryPlaceholder)
                    .frame(width: AppTheme.Layout.pipWidth, height: pipHeight)
            }
        }
        .frame(width: AppTheme.Layout.pipWidth, height: pipHeight)
        .clipShape(.rect(cornerRadius: AppTheme.Layout.pipCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Layout.pipCornerRadius)
                .stroke(AppTheme.Colors.pipBorder, lineWidth: 1.5)
        )
        .shadow(color: AppTheme.Colors.shadowMedium, radius: 4, y: 2)
        .onTapGesture {
            withAnimation(.snappy(duration: 0.3)) {
                showFrontCamera.toggle()
            }
        }
        .accessibilityLabel("Switch camera view")
        .accessibilityAddTraits(.isButton)
    }

    private func locationBadge(_ location: String) -> some View {
        HStack(spacing: AppTheme.Spacing.xxs) {
            Image(systemName: "location.fill")
                .font(AppTheme.Typography.badge)
            Text(location)
                .font(AppTheme.Typography.badge)
        }
        .foregroundStyle(AppTheme.Colors.onOverlay)
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, AppTheme.Spacing.xxs)
        .background(.ultraThinMaterial, in: Capsule())
        .accessibilityLabel("Posted from \(location)")
    }

    private var photoAccessibilityLabel: String {
        var label = "Photo by \(post.author.displayName)"
        if let location = post.location {
            label += " at \(location)"
        }
        return label
    }
}

// MARK: - Header

private struct PostCardHeader: View {
    let post: Post

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md - 2) {
            AvatarView(url: post.author.avatarURL)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xxxs) {
                Text(post.author.displayName)
                    .font(AppTheme.Typography.bodyEmphasis)

                HStack(spacing: AppTheme.Spacing.xxs) {
                    Text(post.postedAt.timeAgoShort)
                        .foregroundStyle(.secondary)

                    if post.isLate {
                        lateBadge
                    }
                }
                .font(AppTheme.Typography.caption)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
                    .frame(width: AppTheme.Spacing.xxxl, height: AppTheme.Spacing.xxxl)
            }
            .accessibilityLabel("More options for \(post.author.displayName)'s post")
        }
        .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
        .padding(.vertical, AppTheme.Spacing.sm)
    }

    private var lateBadge: some View {
        Text("late")
            .font(AppTheme.Typography.badge)
            .foregroundStyle(.secondary)
            .padding(.horizontal, AppTheme.Spacing.xs)
            .padding(.vertical, 1)
            .background(AppTheme.Colors.subtleFill, in: Capsule())
    }
}

// MARK: - Footer

private struct PostCardFooter: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xxs) {
            if let caption = post.caption {
                Text(caption)
                    .font(AppTheme.Typography.body)
                    .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
                    .padding(.top, AppTheme.Spacing.xs)
            }

            HStack {
                reactionsRow
                Spacer()
                if post.commentCount > 0 {
                    Label("\(post.commentCount)", systemImage: "bubble.right")
                        .font(AppTheme.Typography.body)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("\(post.commentCount) comments")
                }
            }
            .padding(.horizontal, AppTheme.Spacing.screenHorizontal)
            .padding(.top, post.caption == nil ? AppTheme.Spacing.xs : AppTheme.Spacing.xxxs)
        }
    }

    private var reactionsRow: some View {
        HStack(spacing: -6) {
            if post.reactions.isEmpty {
                Image(systemName: "face.smiling")
                    .font(.title3)
                    .foregroundStyle(.tertiary)
                    .accessibilityLabel("No reactions yet")
            } else {
                ForEach(post.reactions.prefix(5)) { reaction in
                    Text(reaction.emoji)
                        .font(AppTheme.Typography.reaction)
                        .frame(width: 28, height: 28)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(post.reactions.count) reactions")
            }
        }
    }
}
