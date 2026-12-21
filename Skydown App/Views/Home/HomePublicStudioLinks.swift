import SwiftUI

/// The public website owns these editorial pages; no second Firebase listener or copied credentials.
struct HomePublicStudioLinks: View {
    let accent: Color
    let development: Bool
    @Binding var selectedFilmSlug: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectionPulse = false

    private let films = [
        ("Zweifel", "zweifel", "zweifel"),
        ("Inlitore", "inlitore", "in-litore"),
        ("Crumble", "crumble", "crumble"),
        ("Realtalk", "realtalk", "realtalk")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if development {
                siteLink(AppLocalized.text("home.public.profile", fallback: "Profile & qualifications"), path: "profil")
                siteLink(AppLocalized.text("home.public.development", fallback: "App development & Godai"), path: "standard#app")
                siteLink(AppLocalized.text("home.public.channels", fallback: "Official channels"), path: "links")
            } else {
                filmStrip
                siteLink(AppLocalized.text("home.public.backstage", fallback: "Behind the camera"), path: "#einblicke")
                siteLink(AppLocalized.text("home.public.grading", fallback: "Color grading"), path: "#color")
                siteLink(AppLocalized.text("home.public.standard", fallback: "SKYDOWN production standard"), path: "standard")
            }
        }
        .accessibilityIdentifier(development ? "home.services.public_profile" : "home.services.public_standard")
    }

    private var filmStrip: some View {
        let film = films.first(where: { $0.2 == selectedFilmSlug }) ?? films[0]
        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if let url = editorialURL("filme/\(film.2)") {
                Link(destination: url) {
                    VStack(alignment: .leading, spacing: 0) {
                        if !typeSize.isAccessibilitySize {
                            GeometryReader { proxy in
                                Image("Editorial_\(film.1)").resizable().scaledToFill()
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                                    .clipped()
                                    .overlay(alignment: .bottom) {
                                        LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                                    }
                            }
                            .aspectRatio(2, contentMode: .fit)
                            .id(film.2)
                            .transition(.opacity)
                            .accessibilityHidden(true)
                        }
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(film.0)
                                    .font(.custom(SkydownFonts.editorial.postScriptName, size: 33, relativeTo: .title2))
                                Text(AppLocalized.text("home.public.project_hint", fallback: "Film and credits on the website"))
                                    .font(.inter(.subheadline))
                                    .foregroundStyle(.white.opacity(0.82))
                            }
                            Spacer(minLength: 8)
                            Image(systemName: "arrow.up.right").accessibilityHidden(true)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget)
                        .foregroundStyle(.white)
                        .background(Color(red: 0.06, green: 0.08, blue: 0.11))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            ScrollViewReader { reader in
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(films, id: \.2) { candidate in
                            let selected = candidate.2 == film.2
                            Button {
                                guard !selected else { return }
                                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                                    selectedFilmSlug = candidate.2
                                }
                                selectionPulse.toggle()
                            } label: {
                                HStack(spacing: 6) {
                                    if selected {
                                        Image(systemName: "checkmark").accessibilityHidden(true)
                                    }
                                    Text(candidate.0)
                                }
                                .font(.inter(.subheadline))
                                .padding(.horizontal, 12)
                                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                                .background(accent.opacity(selected ? 0.24 : 0.08), in: Capsule())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }
                }
                .onAppear { reader.scrollTo(film.2, anchor: .center) }
            }
            .sensoryFeedback(.selection, trigger: selectionPulse)
        }
    }

    private func editorialURL(_ path: String) -> URL? {
        URL(string: "https://www.skydown.de/\(path)")
    }

    @ViewBuilder
    private func siteLink(_ title: String, path: String) -> some View {
        if let url = editorialURL(path) {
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
