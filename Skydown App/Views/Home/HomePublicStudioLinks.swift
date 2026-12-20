import SwiftUI

/// The public website owns these editorial pages; no second Firebase listener or copied credentials.
struct HomePublicStudioLinks: View {
    let accent: Color
    let development: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if development {
                siteLink(AppLocalized.text("home.public.profile", fallback: "Profile & qualifications"), path: "profil")
            } else {
                siteLink(AppLocalized.text("home.public.standard", fallback: "SKYDOWN production standard"), path: "standard")
            }
        }
        .accessibilityIdentifier(development ? "home.services.public_profile" : "home.services.public_standard")
    }

    @ViewBuilder
    private func siteLink(_ title: String, path: String) -> some View {
        if let url = URL(string: "https://skydown-a6add.web.app/\(path)") {
            Link(destination: url) {
                Label(title, systemImage: "arrow.up.right")
                    .font(.inter(.subheadline).weight(.medium))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
            }
            .tint(accent)
        }
    }
}
