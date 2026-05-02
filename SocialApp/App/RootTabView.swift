import SwiftUI

struct RootTabView: View {
    @Bindable var router: AppRouter
    @State private var previousTab: AppRouter.AppTab = .home
    @State private var permissionManager = LocationPermissionManager()

    var body: some View {
        TabView(selection: cameraTabBinding) {
            Tab("Home", systemImage: "house.fill", value: .home) {
                HomeFeedView(router: router, permissionManager: permissionManager)
            }

            Tab("Friends", systemImage: "person.2.fill", value: .friends) {
                DiscoveryView()
            }

            Tab(value: .camera, role: nil) {
                Color.clear
            } label: {
                Image("camera.tab")
                    .accessibilityLabel("Take a photo")
            }

            Tab("Memories", systemImage: "photo.on.rectangle.angled", value: .memories) {
                MemoriesView()
            }

            Tab("Profile", systemImage: "person.fill", value: .profile) {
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
