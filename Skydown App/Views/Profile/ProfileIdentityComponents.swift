import SwiftUI

struct ProfileAvatarView: View {
    let imageURL: String?
    let fallbackText: String
    let size: CGFloat
    let colorScheme: ColorScheme

    var body: some View {
        ZStack {
            Circle().fill(AppColors.cardBackground(for: colorScheme))
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.accent(for: colorScheme).opacity(0.24),
                            AppColors.accentMystic(for: colorScheme).opacity(0.20)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Text(String(fallbackText.prefix(1)).uppercased())
                        .font(.system(size: size * 0.34, weight: .black, design: .rounded))
                        .foregroundColor(AppColors.text(for: colorScheme))
                }
                .frame(width: size, height: size)
                .clipShape(Circle())
            } else {
                Text(String(fallbackText.prefix(1)).uppercased())
                    .font(.system(size: size * 0.34, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.text(for: colorScheme))
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(AppColors.accent(for: colorScheme).opacity(0.22), lineWidth: 1)
        )
    }
}

struct ProfileMetaPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.64))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

struct ProfileLinkPill: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ViewThatFits(in: .horizontal) {
                Label(title, systemImage: systemImage)
                    .fixedSize(horizontal: true, vertical: false)
                Image(systemName: systemImage)
                    .frame(minWidth: SkydownLayout.minimumTouchTarget)
            }
                .font(.footnote.weight(.semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .background(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .fill(Color.black.opacity(0.64))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.24), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .help(title)
        .skydownTactileAction()
    }
}

struct ProfileCompactActionPill: View {
    let title: String
    let systemImage: String
    let colorScheme: ColorScheme

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.footnote.weight(.bold))
            .foregroundColor(colorScheme == .dark ? AppColors.primaryBackground(for: colorScheme) : .white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .fill(AppColors.accent(for: colorScheme).opacity(0.92))
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}
