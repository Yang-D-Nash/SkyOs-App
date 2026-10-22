# Routenaufnahme — erster Durchgang 22.10.2026

Quelle: tatsächlich verdrahtete NavHost-Ziele in Android `ui/SkydownApp.kt` und
iOS `Views/MainTabView.swift`, nicht nur die vorhandenen Screen-Dateien.
Dies ist die Shellaufnahme, noch nicht die vollständige Unterseiten-/Rollenmatrix.

| Appziel | iOS | Android | Nächster Vertragsabgleich |
| --- | --- | --- | --- |
| Home | MainTab.hub / HomeView | home / HomeScreen | Ownerworkflow, Medien, Direktziele |
| Musik | MainTab.zweizwei / ZweizweiTabView | music / ZweizweiMusicLaneScreen | Catalog-/Artist-/Studiorückwege |
| Video | MainTab.skydown / VideoHubTabView | video / VideoHubScreen | Player, Editor, Detailziele |
| Merch | MainTab.merch / ShopView | shop / ShopScreen | vollständige Owner-/Readinesspfade |
| Tools/KI | MainTab.tools / AIHubView | ai / AiHubScreen | Bot/Agent und Verlaufsverträge |
| Warenkorb | MainPresentedSheet.cart | cart / CartScreen | Wiederaufnahme/Auswahl/Serverstatus |
| Settings | MainPresentedSheet.settings | settings / SettingsScreen | Unterbereiche und Rollen |
| Profil | MainPresentedSheet.profile | profile / ProfileScreen | Edit-/Galerie-/Destruktivpfade |
| Auth | MainPresentedSheet.login(context) | authSheet mit Kontext | gleiche Zugriffsrückkehr/Sessionbindung |
| Nutzerchat | MainPresentedSheet.chats / DirectChatView | kein entsprechendes NavHost-Ziel | Android-Inbox/Thread/Moderation offen |
| Ownerhub | eigener iOS-Settings/Ownerpfad | ownerHub / OwnerHubScreen | Zugriff/Tools/gleiches Ziel aus Settings |

Android hat neun direkte NavHost-Ziele. Auth, Bestellungen und mehrere weitere
Dialoge werden zusätzlich über lokale Zustände geöffnet; sie dürfen im nächsten
Aufnahmeschritt nicht durch reine NavHost-Zählung unterschlagen werden.
Tabreihenfolge beider Shells: Merch, Musik, Home, Video, Tools.

## Noch aufzunehmende Vertiefung

- Home-Direktaktionen, Deep Links und Zurückverhalten.
- Artistprofil, Artisteditor, Studio/Nicma, Beats und Anfragen.
- Videoplayer/Reel/Original, Equipment, Kooperation, Rechner und Ownerbibliothek.
- Alle Shopeditoren, Bestellungen/Belege, Fulfillment und Kostenfreigaben.
- Nutzerchat-Unterseiten und KI-History/Agent/Anhänge/Export.
- Settings-Unterbereiche, Mitgliedschaft/Restore, Legal und Kontoaktionen.

Status pro Einstieg: Implementierung teilweise vorhanden; kein automatisches
„abgenommen“ aus der Routenaufnahme. Bisherige Betreiber-Sichtprüfungen bleiben
anerkannt, ihre konkrete Versionszuordnung ist weiterhin offen.
