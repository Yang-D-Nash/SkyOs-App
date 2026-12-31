import SwiftUI

/// A local character pad, deliberately independent of the system text input service.
struct GodaiKeypad: View {
    let insert: (String) -> Void
    let delete: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.colorScheme) private var scheme
    @State private var page = 0
    @State private var shifted = false

    private var pages: [String] {
        let latin = ["qwertyuiopasdfghjklzxcvbnm,.?", "1234567890+-*/()#=!?.,:;'@%&",
                     "äöüßáéíóúàèìòùâêîôûãõñçëïÿæœåąęćłńśźżğış"]
        let kana = ["あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをん、。？",
                    "がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽゃゅょっぁぃぅぇぉー"]
        return locale.language.languageCode?.identifier == "ja" ? kana + latin : latin
    }

    var body: some View {
        let characters = Array(pages[page % pages.count])
        VStack(spacing: 5) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 40), spacing: 4)], spacing: 5) {
                ForEach(characters.indices, id: \.self) { i in
                    let letter = String(characters[i])
                    let character = shifted ? letter.uppercased(with: locale) : letter
                    Button {
                        insert(character)
                        shifted = false
                    } label: {
                        Text(verbatim: character)
                            .font(.body.weight(.medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color.primary.opacity(scheme == .dark ? 0.12 : 0.07), in: RoundedRectangle(cornerRadius: 9))
                    }
                }
            }
            ViewThatFits(in: .horizontal) {
                controls(shiftAvailable: characters.contains(where: \.isLowercase), inlineSpace: true)
                VStack(spacing: 5) {
                    controls(shiftAvailable: characters.contains(where: \.isLowercase), inlineSpace: false)
                    space
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(String(localized: "godai.local.keyboard"))
    }

    private var space: some View {
        Button { insert(" ") } label: {
            Text(String(localized: "godai.local.space"))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color.primary.opacity(scheme == .dark ? 0.12 : 0.07), in: RoundedRectangle(cornerRadius: 9))
        }
    }

    private func controls(shiftAvailable: Bool, inlineSpace: Bool) -> some View {
        HStack(spacing: 5) {
            Button {
                shifted = false
                page = (page + 1) % pages.count
            } label: {
                Image(systemName: "character").frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(String(localized: "godai.local.more"))
            if shiftAvailable {
                Button { shifted.toggle() } label: {
                    Image(systemName: shifted ? "shift.fill" : "shift")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityAddTraits(shifted ? .isSelected : [])
            }
            if inlineSpace { space } else { Spacer(minLength: 0) }
            Button { insert("\n") } label: {
                Image(systemName: "return").frame(minWidth: 44, minHeight: 44)
            }
            Button(action: delete) {
                Image(systemName: "delete.left").frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(String(localized: "godai.local.delete"))
            .buttonRepeatBehavior(.enabled)
        }
    }
}
