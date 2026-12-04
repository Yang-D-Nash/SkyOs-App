import SwiftUI

struct ProfileView: View {
    @ObservedObject private var authManager: AuthManager
    @StateObject private var viewModel: UserProfileViewModel
    @ObservedObject private var legalContentStore = LegalContentStore.shared
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.openURL) private var openURL
    @State private var showsActivity = false
    @State private var galleryPage = 0
    @State private var pendingImagePickerTarget: ProfileImagePickerTarget?
    @State private var galleryPreviewTarget: ProfileGalleryPreviewTarget?
    @Namespace private var galleryHeroNamespace
    @State private var pendingGalleryDeletion: ProfileGalleryItem?
    @State private var profileFeedback: ProfileFeedbackSignal?
    #if DEBUG
    private let isUITestMode = ProcessInfo.processInfo.arguments.contains("-ui_test")
        || ProcessInfo.processInfo.arguments.contains("-ui_test_role_matrix")
        || ProcessInfo.processInfo.arguments.contains("-ui_test_profile_crud")
    #else
    private let isUITestMode = false
    #endif
    private let onOpenSettings: (() -> Void)?

    private var galleryPageCount: Int { max(1, (viewModel.filteredItems.count + 7) / 8) }
    private var avatarRemovalContext: ProfileAvatarRemovalContext {
        .init(uid: authManager.userSession?.id, accountRevision: viewModel.accountRevision,
              imageURL: viewModel.currentUser?.profileImageURL)
    }
    private var currentGalleryPage: Int { min(max(0, galleryPage), galleryPageCount - 1) }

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

                    if let profileFeedback {
                        ProfileFeedbackCard(message: profileFeedback.message, failed: profileFeedback.failed, colorScheme: colorScheme) {
                            self.profileFeedback = nil
                        }
                    }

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
                    SkydownDisclosureSection(
                        title: localized("profile.activity.title", "Activity"),
                        systemImage: "chart.bar", colorScheme: colorScheme,
                        isExpanded: $showsActivity
                    ) {
                        VStack(spacing: SkydownLayout.stackSpacingComfortable) {
                            personalDashboardSection
                            personalHistorySection
                        }
                    }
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
            .onChange(of: viewModel.filteredItems.map(\.id)) { _, _ in galleryPage = 0 }
            .skydownDismissKeyboardOnTap()
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .identity))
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
            await authManager.refreshCurrentUser(maxAge: 120)
            viewModel.configure(user: authManager.userSession)
        }
        .onReceive(authManager.$userSession) { user in
            viewModel.configure(user: user)
        }
        .modifier(ProfileFeedbackObservation(model: viewModel, feedback: $profileFeedback))
        .onChange(of: viewModel.accountRevision) { _, _ in
            profileFeedback = nil; pendingImagePickerTarget = nil
            pendingGalleryDeletion = nil; galleryPreviewTarget = nil; galleryPage = 0
        }
        .sheet(item: $pendingImagePickerTarget) { target in
            let revision = viewModel.accountRevision
            SingleImagePicker { provider in
                handlePickedImageProvider(provider, for: target, revision: revision)
            }
        }
        .fullScreenCover(item: $galleryPreviewTarget) { target in
            ProfileGalleryMediaViewerSheet(target: target)
                .skydownHeroDestination(target.sourceID, in: galleryHeroNamespace)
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
        for target: ProfileImagePickerTarget,
        revision: Int
    ) {
        pendingImagePickerTarget = nil

        guard let temporaryFileURL else {
            return
        }

        Task {
            do {
                defer { try? FileManager.default.removeItem(at: temporaryFileURL) }
                guard revision == viewModel.accountRevision else { return }
                let data = try await PickedImageUploadPreparation.normalizedJPEGData(fromTemporaryFileURL: temporaryFileURL)
                guard revision == viewModel.accountRevision else { return }
                switch target {
                case .avatar:
                    await viewModel.uploadAvatar(data: data)
                case .gallery:
                    await viewModel.uploadGalleryImage(data: data)
                }
            } catch {
                await MainActor.run {
                    guard revision == viewModel.accountRevision else { return }
                    viewModel.reportUploadError(error)
                }
            }
        }
    }

    private var profileBackdropURL: URL? {
        let candidates = [
            viewModel.currentUser?.profileImageURL,
            viewModel.filteredItems.first?.thumbnailURL,
            viewModel.filteredItems.first?.mediaURL
        ]
        for candidate in candidates {
            guard let value = candidate?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !value.isEmpty,
                  let url = URL(string: value),
                  ["https", "http"].contains(url.scheme?.lowercased() ?? ""),
                  !(url.host?.isEmpty ?? true) else { continue }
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
        if !user.normalizedAISubscriptionProvider.isEmpty { return localized("profile.ai_status.provider_linked", "Provider linked") }
        return localized("profile.ai_status.base", "Base access")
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
        let backdropURL = profileBackdropURL
        let photoHeight = dynamicTypeSize.isAccessibilitySize
            ? SkydownCinemaTokens.heroPhotoAccessibleHeight : SkydownCinemaTokens.heroPhotoHeight

        return VStack(spacing: 0) {
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    if backdropURL != nil {
                        // Reserve through the transparent stop before any identity content begins.
                        Color.clear
                            .frame(height: photoHeight * SkydownCinemaTokens.photoBottomClear)
                            .accessibilityHidden(true)
                    }

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                        let metaLayout = dynamicTypeSize.isAccessibilitySize
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
                            : AnyLayout(HStackLayout(spacing: 10))
                        metaLayout {
                            ProfileMetaPill(title: localized("profile.role", "Role"), value: roleTitle)
                                .accessibilityIdentifier("profile.role_pill")
                            ProfileMetaPill(title: localized("profile.plan", "Plan"), value: planTitle)
                                .accessibilityIdentifier("profile.plan_pill")
                        }

                        let identityLayout = dynamicTypeSize.isAccessibilitySize
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
                            : AnyLayout(HStackLayout(alignment: .bottom, spacing: 16))
                        identityLayout {
                            ProfileAvatarView(
                                imageURL: viewModel.currentUser?.profileImageURL,
                                fallbackText: viewModel.currentUser?.username ?? "G",
                                size: 96,
                                colorScheme: colorScheme
                            )

                            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                                // Name nie zerstückeln: größte Bodoni-Stufe, die in eine Zeile passt (wie Künstlerseite).
                                ViewThatFits(in: .horizontal) {
                                    if backdropURL != nil && !dynamicTypeSize.isAccessibilitySize {
                                        ForEach(ArtistHeroNameSizes.steps, id: \.self) { size in
                                            Text(viewModel.currentUser?.username ?? "Profil")
                                                .font(AppTypography.cinemaEntryTitle(size: size))
                                                .lineLimit(1).fixedSize(horizontal: true, vertical: false)
                                        }
                                    }
                                    Text(viewModel.currentUser?.username ?? "Profil")
                                        .font(AppTypography.sectionTitle)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                    .accessibilityAddTraits(.isHeader)
                                    .foregroundColor(AppColors.text(for: colorScheme))

                                if let tagline = viewModel.currentUser?.profileTagline, !tagline.isEmpty {
                                    Text(tagline)
                                        .font(.subheadline.weight(.bold))
                                        .fixedSize(horizontal: false, vertical: true)
                                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                }

                                if let bio = viewModel.currentUser?.profileBio, !bio.isEmpty {
                                    Text(bio)
                                        .font(.body)
                                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                                        .fixedSize(horizontal: false, vertical: true)
                                }

                                let linkLayout = dynamicTypeSize.isAccessibilitySize
                                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                                    : AnyLayout(HStackLayout(spacing: 8))
                                linkLayout {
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
                            ProfileMetaPill(title: "Links", value: "\((instagramURL == nil ? 0 : 1) + (whatsAppURL == nil ? 0 : 1))")
                        }
                    }
                    .padding(SkydownCinemaTokens.worldStagePadding)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            // Fix Hänger: Das randlose Foto liegt im Hintergrund (wie Künstlerseite) und nimmt nicht am Layout teil –
            // `containerRelativeFrame` im ZStack-Layout konnte eine Layout-Schleife auslösen.
            .background(alignment: .top) {
                if let backdropURL {
                    SkydownWorldPhoto(colorScheme: colorScheme, world: .identity,
                        imageURL: backdropURL.absoluteString, imageName: nil)
                        .frame(height: photoHeight)
                        .containerRelativeFrame(.horizontal)
                        .allowsHitTesting(false)
                }
            }
            if viewModel.canEditCurrentProfile {
                ProfileHeaderActions(colorScheme: colorScheme, isEditing: viewModel.isEditing,
                    canEdit: !viewModel.isSavingProfile && !isUploadingImageFlow,
                    canUpload: !viewModel.isSavingProfile && !isUploadingImageFlow,
                    hasAvatar: !(viewModel.currentUser?.profileImageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true),
                    removalContext: avatarRemovalContext,
                    onEdit: { viewModel.setEditing(!viewModel.isEditing) },
                    onAvatar: { pendingImagePickerTarget = .avatar },
                    onGallery: { pendingImagePickerTarget = .gallery },
                    onRemoveAvatar: { context in
                        guard context == avatarRemovalContext else { return }
                        Task {
                            guard context == avatarRemovalContext, viewModel.canEditCurrentProfile,
                                  !viewModel.isSavingProfile, !isUploadingImageFlow else { return }
                            await viewModel.deleteAvatar()
                        }
                    })
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                    ForEach(Array(viewModel.filteredItems.dropFirst(currentGalleryPage * 8).prefix(8))) { item in
                        ProfileMediaGridTile(
                            item: item,
                            colorScheme: colorScheme,
                            canDelete: viewModel.canEditCurrentProfile,
                            onOpen: {
                                if item.id != nil { SkydownHeroFeedback.open() }
                                galleryPreviewTarget = ProfileGalleryPreviewTarget(item: item, gallery: viewModel.filteredItems)
                            }
                        ) {
                            pendingGalleryDeletion = item
                        }
                    }
                }
                .skydownHeroScope(galleryHeroNamespace)
                if galleryPageCount > 1 {
                    SkydownPageControls(page: $galleryPage, pageCount: galleryPageCount)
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

            SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
                ProfileMetricCard(title: localized("profile.dashboard.membership", "Membership"), value: membershipStatusTitle, colorScheme: colorScheme)
                ProfileMetricCard(title: localized("profile.dashboard.ai", "AI"), value: aiSystemStatusTitle, colorScheme: colorScheme)
            }
            SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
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

                SkydownToggleRow(
                    title: localized("profile.ai_toggle.title", "Allow AI data sharing"),
                    isOn: $viewModel.aiAccessEnabledDraft, colorScheme: colorScheme,
                    subtitle: localized("profile.ai_toggle.subtitle", "On sends AI prompts, optional attachments, recent context, account ID, usage metadata and outputs to changing AI providers through the 22kydwn AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu). Off blocks Bot, Visuals and Agent.")
                )
            }
            .disabled(viewModel.isSavingProfile)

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


private extension String {
    func trimmingPrefix(_ prefix: String) -> String {
        hasPrefix(prefix) ? String(dropFirst(prefix.count)) : self
    }
}
