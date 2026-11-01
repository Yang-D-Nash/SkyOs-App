import SwiftUI

enum SkydownWorldHeaderTokens {
    static let padding: CGFloat = 20
    static let spacing: CGFloat = 12
    static let eyebrowSpacing: CGFloat = 8
    static let lineWidth: CGFloat = 44
    static let lineHeight: CGFloat = 3
    static let titleShadow: CGFloat = 4
    static let titleOffset: CGFloat = 2
}

/// Workspaces share the actual surrounding room; only content controls own reading panels.
struct SkydownWorldSectionHeader<Footer: View>: View {
    let colorScheme: ColorScheme
    let section: String
    let title: String
    let message: String
    let world: SkydownAtmosphereWorld
    let titleAccessibilityIdentifier: String?
    let footer: Footer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(colorScheme: ColorScheme, section: String, title: String, message: String,
         world: SkydownAtmosphereWorld,
         titleAccessibilityIdentifier: String? = nil, @ViewBuilder content: () -> Footer) {
        self.colorScheme = colorScheme
        self.section = section
        self.title = title
        self.message = message
        self.world = world
        self.titleAccessibilityIdentifier = titleAccessibilityIdentifier
        self.footer = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownWorldHeaderTokens.spacing) {
            HStack(spacing: SkydownWorldHeaderTokens.eyebrowSpacing) {
                Capsule().fill(LinearGradient(colors: [world.palette(for: colorScheme).key,
                    world.palette(for: colorScheme).key.opacity(0.12)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: SkydownWorldHeaderTokens.lineWidth, height: SkydownWorldHeaderTokens.lineHeight)
                    .animation(reduceMotion ? nil : SkydownMotion.tabContextTransition, value: world)
                    .accessibilityHidden(true)
                Text(section).font(AppTypography.sectionEyebrow).tracking(1.15)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let titleAccessibilityIdentifier {
                titleText.accessibilityIdentifier(titleAccessibilityIdentifier)
            } else {
                titleText
            }
            if !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(message).font(AppTypography.body)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: SkydownWorldHeaderTokens.spacing) { footer }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(SkydownWorldHeaderTokens.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
    }

    private var titleText: some View {
        Text(title).font(AppTypography.sectionTitle)
            .foregroundStyle(AppColors.text(for: colorScheme))
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.28 : 0),
                radius: SkydownWorldHeaderTokens.titleShadow, y: SkydownWorldHeaderTokens.titleOffset)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

extension SkydownWorldSectionHeader where Footer == EmptyView {
    init(colorScheme: ColorScheme, section: String, title: String, message: String,
         world: SkydownAtmosphereWorld, titleAccessibilityIdentifier: String? = nil) {
        self.init(colorScheme: colorScheme, section: section, title: title, message: message,
                  world: world, titleAccessibilityIdentifier: titleAccessibilityIdentifier) { EmptyView() }
    }
}
