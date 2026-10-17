//
//  Skydown_AppTests.swift
//  Skydown AppTests
//
//  Created by Yang D. Nash on 23.07.25.
//

import Foundation
import Testing
@testable import Skydown_App

struct Skydown_AppTests {

    @Test func zweizweiCatalogKeepsArtistsAndDeduplicatesDanguAlias() async throws {
        let merged = mergeZweizweiArtists([
            "Janno",
            "MAVE",
            "Tangajoe",
            "Dangu61",
            "Dangu",
            "Y.D. Nash",
            "thadude",
            "New Artist"
        ])

        #expect(merged == [
            "JANNO",
            "MAVE040",
            "Tangajoe007",
            "Dangu",
            "Yang D. Nash",
            "ThaDude",
            "New Artist"
        ])
        #expect(merged.filter { $0 == "Dangu" }.count == 1)
        #expect(!merged.contains("Dangu61"))
        #expect(!merged.contains("MAVE"))
        #expect(!merged.contains("Tangajoe"))
        #expect(!merged.contains("Y.D. Nash"))
    }

    @Test func zweizweiAliasesAlwaysResolveToTheSixPublicArtists() async throws {
        #expect(canonicalZweizweiArtistName("Janno") == "JANNO")
        #expect(canonicalZweizweiArtistName("MAVE") == "MAVE040")
        #expect(canonicalZweizweiArtistName("Tangajoe") == "Tangajoe007")
        #expect(canonicalZweizweiArtistName("Dangu61") == "Dangu")
        #expect(canonicalZweizweiArtistName("Y.D. Nash") == "Yang D. Nash")
        #expect(canonicalZweizweiArtistName("thadude") == "ThaDude")
    }

    @Test func videoHubAcceptsOnlyConcreteYouTubeVideoLinks() async throws {
        #expect(isYouTubeVideoURL("https://www.youtube.com/watch?v=aqz-KE-bpKQ"))
        #expect(isYouTubeVideoURL("https://youtu.be/aqz-KE-bpKQ"))
        #expect(isYouTubeVideoURL("https://www.youtube.com/shorts/aqz-KE-bpKQ"))
        #expect(!isYouTubeVideoURL("https://www.youtube.com/@skydown"))
        #expect(!isYouTubeVideoURL("https://vimeo.com/123456"))
        #expect(!isYouTubeVideoURL("https://example.com/watch?v=aqz-KE-bpKQ"))
    }

    @Test func videoHubBuildsStableYouTubePreviewAndEmbedURLs() async throws {
        let videoID = "aqz-KE-bpKQ"

        #expect(skydownYouTubeVideoID(from: "youtu.be/\(videoID)?si=share") == videoID)
        #expect(skydownYouTubeVideoID(from: "https://www.youtube.com/live/\(videoID)") == videoID)
        #expect(skydownYouTubeVideoID(from: "https://www.youtube.com/@skydown") == nil)
        #expect(skydownYouTubeThumbnailURL(from: "https://www.youtube.com/shorts/\(videoID)")?.absoluteString == "https://img.youtube.com/vi/\(videoID)/mqdefault.jpg")
        #expect(skydownYouTubeEmbedURL(from: "https://youtu.be/\(videoID)")?.host == "www.youtube-nocookie.com")
    }

    @Test func sanitizedUsernamePrefersPreferredValueAndClampsToFirestoreLimit() async throws {
        let longName = "  This Display Name Is Definitely Longer Than Thirty Two Chars  "

        let sanitized = FirebaseAuthService.sanitizedUsername(
            longName,
            authUserDisplayName: "Ignored Display Name",
            fallbackEmail: "fallback@example.com"
        )

        #expect(sanitized == "This Display Name Is Definitely")
        #expect(sanitized.count <= 32)
    }

    @Test func sanitizedUsernameFallsBackToEmailPrefixWhenNeeded() async throws {
        let sanitized = FirebaseAuthService.sanitizedUsername(
            nil,
            authUserDisplayName: "   ",
            fallbackEmail: "nash.lioncorna@gmail.com"
        )

        #expect(sanitized == "nash.lioncorna")
    }

    @Test func ownerEmailAlwaysResolvesToOwnerRole() async throws {
        let role = UserRole.resolve(
            from: nil,
            isAdmin: false,
            email: "NASH.LIONCORNA@GMAIL.COM"
        )

        #expect(role == .owner)
        #expect(role.hasStaffAccess)
        #expect(role.hasAdminWorkspaceAccess)
    }

    @Test func screenHeaderSettingsCountOnlyConfiguredSurfaces() async throws {
        let settings = ScreenHeaderSettings(
            homeImageURL: "https://example.com/home.jpg",
            homeEyebrow: "",
            homeTitle: "",
            homeSubtitle: "",
            homeDetail: "",
            musicHubImageURL: "",
            musicHubEyebrow: "Music",
            musicHubTitle: "Hub",
            musicHubSubtitle: "",
            musicHubDetail: "",
            shopImageURL: "",
            shopEyebrow: "",
            shopTitle: "",
            shopSubtitle: "",
            shopDetail: "",
            videoHubImageURL: "",
            videoHubEyebrow: "",
            videoHubTitle: "",
            videoHubSubtitle: "",
            videoHubDetail: ""
        )

        #expect(settings.configuredCount == 2)
        #expect(settings.resolvedHomeImageURL == "https://example.com/home.jpg")
        #expect(settings.resolvedMusicHubEyebrow == "Music")
    }

    @MainActor
    @Test func productionCalculatorComputesLiveQuote() async throws {
        let viewModel = ProductionCalculatorViewModel(
            initialProjectType: .imageFilm,
            initialShootDays: 2,
            initialSelectedExtraIDs: ["drone", "voiceover"]
        )

        #expect(viewModel.selectedClientSegment == .business)
        #expect(viewModel.basePrice == 2_400)
        #expect(viewModel.shootDaysPrice == 1_700)
        #expect(viewModel.extrasPrice == 480)
        #expect(viewModel.totalPrice == 4_580)
        #expect(viewModel.quoteBreakdown.count == 4)
    }

    @MainActor
    @Test func productionCalculatorRequiresSegmentAndProjectBeforeAdvancing() async throws {
        let viewModel = ProductionCalculatorViewModel()

        #expect(viewModel.currentStep == .clientSegment)
        #expect(!viewModel.canAdvance)

        viewModel.advance()
        #expect(viewModel.currentStep == .clientSegment)

        viewModel.selectClientSegment(.business)
        #expect(viewModel.canAdvance)
        viewModel.advance()
        #expect(viewModel.currentStep == .projectType)
        #expect(!viewModel.canAdvance)

        viewModel.selectProjectType(.recruitingVideo)
        #expect(viewModel.canAdvance)

        viewModel.advance()
        #expect(viewModel.currentStep == .shootDays)
    }

    @Test func productionLeadContactRequiresValidLeadData() async throws {
        var draft = ProductionLeadContactDraft(
            name: "Skydown Kunde",
            email: "kunde@example.com",
            company: "Skydown Studio",
            phone: "+49 40 123456",
            message: "Launchfilm fuer Recruiting",
            acceptsContact: true
        )

        #expect(draft.canSubmit)

        draft.email = "kunde"
        #expect(!draft.canSubmit)

        draft.email = "kunde@example.com"
        draft.acceptsContact = false
        #expect(!draft.canSubmit)
    }

    @MainActor
    @Test func productionConsultationPayloadMatchesCallableContract() async throws {
        let viewModel = ProductionCalculatorViewModel(
            initialProjectType: .socialMediaAds,
            initialShootDays: 3,
            initialSelectedExtraIDs: ["subtitles", "social_cuts"]
        )

        guard let quote = viewModel.leadDraft else {
            Issue.record("Expected quote draft")
            return
        }

        let request = ProductionConsultationRequest(
            quote: quote,
            contact: ProductionLeadContactDraft(
                name: "Skydown Kunde",
                email: "kunde@example.com",
                company: "Studio",
                phone: "+49 40 123456",
                message: "Paid Social Launch",
                acceptsContact: true
            )
        )

        let payload = FirebaseAppRequestSubmissionService.productionConsultationPayload(for: request)
        let quotePayload = payload["quote"] as? [String: Any]
        let contactPayload = payload["contact"] as? [String: Any]
        let extrasPayload = quotePayload?["extras"] as? [[String: Any]]

        #expect(payload["kind"] as? String == AppRequestKind.productionConsultation.rawValue)
        #expect(payload["source"] as? String == "ios_production_calculator")
        #expect(contactPayload?["acceptsContact"] as? Bool == true)
        #expect(quotePayload?["clientSegmentId"] as? String == ProductionClientSegment.business.id)
        #expect(quotePayload?["projectTypeId"] as? String == ProductionProjectKind.socialMediaAds.id)
        #expect(quotePayload?["dayRate"] as? Int == ProductionCalculatorCatalog.dayRate)
        #expect(quotePayload?["totalPrice"] as? Int == 3_940)
        #expect(extrasPayload?.count == 2)
    }

    @MainActor
    @Test func productionCalculatorSupportsPrivateBudgets() async throws {
        let viewModel = ProductionCalculatorViewModel(
            initialProjectType: .weddingFilm,
            initialShootDays: 2,
            initialSelectedExtraIDs: ["drone", "social_cuts"]
        )

        #expect(viewModel.selectedClientSegment == .privateClient)
        #expect(viewModel.dayRate == ProductionCalculatorCatalog.privateDayRate)
        #expect(viewModel.basePrice == 1_450)
        #expect(viewModel.shootDaysPrice == 980)
        #expect(viewModel.extrasPrice == 640)
        #expect(viewModel.totalPrice == 3_070)
        #expect(viewModel.leadDraft?.clientSegment == .privateClient)
    }

    @Test func supportRequestRequiresEmailAndMessage() async throws {
        var request = AppSupportRequest(
            name: "Support User",
            email: "support@example.com",
            topic: "Login",
            message: "Ich brauche Hilfe."
        )

        #expect(request.canSubmit)

        request.email = "support"
        #expect(!request.canSubmit)

        request.email = "support@example.com"
        request.message = "   "
        #expect(!request.canSubmit)
    }

    @MainActor
    @Test func hostedCheckoutCancelRestoresPendingCartItems() async throws {
        let authManager = AuthManager(authService: TestAuthService())
        authManager.userSession = User(
            id: "qa-user",
            email: "qa_checkout@example.com",
            username: "qa_checkout",
            registrationDate: .now
        )

        let viewModel = CartViewModel(
            authManager: authManager,
            orderService: TestOrderService(),
            hostedCheckoutService: TestHostedCheckoutService()
        )

        let item = MerchandiseItem(
            id: "qa-merch-item",
            name: "QA Hoodie",
            price: 79.0,
            description: "QA merch item",
            imageURLs: [],
            available: true
        )
        viewModel.items = [
            CartItem(
                item: item,
                size: "M",
                color: nil,
                quantity: 1,
                shopifyVariantId: "gid://shopify/ProductVariant/qa-hoodie-m",
                sku: "QA-HOODIE-M",
                unitPrice: 79.0
            ),
        ]

        let subtotal = viewModel.items.reduce(0) { $0 + ($1.effectiveUnitPrice * Double($1.quantity)) }
        let shippingQuote = try ShippingService.calculateShippingPrice(
            settings: CommerceSettingsStore.shared.settings.shipping,
            countryCode: "DE",
            items: viewModel.items,
            subtotal: subtotal
        )
        let taxRate = CommerceSettingsStore.shared.settings.invoice.taxRate
        let taxAmount = taxRate > 0 ? (subtotal + shippingQuote.price) * (taxRate / (100 + taxRate)) : 0

        let session = await viewModel.startHostedCheckout(
            customerName: "QA User",
            customerEmail: "qa_checkout@example.com",
            whatsApp: "",
            shippingAddress: "QA Street 1\n10115 Berlin\nDeutschland",
            message: "QA checkout",
            paymentMethod: "Stripe",
            subtotalAmount: subtotal,
            shippingAmount: shippingQuote.price,
            taxRate: taxRate,
            taxAmount: taxAmount,
            totalAmount: subtotal + shippingQuote.price,
            isCheckoutAvailable: true
        )

        #expect(session != nil)
        #expect(viewModel.items.isEmpty)

        let restored = viewModel.handleHostedCheckoutRedirect(status: .cancel)

        #expect(restored)
        #expect(viewModel.items.count == 1)
        #expect(viewModel.items.first?.item.name == "QA Hoodie")
    }

}

private struct TestAuthService: AuthServicing {
    func observeAuthState(_ onChange: @escaping @MainActor (User?) -> Void) -> () -> Void { {} }
    func signIn(email: String, password: String) async throws {}
    func signInWithGoogle(preferredUsername: String?, registrationConsent: RegistrationLegalConsent?) async throws {}
    func signInWithApple(preferredUsername: String?, registrationConsent: RegistrationLegalConsent?) async throws {}
    func register(username: String, email: String, whatsApp: String, password: String, registrationConsent: RegistrationLegalConsent) async throws {}
    func updateCurrentProfile(username: String, whatsApp: String?, profileTagline: String?, profileBio: String?, instagramHandle: String?) async throws -> User {
        throw NSError(domain: "TestAuthService", code: 1)
    }
    func updateCurrentAIAccessEnabled(_ enabled: Bool) async throws -> User {
        throw NSError(domain: "TestAuthService", code: 1)
    }
    func signOut() throws {}
    func deleteCurrentAccount() async throws {}
    func fetchCurrentUser() async throws -> User? { nil }
}

private struct TestOrderService: OrderServicing {
    func observeOrders(_ onChange: @escaping @MainActor (Result<[Order], Error>) -> Void) -> () -> Void { {} }
    func submitOrder(
        userEmail: String,
        customerName: String,
        customerEmail: String,
        whatsApp: String,
        shippingAddress: String,
        shippingAddressData: ShippingAddressData,
        shippingZone: String,
        shippingCountryCode: String,
        message: String,
        items: [CartItem],
        paymentMethod: String?,
        paymentStatus: String,
        subtotalAmount: Double,
        shippingAmount: Double,
        taxRate: Double,
        taxAmount: Double,
        totalAmount: Double,
        fulfillmentProvider: String
    ) async throws -> String {
        "qa-order"
    }
    func confirmPayment(orderID: String, paymentMethod: String?, paymentReference: String?) async throws {}
    func toggleCompleted(orderID: String, isCompleted: Bool) async throws {}
    func deleteOrder(orderID: String) async throws {}
}

private struct TestHostedCheckoutService: HostedCheckoutServicing {
    func startCheckout(
        userEmail: String,
        customerName: String,
        customerEmail: String,
        whatsApp: String,
        shippingAddress: String,
        shippingAddressData: ShippingAddressData,
        shippingZone: String,
        shippingCountryCode: String,
        message: String,
        items: [CartItem],
        paymentMethod: String,
        subtotalAmount: Double,
        shippingAmount: Double,
        taxRate: Double,
        taxAmount: Double,
        totalAmount: Double,
        fulfillmentProvider: String,
        platform: String,
        checkoutRequestID: String
    ) async throws -> HostedCheckoutSession {
        HostedCheckoutSession(
            orderID: "qa-order",
            checkoutURL: URL(string: "https://checkout.stripe.com/c/pay/cs_test_qa")!,
            sessionID: "cs_test_qa"
        )
    }
}
