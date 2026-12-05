//
//  SubmitSectionView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import SwiftUI

struct SubmitSectionView: View {
    var isFormValid: Bool
    @Binding var isSubmitting: Bool
    @Binding var showConfirmationDialog: Bool
    var submitAction: () async -> Void  // async closure
    @Environment(\.colorScheme) private var colorScheme

    private var submitEnabled: Bool {
        isFormValid && !isSubmitting
    }

    var body: some View {
        Section {
            SkydownBrandActionButton(
                title: isSubmitting ? "Sende Bestellung..." : "Bestellung abschicken",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: submitEnabled,
                isLoading: isSubmitting,
                font: .inter(.headline),
                cornerRadius: SkydownLayout.messageBubbleRadius,
                verticalPadding: 14,
                action: { showConfirmationDialog = true }
            )
            .confirmationDialog(
                AppLocalized.text("cart.submit_section.send_confirmation", fallback: "Bestätigung senden"),
                isPresented: $showConfirmationDialog,
                titleVisibility: .visible
            ) {
                Button(AppLocalized.text("cart.submit_section.agree", fallback: "Einverstanden")) {
                    Task {
                        await submitAction()
                    }
                }
                Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {}
            } message: {
                Text(AppLocalized.text("cart.submit_section.you_will_be_contacted", fallback: "Sie werden in den nächsten Minuten per E-Mail oder WhatsApp kontaktiert."))
            }
        }
    }
}
