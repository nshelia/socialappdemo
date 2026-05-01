import SwiftUI

@main
struct SocialAppApp: App {
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            RootTabView(router: router)
        }
    }
}
