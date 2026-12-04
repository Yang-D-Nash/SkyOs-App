import SwiftUI

/// Editorial scenes lead with the brand; workspaces lead with the current task.
enum SkydownWorldHeaderRole { case editorial, workspace }

enum SkydownWorldHeaderTokens {
    static let padding: CGFloat = 20
    static let spacing: CGFloat = 12
    static let eyebrowSpacing: CGFloat = 8
    static let lineWidth: CGFloat = 44
    static let lineHeight: CGFloat = 3
    static let titleShadow: CGFloat = 4
    static let titleOffset: CGFloat = 2
    static let workspacePadding: CGFloat = 16
    static let workspaceSpacing: CGFloat = 8
    static let workspaceLineWidth: CGFloat = 24
    static let workspaceTitleSize: CGFloat = 18.5
    // SKYDOWN Deep: every feature owns a hero place — a softly lit, rounded stage.
    static let heroMinHeight: CGFloat = 200
    static let workspaceHeroMinHeight: CGFloat = 136
    static let lightCenterX: CGFloat = 0.66
    static let lightRadiusScale: CGFloat = 0.5
}

/// Workspaces share the actual surrounding room; only content controls own reading panels.
struct SkydownWorldSectionHeader<Footer: View>: View {
    let colorScheme: ColorScheme
    let section: String
    let title: String
    let message: String
    let world: SkydownAtmosphereWorld
    let role: SkydownWorldHeaderRole
    let titleAccessibilityIdentifier: String?
    /// `true`: no own side inset, text aligns with the screen margin like the content below (Settings).
    let flush: Bool
    let footer: Footer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(colorScheme: ColorScheme, section: String, title: String, message: String,
         world: SkydownAtmosphereWorld, role: SkydownWorldHeaderRole = .editorial,
         titleAccessibilityIdentifier: String? = nil, flush: Bool = false, @ViewBuilder content: () -> Footer) {
        self.colorScheme = colorScheme
        self.section = section
        self.title = title
        self.message = message
        self.world = world
        self.role = role
        self.titleAccessibilityIdentifier = titleAccessibilityIdentifier
        self.flush = flush
        self.footer = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            HStack(spacing: SkydownWorldHeaderTokens.eyebrowSpacing) {
                Image(systemName: world.orientationSymbol)
                    .font(.system(size: SkydownWorldIdentityTokens.symbolSize, weight: .medium))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .frame(width: SkydownWorldIdentityTokens.symbolSlot)
                    .accessibilityHidden(true)
                SkydownWorldEntryLight(colorScheme: colorScheme, world: world, role: role)
                    .animation(reduceMotion ? nil : SkydownMotion.tabContextTransition, value: world)
                Text(section).font(AppTypography.sectionEyebrow).tracking(2.4)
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
            if Footer.self != EmptyView.self {
                VStack(alignment: .leading, spacing: spacing) { footer }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, role == .workspace ? SkydownWorldHeaderTokens.workspacePadding : SkydownWorldHeaderTokens.padding)
        .padding(.horizontal, flush ? 0 : (role == .workspace ? SkydownWorldHeaderTokens.workspacePadding : SkydownWorldHeaderTokens.padding))
        .frame(maxWidth: .infinity, minHeight: role == .workspace
            ? SkydownWorldHeaderTokens.workspaceHeroMinHeight : SkydownWorldHeaderTokens.heroMinHeight, alignment: .bottomLeading)
        .background { heroLight }
        .multilineTextAlignment(.leading)
    }

    /// The light reaches zero before the header edges, leaving the surrounding world continuous.
    private var heroLight: some View {
        let key = world.palette(for: colorScheme).key
        return GeometryReader { proxy in
            RadialGradient(
                colors: [key.opacity(colorScheme == .dark ? 0.24 : 0.14), .clear],
                center: UnitPoint(x: SkydownWorldHeaderTokens.lightCenterX, y: 0.5),
                startRadius: 0,
                endRadius: max(1, min(
                    proxy.size.width * (1 - SkydownWorldHeaderTokens.lightCenterX),
                    proxy.size.height * SkydownWorldHeaderTokens.lightRadiusScale
                ))
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var titleText: some View {
        Text(title).font(role == .workspace ? AppTypography.sectionTitle : AppTypography.cinemaEditorialTitle)
            .foregroundStyle(AppColors.text(for: colorScheme))
            .shadow(color: .black.opacity(role == .editorial && colorScheme == .dark ? 0.28 : 0),
                radius: SkydownWorldHeaderTokens.titleShadow, y: SkydownWorldHeaderTokens.titleOffset)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
    private var spacing: CGFloat {
        role == .workspace ? SkydownWorldHeaderTokens.workspaceSpacing : SkydownWorldHeaderTokens.spacing
    }
}

extension SkydownWorldSectionHeader where Footer == EmptyView {
    init(colorScheme: ColorScheme, section: String, title: String, message: String,
         world: SkydownAtmosphereWorld, role: SkydownWorldHeaderRole = .editorial,
         titleAccessibilityIdentifier: String? = nil) {
        self.init(colorScheme: colorScheme, section: section, title: title, message: message,
                  world: world, role: role, titleAccessibilityIdentifier: titleAccessibilityIdentifier) { EmptyView() }
    }
}
