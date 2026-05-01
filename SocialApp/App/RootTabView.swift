import SwiftUI

struct RootTabView: View {
    @Bindable var router: AppRouter
    @State private var previousTab: AppRouter.AppTab = .home

    var body: some View {
        TabView(selection: cameraTabBinding) {
            Tab("Home", systemImage: "house.fill", value: .home) {
                HomeFeedView(router: router)
            }

            Tab("Friends", systemImage: "person.2.fill", value: .friends) {
                DiscoveryView()
            }

            Tab(value: .camera, role: nil) {
                Color.clear
            } label: {
                Image("camera.tab")
            }

            Tab("Memories", systemImage: "square.grid.2x2.fill", value: .memories) {
                ChatListView()
            }

            Tab("Profile", systemImage: "person.crop.circle.fill", value: .profile) {
                ProfileView()
            }
        }
        .tint(.white)
        .tabBarMinimizeBehavior(.never)
        .fullScreenCover(isPresented: $router.showCamera) {
            CameraView()
        }
    }

    private var cameraTabBinding: Binding<AppRouter.AppTab> {
        Binding {
            router.selectedTab
        } set: { newTab in
            if newTab == .camera {
                router.showCamera = true
            } else {
                previousTab = newTab
                router.selectedTab = newTab
            }
        }
    }
}

#Preview {
    RootTabView(router: AppRouter())
}
