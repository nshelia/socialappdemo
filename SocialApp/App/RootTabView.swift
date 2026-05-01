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

            Tab(value: .profile, role: nil) {
                ProfileView()
            } label: {
                Label {
                    Text("Profile")
                } icon: {
                    ProfileTabIcon()
                }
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

private struct ProfileTabIcon: View {
    var body: some View {
        AsyncImage(url: MockDataService.shared.currentUser.avatarURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.purple)
            }
        }
        .frame(width: 28, height: 28)
        .clipShape(Circle())
    }
}

#Preview {
    RootTabView(router: AppRouter())
}
