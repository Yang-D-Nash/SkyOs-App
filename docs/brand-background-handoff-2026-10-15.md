# Hintergrund und Typografie: Quelltextstand

Die als Freisteller benannte Skydown-PNG und das gebündelte SkydownBrandLogo besitzen laut
`sips -g hasAlpha` keinen Alphakanal. Figma zeigte deshalb einen schwarzen Bildkasten.

Der native SkydownAtmosphereBackdrop nutzt jetzt das Original als Helligkeitsmaske einer
Markenfarbfläche. Schwarze Bereiche werden transparent. Das Seitenverhältnis 868:1024 bleibt
erhalten; Breite wird durch verfügbare Breite und Höhe begrenzt, Position mittig. Dekoration
bleibt nicht interaktiv und für Accessibility verborgen. Keine neue Medienübertragung.

Verwendungsstellen im Quelltext: Home, Music, Shop, MainTabView und LaunchScreenView. Dies sind
statische Befunde, kein Beleg für die tatsächliche Sichtbarkeit auf allen Screens.

Separate BrandMarkTile-Kacheln im breiten Hero sind weiterhin eine andere Darstellung; sie wurden
nicht stillschweigend verändert. Android hat diese Hintergrundänderung noch nicht erhalten.

Zusammen mit der vorherigen Typografieänderung vollständig für generisches iOS-Gerät gebaut:
`/tmp/skyos-iphone-20261015.QGZGEM/brand-type-background-build.log`.
Kein funktionaler Test, keine Installation, kein Deployment. Eine erfolgreiche Kompilierung
beweist nicht die visuelle Qualität der Maskierung oder große-Schrift-Layouts.

Figma-Board 10:38 bleibt unvollständig: SF-Pro-Texte fehlen im Export, weitere Korrekturen durch
Starter-MCP-Limit blockiert. Keine visuelle Freigabe aus diesem Board ableiten. Bestehende
Richtung 6:20 dient als Atmosphäre, nicht als unverändert zu kopierende Layoutvorlage.
