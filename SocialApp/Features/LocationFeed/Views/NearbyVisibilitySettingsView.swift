import SwiftUI

struct NearbyVisibilitySettingsView: View {
    @State private var settings: NearbyVisibilitySettings = .default
    @State private var isSaving = false
    var apiClient: LocationAPIClient

    var body: some View {
        Form {
            Section {
                Toggle("Appear in Nearby feeds", isOn: $settings.isVisibleInNearby)

                if settings.isVisibleInNearby {
                    Picker("Who can see me", selection: $settings.visibilityLevel) {
                        ForEach(TrustLevel.allCases) { level in
                            Text(level.label).tag(level)
                        }
                    }
                }
            } header: {
                Text("Visibility")
            } footer: {
                Text("When enabled, your posts may appear in Nearby feeds for other users at the same area. Your exact location is never shown.")
            }

            Section {
                HStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "shield.checkered")
                        .foregroundStyle(.green)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your safety protections")
                            .font(AppTheme.Typography.bodyEmphasis)
                        Text("Posts from strangers are delayed 2h so you've already left the area. Your location is shown as a neighborhood, not an exact address.")
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Button("Remove me from all Nearby feeds", role: .destructive) {
                    settings.isVisibleInNearby = false
                    settings.visibilityLevel = .friends
                    save()
                }
            } footer: {
                Text("This immediately removes your posts from all location-based feeds.")
            }
        }
        .navigationTitle("Nearby Privacy")
        .onChange(of: settings.isVisibleInNearby) { _, _ in save() }
        .onChange(of: settings.visibilityLevel) { _, _ in save() }
    }

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        Task {
            try? await apiClient.updateNearbyVisibility(settings)
            isSaving = false
        }
    }
}
