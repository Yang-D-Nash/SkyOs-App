//
//  CartItemSectionView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import SwiftUI

struct CartItemSectionView: View {
    @ObservedObject var cartVM: CartViewModel

    var body: some View {
        Section(AppLocalized.text("cart.cart_item_section.your_cart", fallback: "Dein Warenkorb")) {
            if cartVM.items.isEmpty {
                Text(AppLocalized.text("cart.cart_item_section.cart_is_empty", fallback: "Warenkorb leer.")).foregroundColor(.gray)
            } else {
                ForEach(cartVM.items) { cartItem in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(cartItem.item.name)
                            Text(
                                "Größe: \(cartItem.size)\(cartItem.color.map { ", Farbe: \($0)" } ?? ""), Anzahl: \(cartItem.quantity)"
                            )
                                .font(.inter(.subheadline))
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Text(String(format: "€ %.2f", cartItem.effectiveUnitPrice * Double(cartItem.quantity)))
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { cartVM.removeItem(cartVM.items[$0]) }
                }
            }
        }
    }
}
