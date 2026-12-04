//
//  LogInView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 24.07.25.
//
import SwiftUI

private enum LoginSocialSignInProvider: String, Identifiable {
    case apple
    case google

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .apple: return "apple.logo"
        case .google: return "globe"
        }
    }

    var title: String {
        switch self {
        case .apple:
            return AppLocalized.text("auth.sign_in_apple", fallback: "Sign in with Apple")
        case .google:
            return AppLocalized.text("auth.sign_in_google", fallback: "Sign in with Google")
        }
    }

    var consentSource: String {
        switch self {
        case .apple: return "ios_login_apple"
        case .google: return "ios_login_google"
        }
    }
}

struct LoginView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authManager: AuthManager
    @StateObject private var viewModel = LoginViewModel()
    @State private var showingRegistrationSheet = false
    @State private var pendingSocialProvider: LoginSocialSignInProvider?
    @Environment(\.colorScheme) private var colorScheme

    var entryContext: AuthEntryContext
    var onAuthenticated: (() -> Void)?
    @State private var completedAuthentication = false

    private func localized(_ key: String, _ fallback: String) -> String {
        AppLocalized.text(key, fallback: fallback)
    }

    init(entryContext: AuthEntryContext = .standard, onAuthenticated: (() -> Void)? = nil) {
        self.entryContext = entryContext
        self.onAuthenticated = onAuthenticated
    }

    private func finishAuthentication() {
        guard !completedAuthentication, authManager.userSession?.id != nil else { return }
        completedAuthentication = true
        onAuthenticated?()
        dismiss()
    }

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(spacing: SkydownLayout.sectionSpacing) {
                // Premium-Audit 04.12.: kantenloser, linksbündiger Kopf; die doppelte „Jetzt live“-Box ist entfallen.
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSubtle) {
                    Text(localized("auth.login.welcome", "Welcome to Skydown"))
                        .font(.inter(.largeTitle))
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(
                        localized(
                            entryContext.loginSubtitleLocalization.key,
                            entryContext.loginSubtitleLocalization.fallback
                        )
                    )
                        .font(.inter(.subheadline))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)

                VStack(spacing: SkydownLayout.stackSpacingLoft) {
                    SkydownPremiumTextInput(
                        title: localized("auth.email", "Email"),
                        text: $viewModel.email,
                        colorScheme: colorScheme,
                        placeholder: localized("auth.email.placeholder", "name@example.com"),
                        systemImage: "envelope.fill",
                        accent: AppColors.accentMystic(for: colorScheme),
                        keyboardType: .emailAddress,
                        autocapitalization: .never,
                        accessibilityIdentifier: "login.email",
                        // Premium-Audit 04.12.: Platzhalter als Beispiel statt Wiederholung; Passwörter-App füllt aus.
                        textContentType: .username
                    )

                    SkydownPremiumTextInput(
                        title: localized("auth.password", "Password"),
                        text: $viewModel.password,
                        colorScheme: colorScheme,
                        placeholder: "••••••••",
                        systemImage: "lock.fill",
                        accent: AppColors.accentMystic(for: colorScheme),
                        isSecure: true,
                        autocapitalization: .never,
                        accessibilityIdentifier: "login.password",
                        textContentType: .password
                    )
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)

                if viewModel.isLoading {
                    SkydownStatePanel(title: "Anmeldung wird geprüft", message: "Bitte nicht mehrfach anmelden. Die Kontoantwort steht noch aus.",
                        colorScheme: colorScheme, isLoading: true).padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                } else if let errorMessage = viewModel.errorMessage {
                    SkydownStatePanel(title: "Anmeldung nicht bestätigt", message: errorMessage + "\n\nPrüfe den Hinweis und korrigiere deine Eingaben vor einem neuen Versuch.",
                        colorScheme: colorScheme, tone: .error)
                        .padding(.horizontal, SkydownLayout.screenHorizontalPadding).accessibilityIdentifier("login.error")
                }

                SkydownBrandActionButton(
                    title: localized("auth.sign_in", "Sign in"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isEnabled: !viewModel.isSignInButtonDisabled,
                    isLoading: viewModel.isLoading,
                    action: { Task { await signInAndHydrateSession() } }
                )
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .accessibilityIdentifier("login.submit")

                // Premium-Audit 04.12.: ruhige Staffelung – eine gefüllte Hauptaktion, „oder“, soziale Anmeldung,
                // Registrieren als Textlink, Rechtshinweis zuletzt (Android gleich).
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1)
                    Text(localized("auth.login.or", "or"))
                        .font(.inter(.footnote).weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .lineLimit(1)
                    Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1)
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .accessibilityHidden(true)

                VStack(spacing: SkydownLayout.stackSpacingCompact) {
                    SkydownBrandActionButton(
                        title: localized("auth.sign_in_apple", "Sign in with Apple"),
                        systemImage: "apple.logo",
                        accent: AppColors.text(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !viewModel.isLoading,
                        action: { pendingSocialProvider = .apple }
                    )
                    .accessibilityIdentifier("login.apple")

                    SkydownBrandActionButton(
                        title: localized("auth.sign_in_google", "Sign in with Google"),
                        systemImage: "g.circle.fill",
                        accent: AppColors.text(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !viewModel.isLoading,
                        action: { pendingSocialProvider = .google }
                    )
                    .accessibilityIdentifier("login.google")
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)

                Button { showingRegistrationSheet = true } label: {
                    Text(localized("auth.no_account_register", "No account yet? Register"))
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundStyle(AppColors.accentMystic(for: colorScheme))
                        .lineLimit(1).minimumScaleFactor(0.85)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .contentShape(Rectangle())
                }
                .skydownTactileAction()
                .disabled(viewModel.isLoading)
                .accessibilityIdentifier("login.open_registration")
                .sheet(isPresented: $showingRegistrationSheet) {
                    RegistrationSheet()
                }

                Text(localized("auth.social_legal_notice", "Use Apple or Google for an existing account. New accounts use Register first, where Terms, Privacy and AI data sharing consent are shown before any AI data is sent."))
                    .font(.inter(.caption2).weight(.medium))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                    .accessibilityIdentifier("login.social_legal_notice")

            }
            .padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .background(SkydownScreenBackground(colorScheme: colorScheme))
            .contentShape(Rectangle())
            .skydownDismissKeyboardOnTap()
            .navigationTitle(localized("auth.login.title", "Sign in"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SkydownToolbarActionButton(
                        title: localized("common.cancel", "Cancel"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !viewModel.isLoading,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
            .skydownKeyboardDismissToolbar()
            .onChange(of: viewModel.isAuthenticated) { _, newValue in
                if newValue { finishAuthentication() }
            }
            .onChange(of: authManager.userSession?.id) { _, userID in
                if userID != nil { finishAuthentication() }
            }
        }
        .fancyToast(isPresented: $viewModel.showToast,
                    message: viewModel.toastMessage,
                    style: viewModel.toastStyle)
        .sheet(item: $pendingSocialProvider) { provider in
            SocialSignInConsentSheet(
                provider: provider,
                isLoading: viewModel.isLoading,
                errorMessage: viewModel.errorMessage,
                onCancel: {
                    guard !viewModel.isLoading else { return }
                    pendingSocialProvider = nil
                },
                onContinue: { consent in
                    Task {
                        await signInWithSocialProviderAndHydrateSession(
                            provider,
                            registrationConsent: consent
                        )
                    }
                }
            )
        }
        .accessibilityIdentifier("login.root")
    }

    private func signInAndHydrateSession() async {
        await viewModel.signIn()
        guard viewModel.isAuthenticated else { return }
        _ = await authManager.refreshCurrentUser()
    }

    private func signInWithGoogleAndHydrateSession() async {
        await viewModel.signInWithGoogle()
        guard viewModel.isAuthenticated else { return }
        _ = await authManager.refreshCurrentUser()
    }

    private func signInWithAppleAndHydrateSession() async {
        await viewModel.signInWithApple()
        guard viewModel.isAuthenticated else { return }
        _ = await authManager.refreshCurrentUser()
    }

    private func signInWithSocialProviderAndHydrateSession(
        _ provider: LoginSocialSignInProvider,
        registrationConsent: RegistrationLegalConsent
    ) async {
        switch provider {
        case .apple:
            await viewModel.signInWithApple(registrationConsent: registrationConsent)
        case .google:
            await viewModel.signInWithGoogle(registrationConsent: registrationConsent)
        }

        guard viewModel.isAuthenticated else { return }
        pendingSocialProvider = nil
        _ = await authManager.refreshCurrentUser()
    }
}

private struct SocialSignInConsentSheet: View {
    @ObservedObject private var legalContentStore = LegalContentStore.shared
    @Environment(\.colorScheme) private var colorScheme
    @State private var acceptedTerms = false
    @State private var acceptedPrivacyPolicy = false
    @State private var aiConsentEnabled = false

    let provider: LoginSocialSignInProvider
    let isLoading: Bool
    let errorMessage: String?
    let onCancel: () -> Void
    let onContinue: (RegistrationLegalConsent) -> Void

    private func localized(_ key: String, _ fallback: String) -> String {
        AppLocalized.text(key, fallback: fallback)
    }

    private var canContinue: Bool {
        acceptedTerms && acceptedPrivacyPolicy && !isLoading
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                        Text(localized("auth.social_consent.title", "Before continuing"))
                            .font(AppTypography.sectionTitle).skydownLineHeight(.display)
                            .foregroundColor(AppColors.text(for: colorScheme))

                        Text(localized("auth.social_consent.subtitle", "Apple and Google sign-in can create a new Skydown account. Review these choices before the account is connected."))
                            .font(.inter(.subheadline).weight(.medium))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Text(localized("auth.register.legal.version", "Legal version: \(legalContentStore.settings.resolvedLastUpdatedLabel)"))
                            .font(.inter(.footnote))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))

                        Toggle(isOn: $acceptedTerms) {
                            Text(localized("auth.register.legal.terms", "I accept the Terms (AGB)."))
                        }
                        .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))

                        Toggle(isOn: $acceptedPrivacyPolicy) {
                            Text(localized("auth.register.legal.privacy", "I accept the Privacy Policy."))
                        }
                        .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))
                    }
                    .padding(SkydownLayout.cardPadding)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Toggle(isOn: $aiConsentEnabled) {
                            Text(localized("auth.social_consent.ai_toggle", "Allow AI data sharing with changing AI providers through the Skydown AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu)."))
                        }
                        .toggleStyle(SkydownPremiumToggleStyle(colorScheme: colorScheme))

                        Text(localized("auth.social_consent.ai_disclosure", "Optional AI permission: if you turn this on, Skydown may send your AI prompts, optional file attachments, recent conversation context, account identifier, usage metadata and AI outputs to changing AI providers through the Skydown AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu) so Bot, Visuals and Agent can respond. If this is off, AI stays disabled and no AI request data is sent."))
                            .font(.inter(.footnote).weight(.medium))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(SkydownLayout.cardPadding)
                    .background(AppColors.secondaryBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
                    .accessibilityIdentifier("login.social.ai_disclosure")

                    if let errorMessage,
                       !errorMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(errorMessage)
                            .font(.inter(.footnote).weight(.semibold))
                            .foregroundColor(AppColors.error(for: colorScheme))
                            .padding(SkydownLayout.inlineSurfacePadding)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppColors.error(for: colorScheme).opacity(colorScheme == .dark ? 0.16 : 0.09))
                            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                            .accessibilityIdentifier("login.social.error")
                    }

                    SkydownBrandActionButton(
                        title: provider.title,
                        systemImage: provider.systemImage,
                        accent: provider == .apple ? AppColors.text(for: colorScheme) : AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: canContinue,
                        isLoading: isLoading,
                        action: {
                            onContinue(
                                RegistrationLegalConsent(
                                    acceptedTerms: acceptedTerms,
                                    acceptedPrivacyPolicy: acceptedPrivacyPolicy,
                                    aiConsentEnabled: aiConsentEnabled,
                                    legalVersionLabel: legalContentStore.settings.resolvedLastUpdatedLabel,
                                    consentSource: provider.consentSource
                                )
                            )
                        }
                    )
                    .accessibilityIdentifier("login.social.continue")
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.vertical, SkydownLayout.sectionSpacing)
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme))
            .navigationTitle(provider.title)
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SkydownToolbarActionButton(
                        title: localized("common.cancel", "Cancel"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onCancel
                    )
                }
            }
        }
        .accessibilityIdentifier("login.social_consent.root")
    }
}

#Preview {
    LoginView(entryContext: .standard)
}
