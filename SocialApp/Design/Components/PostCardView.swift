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
        .padding(.bottom, 8)
    }

    private var photoContainer: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = width * 4 / 3

            ZStack(alignment: .topLeading) {
                mainImage(width: width, height: height)

                pipImage
                    .padding(12)

                if let location = post.location {
                    locationBadge(location)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                        .padding(12)
                }
            }
            .frame(width: width, height: height)
            .clipShape(.rect(cornerRadius: AppTheme.cornerRadius))
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .padding(.horizontal, 16)
    }

    private func mainImage(width: CGFloat, height: CGFloat) -> some View {
        AsyncImage(url: showFrontCamera ? post.frontImageURL : post.backImageURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                Rectangle()
                    .fill(.quaternary)
                    .frame(width: width, height: height)
                    .overlay { ProgressView().tint(.secondary) }
            }
        }
    }

    private var pipImage: some View {
        let pipHeight = AppTheme.pipWidth * 4 / 3

        return AsyncImage(url: showFrontCamera ? post.backImageURL : post.frontImageURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: AppTheme.pipWidth, height: pipHeight)
                    .clipped()
            } else {
                Rectangle()
                    .fill(.tertiary)
                    .frame(width: AppTheme.pipWidth, height: pipHeight)
            }
        }
        .clipShape(.rect(cornerRadius: AppTheme.pipCornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.pipCornerRadius)
                .stroke(.black.opacity(0.4), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.2), radius: 4, y: 2)
        .onTapGesture {
            withAnimation(.snappy(duration: 0.3)) {
                showFrontCamera.toggle()
            }
        }
    }

    private func locationBadge(_ location: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "location.fill")
                .font(.caption2)
            Text(location)
                .font(.caption2.weight(.medium))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

// MARK: - Header

private struct PostCardHeader: View {
    let post: Post

    var body: some View {
        HStack(spacing: 10) {
            AvatarView(url: post.author.avatarURL)

            VStack(alignment: .leading, spacing: 2) {
                Text(post.author.displayName)
                    .font(.subheadline.weight(.semibold))

                HStack(spacing: 4) {
                    Text(post.postedAt.timeAgoShort)
                        .foregroundStyle(.secondary)

                    if post.isLate {
                        lateBadge
                    }
                }
                .font(.caption)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
                    .frame(width: 32, height: 32)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var lateBadge: some View {
        Text("late")
            .font(.caption2.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 1)
            .background(.secondary.opacity(0.12), in: Capsule())
    }
}

// MARK: - Footer

private struct PostCardFooter: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let caption = post.caption {
                Text(caption)
                    .font(.subheadline)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
            }

            HStack {
                reactionsRow
                Spacer()
                if post.commentCount > 0 {
                    Label("\(post.commentCount)", systemImage: "bubble.right")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, post.caption == nil ? 6 : 2)
        }
    }

    private var reactionsRow: some View {
        HStack(spacing: -6) {
            if post.reactions.isEmpty {
                Image(systemName: "face.smiling")
                    .font(.title3)
                    .foregroundStyle(.tertiary)
            } else {
                ForEach(post.reactions.prefix(5)) { reaction in
                    Text(reaction.emoji)
                        .font(.callout)
                        .frame(width: 28, height: 28)
                        .background(.ultraThinMaterial, in: Circle())
                }
            }
        }
    }
}
