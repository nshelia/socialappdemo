import SwiftUI

struct CachedAsyncImage<Content: View>: View {
    let url: URL?
    @ViewBuilder let content: (AsyncImagePhase) -> Content

    @State private var phase: AsyncImagePhase = .empty
    @State private var didAnimate = false

    var body: some View {
        content(phase)
            .opacity(didAnimate ? 1 : 0)
            .task(id: url) {
                await load()
            }
    }

    private func load() async {
        guard let url else {
            phase = .empty
            didAnimate = true
            return
        }

        if let cached = ImageCache.shared[url] {
            phase = .success(Image(uiImage: cached))
            didAnimate = true
            return
        }

        do {
            let (data, _) = try await ImageCache.session.data(from: url)
            if let uiImage = UIImage(data: data) {
                ImageCache.shared[url] = uiImage
                phase = .success(Image(uiImage: uiImage))
                withAnimation(.easeIn(duration: 0.3)) {
                    didAnimate = true
                }
            }
        } catch {
            phase = .failure(error)
            didAnimate = true
        }
    }
}
