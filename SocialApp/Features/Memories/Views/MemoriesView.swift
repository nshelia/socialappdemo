import SwiftUI

struct MemoriesView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "No Memories Yet",
                systemImage: "photo.on.rectangle.angled",
                description: Text("Your memories will appear here")
            )
            .navigationTitle("Memories")
        }
    }
}

#Preview {
    MemoriesView()
}
