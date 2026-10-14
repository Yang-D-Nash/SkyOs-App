import SwiftUI

struct ProfileView: View {
    @ObservedObject private var authManager: AuthManager
    @StateObject private var viewModel: UserProfileViewModel
    @ObservedObject private var legalContentStore = LegalContentStore.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL
    @State private var pendingImagePickerTarget: ProfileImagePickerTarget?
    @State private var galleryPreviewTarget: ProfileGalleryPreviewTarget?
    @State private var pendingGalleryDeletion: ProfileGalleryItem?
    #if DEBUG
    private let isUITestMode = ProcessInfo.processInfo.arguments.contains("-ui_test")
        || ProcessInfo.processInfo.arguments.contains("-ui_test_role_matrix")
        || ProcessInfo.processInfo.arguments.contains("-ui_test_profile_crud")
    #else
    private let isUITestMode = false
    #endif
    private let onOpenSettings: (() -> Void)?

    init(
        authManager: AuthManager,
        startsInEditMode: Bool = false,
        onOpenSettings: (() -> Void)? = nil
    ) {
        _authManager = ObservedObject(wrappedValue: authManager)
        _viewModel = StateObject(
            wrappedValue: UserProfileViewModel(
                authManager: authManager,
                startsInEditMode: startsInEditMode
            )
        )
        self.onOpenSettings = onOpenSettings
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    profileHeader
                    quickActionsSection

                    if viewModel.isEditing && viewModel.canEditCurrentProfile {
                        editSection
                    }

                    if let uploadStatus = currentUploadStatus {
                        ProfileUploadStatusCard(
                            title: uploadStatus.title,
                            detail: uploadStatus.detail,
                            colorScheme: colorScheme
                        )
                    }

                    mediaSection
                    DisclosureGroup(localized("profile.activity.title", "Activity")) {
                        VStack(spacing: SkydownLayout.stackSpacingComfortable) {
                            personalDashboardSection
                            personalHistorySection
                        }
                        .padding(.top, SkydownLayout.stackSpacingCompact)
                    }
                    .font(AppTypography.sectionHeadline)
                    .tint(AppColors.accent(for: colorScheme))
                    .accessibilityIdentifier("profile.activity.expand")
                    trustSection

                    if isUITestMode && viewModel.canEditCurrentProfile {
                        uiTestActionsSection
                    }
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.top, SkydownLayout.screenTopPadding)
                .padding(.bottom, SkydownLayout.screenBottomPadding)
            }
            .scrollDismissesKeyboard(.interactively)
            .skydownDismissKeyboardOnTap()
            .background(AppColors.screenGradient(for: colorScheme).ignoresSafeArea())
            .navigationTitle(localized("profile.nav.title", "Profile"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .skydownKeyboardDismissToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .frame(minWidth: SkydownLayout.minimumTouchTarget,
                                   minHeight: SkydownLayout.minimumTouchTarget)
                    }
                    .accessibilityLabel(localized("common.close", "Close"))
                    .skydownInteractiveFeedback()
                    .accessibilityIdentifier("profile.close")
                }
            }
        }
        .accessibilityIdentifier("profile.root")
        .fancyToast(
            isPresented: $viewModel.showToast,
            message: viewModel.toastMessage,
            style: viewModel.toastStyle
        )
        .task {
            await authManager.refreshCurrentUser()
            viewModel.configure(user: authManager.userSession)
        }
        .onReceive(authManager.$userSession) { user in
            viewModel.configure(user: user)
        }
        .sheet(item: $pendingImagePickerTarget) { target in
            SingleImagePicker { provider in
                handlePickedImageProvider(provider, for: target)
            }
        }
        .fullScreenCover(item: $galleryPreviewTarget) { target in
            ProfileGalleryMediaViewerSheet(
                item: target.item
            )
        }
        .confirmationDialog(
            AppLocalized.text("profile.gallery.delete.confirm", fallback: "Bild aus der Galerie löschen?"),
            isPresented: Binding(
                get: { pendingGalleryDeletion != nil },
                set: { if !$0 { pendingGalleryDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let item = pendingGalleryDeletion {
                Button(AppLocalized.text("profile.gallery.delete", fallback: "Medien löschen"), role: .destructive) {
                    pendingGalleryDeletion = nil
                    Task { await viewModel.deleteGalleryItem(item) }
                }
                .accessibilityIdentifier("profile.gallery.confirm_delete")
            }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {
                pendingGalleryDeletion = nil
            }
            .accessibilityIdentifier("profile.gallery.cancel_delete")
        } message: {
            if let item = pendingGalleryDeletion { Text(item.title) }
        }
    }

    private func handlePickedImageProvider(
        _ temporaryFileURL: URL?,
        for target: ProfileImagePickerTarget
    ) {
        pendingImagePickerTarget = nil

        guard let temporaryFileURL else {
            return
        }

        Task {
            do {
                defer { try? FileManager.default.removeItem(at: temporaryFileURL) }
                let data = try await PickedImageUploadPreparation.normalizedJPEGData(fromTemporaryFileURL: temporaryFileURL)
                switch target {
                case .avatar:
                    await viewModel.uploadAvatar(data: data)
                case .gallery:
                    await viewModel.uploadGalleryImage(data: data)
                }
            } catch {
                await MainActor.run {
                    viewModel.reportUploadError(error)
                }
            }
        }
    }

    private var profileBackdropURL: URL? {
        if let value = viewModel.currentUser?.profileImageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           let url = URL(string: value),
           !value.isEmpty {
            return url
        }

        if let fallback = viewModel.filteredItems.first?.thumbnailURL ?? viewModel.filteredItems.first?.mediaURL,
           let url = URL(string: fallback) {
            return url
        }

        return nil
    }

    private var instagramURL: URL? {
        guard let handle = viewModel.currentUser?.instagramHandle?.trimmingCharacters(in: .whitespacesAndNewlines),
              !handle.isEmpty else {
            return nil
        }

        if handle.contains("instagram.com"), let url = URL(string: handle) {
            return url
        }

        return URL(string: "https://www.instagram.com/\(handle.trimmingPrefix("@"))")
    }

    private var whatsAppURL: URL? {
        guard let raw = viewModel.currentUser?.whatsApp?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else {
            return nil
        }

        if raw.lowercased().hasPrefix("http"), let url = URL(string: raw) {
            return url
        }

        let digits = raw.filter(\.isNumber)
        guard !digits.isEmpty else { return nil }
        return URL(string: "https://wa.me/\(digits)")
    }

    private var roleTitle: String {
        switch viewModel.currentUser?.resolvedRole {
        case .owner:
            return "Owner"
        case .admin:
            return "Admin"
        case .subadmin:
            return "Creator"
        default:
            return "User"
        }
    }

    private var planTitle: String {
        switch viewModel.currentUser?.resolvedQuotaPlan {
        case .ownerUnlimited:
            return "Unlimited"
        case .internalTeam:
            return "Team"
        case .creator:
            return "Creator"
        case .studio:
            return "Studio"
        default:
            return "Free"
        }
    }

    private var currentUploadStatus: (title: String, detail: String)? {
        if viewModel.isUploadingAvatar {
            return (
                localized("profile.upload.avatar.title", "Uploading profile image"),
                localized("profile.upload.avatar.detail", "Your avatar is being prepared and uploaded.")
            )
        }

        if viewModel.isUploadingMedia {
            return (
                localized("profile.upload.gallery.title", "Uploading gallery image"),
                localized("profile.upload.gallery.detail", "The image will appear in your gallery in a moment.")
            )
        }

        return nil
    }

    private func localized(_ key: String, _ fallback: String) -> String {
        AppLocalized.text(key, fallback: fallback)
    }

    private var aiSystemStatusTitle: String {
        guard let user = viewModel.currentUser else { return localized("profile.ai_status.guest", "Guest mode") }
        if !user.hasAIDataSharingConsent { return localized("profile.ai_status.paused", "AI paused") }
        if user.hasActiveAISubscription { return localized("profile.ai_status.premium", "Premium active") }
        return localized("profile.ai_status.base", "Base active")
    }

    private var membershipStatusTitle: String {
        guard let user = viewModel.currentUser else { return localized("profile.membership.not_signed_in", "Not signed in") }
        if let plan = user.resolvedAISubscriptionPlan {
            return "\(localized("profile.membership.plan_prefix", "Plan")) \(plan.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)"
        }
        return "\(localized("profile.membership.plan_prefix", "Plan")) \(planTitle)"
    }

    private var latestGalleryDateLabel: String {
        guard let latest = viewModel.filteredItems.sorted(by: { $0.createdAt > $1.createdAt }).first else {
            return localized("profile.history.none_yet", "No activity yet")
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale.current
        return formatter.string(from: latest.createdAt)
    }

    private var registrationDateLabel: String {
        guard let user = viewModel.currentUser else { return "-" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale.current
        return formatter.string(from: user.registrationDate)
    }

    private var profileHeader: some View {
        let isUploadingAvatar = viewModel.isUploadingAvatar
        let isUploadingMedia = viewModel.isUploadingMedia
        let isUploadingImageFlow = isUploadingAvatar || isUploadingMedia

        return ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            AppColors.cardBackground(for: colorScheme),
                            AppColors.secondaryBackground(for: colorScheme)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if let profileBackdropURL {
                AsyncImage(url: profileBackdropURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.clear
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous))
            }

            RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.18),
                            Color.black.opacity(0.54),
                            Color.black.opacity(0.82)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    ProfileMetaPill(title: localized("profile.role", "Role"), value: roleTitle)
                        .accessibilityIdentifier("profile.role_pill")
                    ProfileMetaPill(title: localized("profile.plan", "Plan"), value: planTitle)
                        .accessibilityIdentifier("profile.plan_pill")
                }

                Spacer(minLength: 44)

                HStack(alignment: .bottom, spacing: SkydownLayout.stackSpacingComfortable) {
                    ProfileAvatarView(
                        imageURL: viewModel.currentUser?.profileImageURL,
                        fallbackText: viewModel.currentUser?.username ?? "G",
                        size: 96,
                        colorScheme: colorScheme
                    )

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        Text(viewModel.currentUser?.username ?? "Profil")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        if let tagline = viewModel.currentUser?.profileTagline, !tagline.isEmpty {
                            Text(tagline)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white.opacity(0.88))
                        }

                        if let bio = viewModel.currentUser?.profileBio, !bio.isEmpty {
                            Text(bio)
                                .font(.footnote.weight(.medium))
                                .foregroundColor(.white.opacity(0.72))
                                .lineLimit(2)
                        }

                        HStack(spacing: SkydownLayout.stackSpacingMicro) {
                            if let instagramURL {
                                ProfileLinkPill(
                                    title: "Instagram",
                                    systemImage: "camera.fill"
                                ) {
                                    openURL(instagramURL)
                                }
                            }

                            if let whatsAppURL {
                                ProfileLinkPill(
                                    title: "WhatsApp",
                                    systemImage: "message.fill"
                                ) {
                                    openURL(whatsAppURL)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    ProfileMetaPill(title: "Bilder", value: "\(viewModel.imageCount)")
                    ProfileMetaPill(title: "Links", value: "\(instagramURL == nil ? 0 : 1 + (whatsAppURL == nil ? 0 : 1))")
                }
            }
            .padding(22)
            .frame(maxWidth: .infinity, minHeight: 286, alignment: .bottomLeading)

            if viewModel.canEditCurrentProfile {
                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingPill) {
                    SkydownBrandActionButton(
                        title: viewModel.isEditing ? "Fertig" : "Bearbeiten",
                        systemImage: viewModel.isEditing ? "checkmark" : "pencil",
                        accent: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .subheadline.weight(.bold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 10,
                        expandToFullWidth: false
                    ) {
                        viewModel.setEditing(!viewModel.isEditing)
                    }
                    .accessibilityIdentifier("profile.edit.toggle")

                    SkydownBrandActionButton(
                        title: isUploadingAvatar ? "Avatar..." : "Avatar",
                        systemImage: "camera.fill",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: !isUploadingImageFlow,
                        font: .subheadline.weight(.bold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 10,
                        expandToFullWidth: false,
                        action: {
                            pendingImagePickerTarget = .avatar
                        }
                    )
                    .accessibilityIdentifier("profile.avatar.upload")

                    if let currentAvatar = viewModel.currentUser?.profileImageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
                       !currentAvatar.isEmpty {
                        SkydownBrandActionButton(
                            title: isUploadingAvatar ? "Entferne..." : "Avatar loeschen",
                            systemImage: "trash.fill",
                            accent: AppColors.error(for: colorScheme),
                            colorScheme: colorScheme,
                            isEnabled: !isUploadingImageFlow,
                            font: .subheadline.weight(.bold),
                            cornerRadius: SkydownLayout.denseRadius,
                            verticalPadding: 10,
                            expandToFullWidth: false,
                            action: {
                                Task {
                                    await viewModel.deleteAvatar()
                                }
                            }
                        )
                        .accessibilityIdentifier("profile.avatar.delete")
                    }

                }
                .padding(SkydownLayout.panelPadding)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.22), radius: 18, y: 12)
    }

    private var mediaSection: some View {
        let isUploadingMedia = viewModel.isUploadingMedia
        let headerLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact))
            : AnyLayout(HStackLayout(alignment: .center, spacing: SkydownLayout.stackSpacingCompact))

        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            headerLayout {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(localized("profile.gallery.title", "Gallery"))
                        .font(AppTypography.sectionHeadline)
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text(localized("profile.gallery.subtitle", "Personal images from your profile."))
                        .font(.footnote.weight(.medium))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                if !dynamicTypeSize.isAccessibilitySize { Spacer() }

                if viewModel.canEditCurrentProfile {
                    Button {
                        pendingImagePickerTarget = .gallery
                    } label: {
                        ProfileCompactActionPill(
                            title: isUploadingMedia
                                ? localized("profile.gallery.uploading", "Loading…")
                                : localized("profile.gallery.add_image", "Add image"),
                            systemImage: "photo.badge.plus",
                            colorScheme: colorScheme
                        )
                    }
                    .buttonStyle(.plain)
                    .skydownTactileAction()
                    .disabled(isUploadingMedia || viewModel.isUploadingAvatar)
                    .accessibilityIdentifier("profile.gallery.add")
                }
            }

            if viewModel.filteredItems.isEmpty {
                ProfileGalleryEmptyState(
                    canEdit: viewModel.canEditCurrentProfile,
                    colorScheme: colorScheme
                )
            } else {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: SkydownLayout.stackSpacingCompact), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2),
                    spacing: SkydownLayout.stackSpacingCompact
                ) {
                    ForEach(viewModel.filteredItems) { item in
                        ProfileMediaGridTile(
                            item: item,
                            colorScheme: colorScheme,
                            canDelete: viewModel.canEditCurrentProfile,
                            onOpen: {
                                galleryPreviewTarget = ProfileGalleryPreviewTarget(item: item)
                            }
                        ) {
                            pendingGalleryDeletion = item
                        }
                    }
                }
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }

    private var personalDashboardSection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(localized("profile.dashboard.title", "Personal Dashboard"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))
            Text(localized("profile.dashboard.subtitle", "Your current system status at a glance."))
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                ProfileMetricCard(title: localized("profile.dashboard.membership", "Membership"), value: membershipStatusTitle, colorScheme: colorScheme)
                ProfileMetricCard(title: localized("profile.dashboard.ai", "AI"), value: aiSystemStatusTitle, colorScheme: colorScheme)
            }
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                ProfileMetricCard(title: localized("profile.dashboard.gallery", "Gallery"), value: "\(viewModel.imageCount) \(localized("profile.images", "images"))", colorScheme: colorScheme)
                ProfileMetricCard(title: localized("profile.dashboard.role", "Role"), value: roleTitle, colorScheme: colorScheme)
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accent(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 4
        )
    }

    private var quickActionsSection: some View {
        let canRunPrimaryActions = viewModel.canEditCurrentProfile
            && !viewModel.isSavingProfile
            && !viewModel.isUploadingAvatar
            && !viewModel.isUploadingMedia

        return VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(localized("profile.quick_actions.title", "Quick Actions"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))
            Text(localized("profile.quick_actions.subtitle", "Your most important personal actions in one calm block."))
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            quickActionButton(
                title: viewModel.isEditing ? localized("profile.done", "Done") : localized("profile.edit", "Edit profile"),
                systemImage: "square.and.pencil",
                emphasis: .primary,
                enabled: canRunPrimaryActions
            ) {
                viewModel.setEditing(!viewModel.isEditing)
            }

        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 4
        )
    }

    private var personalHistorySection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(localized("profile.history.title", "Personal History"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))
            Text(localized("profile.history.subtitle", "A compact view of your latest profile and content activity."))
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            ProfileHistoryRow(title: localized("profile.history.latest_created", "Latest created"), value: latestGalleryDateLabel, colorScheme: colorScheme)
            ProfileHistoryRow(title: localized("profile.history.member_since", "Member since"), value: registrationDateLabel, colorScheme: colorScheme)
            ProfileHistoryRow(title: localized("profile.history.current_plan", "Current plan"), value: membershipStatusTitle, colorScheme: colorScheme)
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 4
        )
    }

    private var trustSection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(localized("profile.trust.title", "Trust / Account"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))
            Text(localized("profile.trust.subtitle", "Support, privacy and account controls in one place."))
                .font(.footnote.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SkydownBrandActionButton(
                title: localized("profile.support_contact", "Contact support"),
                systemImage: "envelope.fill",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                font: .subheadline.weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: {
                    let support = legalContentStore.settings.resolvedSupportEmail.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !support.isEmpty, let url = URL(string: "mailto:\(support)") else { return }
                    openURL(url)
                }
            )

            quickActionButton(
                title: localized("profile.privacy_account", "Privacy & account"),
                systemImage: "lock.shield.fill",
                emphasis: .secondary
            ) {
                onOpenSettings?()
                dismiss()
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 8,
            shadowYOffset: 4
        )
    }

    private enum QuickActionEmphasis {
        case primary
        case secondary
    }

    private func quickActionButton(
        title: String,
        systemImage: String,
        emphasis: QuickActionEmphasis,
        enabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        let role: SkydownBrandActionButton.Role = emphasis == .primary ? .primary : .muted
        let accentColor = emphasis == .primary
            ? AppColors.accent(for: colorScheme)
            : AppColors.accentMystic(for: colorScheme)
        return SkydownBrandActionButton(
            title: title,
            systemImage: systemImage,
            accent: accentColor,
            colorScheme: colorScheme,
            role: role,
            isEnabled: enabled,
            font: .subheadline.weight(.semibold),
            cornerRadius: SkydownLayout.denseRadius,
            verticalPadding: emphasis == .primary ? 11 : 9,
            action: action
        )
        .opacity(enabled ? 1 : 0.58)
    }

    private var editSection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(localized("profile.edit", "Edit profile"))
                    .font(.headline)
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(localized("profile.edit.subtitle", "Name, tagline, contact — live on your profile."))
                    .font(.footnote.weight(.medium))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            VStack(spacing: SkydownLayout.stackSpacingCompact) {
                SkydownPremiumTextInput(
                    title: localized("profile.field.username", "Username"),
                    text: $viewModel.usernameDraft,
                    colorScheme: colorScheme,
                    systemImage: "person.fill",
                    accent: AppColors.accentMystic(for: colorScheme),
                    autocapitalization: .never
                )

                SkydownPremiumTextInput(
                    title: localized("profile.field.tagline", "Tagline"),
                    text: $viewModel.taglineDraft,
                    colorScheme: colorScheme,
                    systemImage: "quote.bubble.fill",
                    accent: AppColors.accentMystic(for: colorScheme)
                )

                SkydownPremiumTextInput(
                    title: localized("profile.field.instagram", "Instagram"),
                    text: $viewModel.instagramDraft,
                    colorScheme: colorScheme,
                    systemImage: "at",
                    accent: AppColors.accentMystic(for: colorScheme),
                    keyboardType: .URL,
                    autocapitalization: .never
                )

                SkydownPremiumTextInput(
                    title: localized("profile.field.whatsapp", "WhatsApp"),
                    text: $viewModel.whatsAppDraft,
                    colorScheme: colorScheme,
                    systemImage: "phone.fill",
                    accent: AppColors.accentMystic(for: colorScheme),
                    keyboardType: .phonePad
                )

                SkydownPremiumTextInput(
                    title: localized("profile.field.bio", "Bio"),
                    text: $viewModel.bioDraft,
                    colorScheme: colorScheme,
                    systemImage: "text.alignleft",
                    accent: AppColors.accentMystic(for: colorScheme),
                    minLines: 4,
                    maxLines: 6
                )

                Toggle(isOn: $viewModel.aiAccessEnabledDraft) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                        Text(localized("profile.ai_toggle.title", "Allow AI data sharing"))
                            .font(.subheadline.weight(.semibold))
                        Text(localized("profile.ai_toggle.subtitle", "On sends AI prompts, optional attachments, recent context, account ID, usage metadata and outputs to Google Gemini through Firebase AI Logic or Vertex AI. Off blocks Bot, Visuals and Agent."))
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
                .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))
                .padding(14)
                .background(AppColors.cardBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
            }

            SkydownBrandActionButton(
                title: localized("common.save", "Save"),
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                isLoading: viewModel.isSavingProfile,
                font: .headline,
                cornerRadius: SkydownLayout.messageBubbleRadius,
                verticalPadding: 14,
                action: { Task { await viewModel.saveProfile() } }
            )
            .accessibilityIdentifier("profile.edit.save")
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentMystic(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 9,
            shadowYOffset: 4
        )
    }

    private var uiTestActionsSection: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(localized("profile.ui_test.title", "Studio fixtures"))
                .font(.headline)
                .foregroundColor(AppColors.text(for: colorScheme))
                .accessibilityIdentifier("ui_test.profile.section")

            Text(localized("profile.ui_test.subtitle", "Only visible in internal review mode."))
                .font(.footnote)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            HStack(spacing: SkydownLayout.stackSpacingPill) {
                SkydownBrandActionButton(
                    title: localized("profile.ui_test.avatar_fixture", "Avatar fixture"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: !(viewModel.isUploadingAvatar || viewModel.isUploadingMedia),
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 10,
                    action: { Task { await viewModel.uploadAvatar(data: ProfileUITestFixtures.sampleJPEG) } }
                )
                .accessibilityIdentifier("ui_test.profile.upload_avatar_fixture")

                SkydownBrandActionButton(
                    title: localized("profile.ui_test.gallery_fixture", "Gallery fixture"),
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    isEnabled: !(viewModel.isUploadingAvatar || viewModel.isUploadingMedia),
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 10,
                    action: { Task { await viewModel.uploadGalleryImage(data: ProfileUITestFixtures.sampleJPEG) } }
                )
                .accessibilityIdentifier("ui_test.profile.upload_gallery_fixture")
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 10,
            shadowYOffset: 6
        )
    }
}

private enum ProfileUITestFixtures {
    // 1x1 JPEG, tiny payload for upload tests.
    static let sampleJPEG: Data = Data(base64Encoded:
        "/9j/4AAQSkZJRgABAQAAAQABAAD/2wCEAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQH/wAALCAAQABABAREA/8QAFQABAQAAAAAAAAAAAAAAAAAAAAb/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIQAxAAAAGoAP/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAQUCcf/EABQRAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQMBAT8BIf/EABQRAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQIBAT8BIf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEABj8Cf//Z"
    ) ?? Data()
}

private enum ProfileImagePickerTarget: String, Identifiable {
    case avatar
    case gallery

    var id: String { rawValue }
}

private struct ProfileUploadStatusCard: View {
    let title: String
    let detail: String
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .center, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownPremiumCircularProgress(
                tint: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                scale: 0.76
            )

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(detail)
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            Spacer(minLength: 0)
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: AppColors.accentHighlight(for: colorScheme),
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 10,
            shadowYOffset: 6
        )
    }
}

private struct ProfileMetricCard: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(AppColors.cardBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
    }
}

private struct ProfileHistoryRow: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme

    var body: some View {
        HStack {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
            Spacer()
            Text(value)
                .font(.footnote.weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
        }
        .padding(.vertical, 4)
    }
}

private extension String {
    func trimmingPrefix(_ prefix: String) -> String {
        hasPrefix(prefix) ? String(dropFirst(prefix.count)) : self
    }
}

private struct ProfileAvatarView: View {
    let imageURL: String?
    let fallbackText: String
    let size: CGFloat
    let colorScheme: ColorScheme

    var body: some View {
        ZStack {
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
                .clipShape(Circle())
            } else {
                Text(String(fallbackText.prefix(1)).uppercased())
                    .font(.system(size: size * 0.34, weight: .black, design: .rounded))
                    .foregroundColor(AppColors.text(for: colorScheme))
            }
        }
        .frame(width: size, height: size)
        .overlay(
            Circle()
                .stroke(AppColors.accent(for: colorScheme).opacity(0.22), lineWidth: 1)
        )
    }
}

private struct ProfileMetaPill: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundColor(.white.opacity(0.68))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

private struct ProfileLinkPill: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.footnote.weight(.semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .fill(Color.white.opacity(0.12))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.24), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}

private struct ProfileCompactActionPill: View {
    let title: String
    let systemImage: String
    let colorScheme: ColorScheme

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.footnote.weight(.bold))
            .foregroundColor(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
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

private struct ProfileGalleryEmptyState: View {
    let canEdit: Bool
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: SkydownLayout.stackSpacingPill) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(AppColors.accent(for: colorScheme))
            Text(canEdit ? "Deine ersten Bilder machen das Profil direkt lebendig." : "Hier erscheinen Bilder aus dem Profil.")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .multilineTextAlignment(.center)
            Text(canEdit ? "Nutze den Upload oben rechts und fuelle dein Profil mit echten Eindruecken." : "Sobald Bilder hinterlegt sind, wird die Galerie hier sichtbar.")
                .font(.footnote)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, SkydownLayout.cardPadding)
        .padding(.vertical, 22)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }
}

private struct ProfileMediaGridTile: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let item: ProfileGalleryItem
    let colorScheme: ColorScheme
    var canDelete: Bool = false
    let onOpen: () -> Void
    var onDelete: (() -> Void)?

    private var thumbnailURL: URL? {
        let candidate = item.thumbnailURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let raw = candidate.isEmpty ? item.mediaURL : candidate
        return raw.isEmpty ? nil : URL(string: raw)
    }

    private var thumbnail: some View {
        GeometryReader { proxy in
            ZStack {
                AppColors.secondaryBackground(for: colorScheme)
                Image(systemName: item.mediaType.systemImage)
                    .font(.title2.weight(.medium))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                if item.mediaType == .image,
                   let url = thumbnailURL {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image { image.resizable().scaledToFill() }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNone) {
                    if dynamicTypeSize.isAccessibilitySize {
                        thumbnail.frame(height: 200)
                    } else {
                        thumbnail.aspectRatio(1, contentMode: .fit)
                    }
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        Text(item.title)
                            .font(AppTypography.cardTitle)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                        if let caption = item.caption, !caption.isEmpty {
                            Text(caption)
                                .font(AppTypography.bodyCaption)
                                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(SkydownLayout.inlineSurfacePadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .background(AppColors.cardBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                        .stroke(AppColors.secondaryText(for: colorScheme).opacity(0.14), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(item.title)
            .accessibilityIdentifier("profile.gallery.item.\(item.id ?? "unknown")")

            if canDelete, let onDelete {
                SkydownPremiumIconAction(
                    systemImage: "trash.fill", tint: AppColors.error(for: colorScheme),
                    colorScheme: colorScheme, size: SkydownLayout.minimumTouchTarget,
                    accessibilityLabel: AppLocalized.text("profile.gallery.delete", fallback: "Delete media"),
                    action: onDelete
                )
                .padding(SkydownLayout.stackSpacingMicro)
                .accessibilityIdentifier("profile.gallery.delete.\(item.id ?? "unknown")")
            }
        }
    }
}

private struct ProfileGalleryPreviewTarget: Identifiable {
    let id = UUID()
    let item: ProfileGalleryItem
}

private struct ProfileGalleryMediaViewerSheet: View {
    let item: ProfileGalleryItem
    @Environment(\.dismiss) private var dismiss
    @State private var loadAttempt = 0

    private var imageURL: URL? {
        guard !item.mediaURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return URL(string: item.mediaURL)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let imageURL {
                AsyncImage(url: imageURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(SkydownLayout.cardPadding)
                    } else if phase.error != nil {
                        imageLoadError
                    } else {
                        SkydownPremiumCircularProgress(tint: .white, colorScheme: .dark, scale: 0.82)
                    }
                }
                .id(loadAttempt)
            } else {
                imageLoadError
            }
        }
        .safeAreaInset(edge: .top, spacing: SkydownLayout.stackSpacingNone) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(item.title)
                        .font(AppTypography.sectionHeadline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    if let caption = item.caption, !caption.isEmpty {
                        Text(caption)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(.white.opacity(0.85))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                SkydownPremiumIconAction(
                    systemImage: "xmark", tint: .white, colorScheme: .dark,
                    size: SkydownLayout.minimumTouchTarget,
                    accessibilityLabel: AppLocalized.text("common.close", fallback: "Close"),
                    action: { dismiss() }
                )
                .accessibilityIdentifier("profile.gallery.viewer.close")
            }
            .padding(SkydownLayout.cardPadding)
            .background(Color.black)
        }
    }

    private var imageLoadError: some View {
        VStack(spacing: SkydownLayout.stackSpacingPill) {
            Image(systemName: "photo")
                .font(.system(size: 44, weight: .bold))
            Text(AppLocalized.text("profile.gallery.load_failed", fallback: "Image could not be loaded."))
                .font(.headline)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("profile.gallery.viewer.error")
            if imageURL != nil {
                Button(AppLocalized.text("videohub.library.retry", fallback: "Try again")) {
                    loadAttempt += 1
                }
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("profile.gallery.viewer.retry")
            }
        }
        .foregroundColor(.white)
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
