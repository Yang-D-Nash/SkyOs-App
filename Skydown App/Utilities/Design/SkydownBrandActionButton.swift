import SwiftUI

/// Primary / muted CTA aligned with Android `BrandActionButton` (filled vs bordered surface).
struct SkydownBrandActionButton: View {
    enum Role {
        case primary
        case muted
    }

    let title: String
    var systemImage: String?
    let accent: Color
    let colorScheme: ColorScheme
    var role: Role = .primary
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var font: Font = .inter(.headline)
    var cornerRadius: CGFloat = SkydownActionTokens.cornerRadius
    var verticalPadding: CGFloat = SkydownActionTokens.standardVerticalPadding
    /// When `false`, the control sizes to its content (e.g. trailing strip actions).
    var expandToFullWidth: Bool = true
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Symbol-only CTAs retain a centered symbol when it is replaced by a busy indicator.
    private var isIconOnly: Bool {
        trimmedTitle.isEmpty && systemImage != nil
    }

    var body: some View {
        let phase = SkydownActionPhase(isEnabled: isEnabled, isLoading: isLoading)
        let material = SkydownBrandActionMaterial(
            accent: accent,
            base: AppColors.secondaryBackground(for: colorScheme),
            colorScheme: colorScheme
        )
        let foreground = foregroundColor(phase: phase, material: material)
        Button {
            guard phase.canActivate else { return }
            action()
        } label: {
            let row = actionLabel(foreground: foreground)
            Group {
                if expandToFullWidth {
                    row.frame(maxWidth: .infinity)
                } else {
                    row
                }
            }
            .padding(.horizontal, SkydownActionTokens.horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(minWidth: SkydownActionTokens.minimumTarget,
                   minHeight: SkydownActionTokens.minimumTarget)
            .contentShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .foregroundStyle(foreground)
        }
        .buttonStyle(SkydownBrandActionChrome(
            phase: phase,
            isPrimary: role == .primary,
            surface: role == .primary && phase.preservesIntentAppearance
                ? material.surface : AppColors.secondaryBackground(for: colorScheme),
            accent: accent,
            colorScheme: colorScheme,
            cornerRadius: cornerRadius
        ))
        .disabled(!phase.canActivate)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLoading ? AppLocalized.text("common.action_busy", fallback: "Wird ausgeführt") : "")
        .opacity(phase.preservesIntentAppearance ? 1 : (role == .muted ? 0.6 : 0.78))
    }

    @ViewBuilder
    private func actionLabel(foreground: Color) -> some View {
        if isIconOnly {
            symbolSlot(foreground: foreground)
        } else {
            // Symmetric, permanent slots keep the title centered and prevent busy-state jumps.
            HStack(spacing: SkydownActionTokens.contentSpacing) {
                symbolSlot(foreground: foreground)
                Text(title)
                    .font(font)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .layoutPriority(1)
                Color.clear
                    .frame(width: SkydownActionTokens.indicatorSize,
                           height: SkydownActionTokens.indicatorSize)
                    .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private func symbolSlot(foreground: Color) -> some View {
        Group {
            if isLoading {
                if reduceMotion { Image(systemName: "hourglass").accessibilityHidden(true) }
                else { ProgressView().tint(foreground).accessibilityHidden(true) }
            } else if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                    .accessibilityHidden(!trimmedTitle.isEmpty)
            } else {
                Color.clear.accessibilityHidden(true)
            }
        }
        .frame(width: SkydownActionTokens.indicatorSize,
               height: SkydownActionTokens.indicatorSize)
    }

    private func foregroundColor(phase: SkydownActionPhase, material: SkydownBrandActionMaterial) -> Color {
        guard phase.preservesIntentAppearance else { return AppColors.secondaryText(for: colorScheme) }
        switch role {
        case .primary:
            return material.foreground
        case .muted:
            return AppColors.text(for: colorScheme)
        }
    }
}

struct SkydownPremiumIconAction: View {
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var isSelected: Bool = false
    var isEnabled: Bool = true
    var size: CGFloat = SkydownLayout.iconActionSurfaceSize
    var iconSize: CGFloat = SkydownLayout.iconActionContentSize
    var accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button {
            guard isEnabled else { return }
            action()
        } label: {
            SkydownPremiumIconSurface(
                systemImage: systemImage,
                tint: tint,
                colorScheme: colorScheme,
                isSelected: isSelected,
                size: size,
                iconSize: iconSize
            )
            .frame(minWidth: SkydownActionTokens.minimumTarget,
                   minHeight: SkydownActionTokens.minimumTarget)
            .contentShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.52)
        .skydownTactileAction()
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

struct SkydownPremiumIconSurface: View {
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var isSelected: Bool = false
    var size: CGFloat = SkydownLayout.iconActionSurfaceSize
    var iconSize: CGFloat = SkydownLayout.iconActionContentSize

    private var selectedMaterial: SkydownBrandActionMaterial {
        SkydownBrandActionMaterial(
            accent: tint,
            base: AppColors.secondaryBackground(for: colorScheme),
            colorScheme: colorScheme
        )
    }

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: iconSize, weight: .bold))
            .foregroundColor(isSelected ? selectedMaterial.foreground : tint)
            .frame(width: size, height: size)
            .background(background)
            .overlay(border)
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
            .shadow(
                color: tint.opacity(isSelected ? (colorScheme == .dark ? 0.30 : 0.20) : 0.10),
                radius: isSelected ? 12 : 7,
                y: isSelected ? 5 : 3
            )
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var background: some View {
        if isSelected {
            selectedMaterial.surface
        } else {
            LinearGradient(
                colors: [
                    AppColors.cardBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.94 : 0.98),
                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.74 : 0.58),
                    tint.opacity(colorScheme == .dark ? 0.10 : 0.07)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var border: some View {
        RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
            .stroke(
                LinearGradient(
                    colors: [
                        Color.white.opacity(colorScheme == .dark ? 0.14 : 0.28),
                        tint.opacity(isSelected ? 0.36 : 0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 0.9
            )
    }
}

struct SkydownPremiumLinkSurface: View {
    let title: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var isExpanded: Bool = true
    let action: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            action()
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingTick) {
                Image(systemName: systemImage)
                    .font(.caption2.weight(.semibold))
                Text(title)
                    .font(.inter(.caption2).weight(.bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.86)
            }
            .frame(maxWidth: isExpanded ? .infinity : nil)
            .padding(.vertical, SkydownLayout.linkSurfaceVerticalPadding)
            .padding(.horizontal, SkydownLayout.linkSurfaceHorizontalPadding)
            .foregroundColor(tint)
            .background(
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.78 : 0.66),
                                tint.opacity(colorScheme == .dark ? 0.22 : 0.14),
                                tint.opacity(colorScheme == .dark ? 0.12 : 0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(tint.opacity(0.30), lineWidth: 1)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(colorScheme == .dark ? 0.16 : 0.28),
                                tint.opacity(0.18)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityLabel(title)
    }
}

struct SkydownPremiumInlineSurface<Content: View>: View {
    let colorScheme: ColorScheme
    var accent: Color?
    var cornerRadius: CGFloat = SkydownLayout.messageBubbleRadius
    var action: (() -> Void)?
    @ViewBuilder let content: Content

    var body: some View {
        Group {
            if let action {
                Button {
                    SkydownHaptics.selection()
                    action()
                } label: {
                    surfaceContent
                }
                .buttonStyle(.plain)
                .skydownTactileAction()
            } else {
                surfaceContent
            }
        }
    }

    private var surfaceContent: some View {
        content
            .padding(SkydownLayout.inlineSurfacePadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [
                        AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.68 : 0.52),
                        (accent ?? AppColors.accent(for: colorScheme)).opacity(colorScheme == .dark ? 0.12 : 0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke((accent ?? AppColors.accent(for: colorScheme)).opacity(0.18), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}


struct SkydownPremiumCircularProgress: View {
    let tint: Color
    let colorScheme: ColorScheme
    var scale: CGFloat = 0.92

    var body: some View {
        ProgressView()
            .tint(tint)
            .scaleEffect(scale)
            .padding(SkydownLayout.stackSpacingDense)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .fill(AppColors.secondaryBackground(for: colorScheme).opacity(0.78))
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .stroke(tint.opacity(0.16), lineWidth: 1)
            )
            .accessibilityLabel(AppLocalized.text("common.loading", fallback: "Loading"))
    }
}

struct SkydownPremiumLinearProgress: View {
    let progress: Double
    let tint: Color
    let colorScheme: ColorScheme

    var body: some View {
        ProgressView(value: min(max(progress, 0), 1))
            .tint(tint)
            .padding(.vertical, SkydownLayout.stackSpacingTick)
            .background(
                Capsule(style: .continuous)
                    .fill(AppColors.secondaryBackground(for: colorScheme).opacity(0.54))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(tint.opacity(0.12), lineWidth: 1)
            )
    }
}


struct SkydownPremiumSegmentedPicker<Value: Equatable>: View {
    let title: String
    @Binding var selection: Value
    let options: [(value: Value, title: String)]
    let colorScheme: ColorScheme
    var accent: Color? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingNano) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let selected = option.value == selection
                Button {
                    guard !selected else { return }
                    SkydownHaptics.selection()
                    withAnimation(reduceMotion ? nil : SkydownMotion.microInteraction) {
                        selection = option.value
                    }
                } label: {
                    Text(option.title)
                        .font(.inter(.caption).weight(.semibold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                        .multilineTextAlignment(.center)
                        .foregroundColor(selected ? AppColors.primaryBackground(for: colorScheme) : AppColors.text(for: colorScheme))
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .padding(.horizontal, 8)
                        .background(
                            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                                .fill(selected ? activeAccent.opacity(colorScheme == .dark ? 0.86 : 0.78) : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                                .stroke(selected ? activeAccent.opacity(0.32) : Color.clear, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(option.title))
                .accessibilityValue(selected ? Text("Selected") : Text(""))
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .fill(AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.72 : 0.58))
        )
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(activeAccent.opacity(0.14), lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(title))
    }

    private var activeAccent: Color {
        accent ?? AppColors.accent(for: colorScheme)
    }
}

struct SkydownPremiumPromptTile: View {
    let title: String
    let tint: Color
    let colorScheme: ColorScheme
    var width: CGFloat = 230
    let action: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.inter(.subheadline).weight(.semibold))
                    .multilineTextAlignment(.leading)
                    .foregroundColor(AppColors.text(for: colorScheme))
                    .lineLimit(3)
                Label(AppLocalized.text("prompt.starter.apply", fallback: "Use starter"), systemImage: "text.badge.plus")
                    .font(.inter(.caption).weight(.semibold))
                    .foregroundStyle(tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(width: width, alignment: .leading)
                .background(
                    LinearGradient(
                        colors: [
                            AppColors.cardBackground(for: colorScheme),
                            AppColors.cardBackground(for: colorScheme)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                        .stroke(tint.opacity(colorScheme == .dark ? 0.30 : 0.24), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityLabel(title)
        .accessibilityHint(AppLocalized.text("prompt.starter.hint", fallback: "Fills your draft. Does not send a request."))
    }
}
