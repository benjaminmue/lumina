# Lumina

**Just another Mac slideshow app.**

Native macOS-Slideshow-App für Apple Silicon. SwiftUI, kein Framework-Ballast. Der einzige
Netzwerkzugriff ist die Update-Suche, und die lässt sich abschalten.

**[lumina.bebamu.ch](https://lumina.bebamu.ch)** zeigt am schnellsten, worum es geht: die Seite
führt Luminas eigene Übergänge unter dem Scrollrad vor, mit derselben Rechnung wie die App.

Kurzfassung auf Deutsch. Die ausführliche Beschreibung samt Messwerten steht im
[englischen README](README.md), damit nicht zwei Fassungen auseinanderlaufen.

## Wozu

macOS hat keine brauchbare eigenständige Slideshow-App. Vorschau kann keine Übergänge,
Fotos will alles erst in seine Mediathek importieren, und Bildschirmschoner lesen nur aus
festen Ordnern. Lumina liest jeden Ordner, spielt ihn im Vollbild ab und vergisst ihn wieder.

## Was sie kann

- Einzelne Bilder, ganze Ordner (wahlweise mit Unterordnern) oder Dateien per Drag and Drop
- Acht Einträge im Übergangsmenü, Standzeit und Übergangsdauer einstellbar; der Übergang läuft
  von 0 bis 5 Sekunden und wird auf 80 Prozent der Standzeit gedeckelt
- Einpassen, Ausfüllen oder Einpassen mit unscharfem Rand
- Ken-Burns-Fahrt, aus oder in drei Stufen, pro Bild reproduzierbar
- Animierte WebP, GIF und APNG werden abgespielt statt als Standbild gezeigt
- Drei Vorlagen: Bildschirmschoner, Diaschau, Präsentation
- Sechs Sprachen, die App folgt der Systemsprache
- Updates installieren sich selbst: jetzt, beim Beenden oder später

## Zusammenstellen

Markieren und Zusammenstellen sind getrennt, wie im Finder: ein Klick markiert, Cmd und
Umschalt erweitern die Markierung, die Pfeiltasten bewegen sie. Entfernt wird mit der
Löschtaste oder dem Kreuz auf der Kachel; entfernte Bilder verschwinden aus dem Raster,
die Dateien bleiben unangetastet. Der Rückweg steht in der Statuszeile. Ein Doppelklick
startet die Slideshow ab diesem Bild.

## Steuerung in der Bibliothek

Markieren und Entfernen sind zwei Schritte, wie im Finder. Markiert wird, worauf sich
die nächste Aktion bezieht; erst die Löschtaste nimmt Bilder aus der Slideshow, und
die Statuszeile bietet den Rückweg an.

| Taste | Funktion |
|---|---|
| Pfeiltasten | Markierung bewegen |
| Umschalt + Klick | Bereich markieren |
| Cmd + Klick | Zur Markierung hinzufügen |
| Cmd A | Alle markieren |
| Umschalt Cmd A | Markierung aufheben |
| Löschtaste | Markierte Bilder aus der Slideshow nehmen |
| Return, Doppelklick | Slideshow ab hier starten |
| Cmd O, Umschalt Cmd O | Bilder hinzufügen, Ordner hinzufügen |
| Cmd R | Slideshow starten |
| Cmd Komma | Einstellungen |

## Steuerung im Player

| Taste | Funktion |
|---|---|
| Leertaste | Pause und weiter |
| Links, oben | Vorheriges Bild |
| Rechts, unten, Return | Nächstes Bild |
| Pos1, Ende | Erstes, letztes Bild |
| Esc | Slideshow beenden |
| Mausbewegung | Steuerung einblenden |

## Installieren

DMG aus den [Releases](https://github.com/benjaminmue/lumina/releases) laden, oder über den
[festen Link](https://github.com/benjaminmue/lumina/releases/latest/download/Lumina.dmg), der
immer auf den neusten Build zeigt. Öffnen und Lumina in den Programme-Ordner ziehen.

### Erster Start: macOS blockiert

Lumina ist ad-hoc signiert, aber **nicht notarisiert**. Gatekeeper hält sie darum mit
*"Apple konnte nicht verifizieren, dass … keine Schadsoftware enthält"* an. Das ist
erwartbar und ohne Apple-Entwicklerkonto nicht zu vermeiden. Freigeben dauert etwa
zehn Sekunden:

1. Lumina doppelklicken. Die Warnung erscheint. Auf **Fertig** klicken, nicht auf
   "In den Papierkorb".
2. **Systemeinstellungen → Datenschutz & Sicherheit** öffnen.
3. Zum Abschnitt **Sicherheit** scrollen. Dort steht jetzt eine Zeile, dass Lumina
   blockiert wurde. Auf **Dennoch öffnen** klicken und mit dem Passwort bestätigen.
4. Lumina erneut doppelklicken und nochmals bestätigen. Danach startet sie normal.

Der frühere Weg über Rechtsklick und "Öffnen" funktioniert nicht mehr, Apple hat ihn
mit macOS 15 entfernt.

Wer das Terminal bevorzugt, entfernt die Quarantäne-Markierung in einem Schritt:

```bash
xattr -d com.apple.quarantine /Applications/Lumina.app
```

Beide Wege bedeuten dasselbe: du bürgst für die App statt Apple. Wenn dir das nicht
geheuer ist, bau sie selbst aus dem Quellcode, das ist ein Befehl.

## Bauen

Voraussetzung: Xcode oder Command Line Tools mit Swift 6, dazu libwebp.

```bash
brew install webp

./scripts/build-app.sh              # baut dist/Lumina.app
./scripts/make-dmg.sh               # baut dist/Lumina-<version>.dmg
swift test                          # 85 Unit-Tests (XCTest braucht Xcode)
```

Ohne libwebp scheitert der Build. Die Bibliothek wird ins Bundle kopiert, die fertige App
braucht Homebrew also nicht.

Veröffentlicht wird über einen Tag `v1.2.3`. Bauen und Signieren laufen in getrennten Jobs,
der Sparkle-Schlüssel liegt nur im freigabepflichtigen Environment `release`. Ablauf und
einmalige Einrichtung: [Releasing](README.md#releasing).

## Bekannte Eigenheiten

- Die Ken-Burns-Fahrt läuft bei Pause bis zu ihrem Endpunkt weiter und bleibt dann stehen.
  Der Bildwechsel selbst pausiert korrekt.
- Entfernen lässt sich nicht mit ⌘Z rückgängig machen; der Rückweg führt über die Statuszeile.
- Beim ersten Zugriff auf Schreibtisch, Dokumente oder Downloads fragt macOS einmal nach Erlaubnis.

Protokoll mitlesen: `log stream --predicate 'subsystem == "ch.bebamu.lumina"'`

## Lizenz

MIT, siehe [LICENSE](LICENSE).
