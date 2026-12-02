# worker-audiveris

Arbeitspferd von AIbex AIBOS (Typ `worker`, `kind: script`, Version 0.1.0): [Audiveris](https://github.com/Audiveris/audiveris) 5.11.0, ein Programm zur Notenerkennung (OMR). Es liest gescannte oder fotografierte Noten (PDF, PNG, JPEG, TIFF) und schreibt MusicXML. Das macOS-Paket von Audiveris bringt sein eigenes Java mit; ein Java im System ist nicht nötig.

**Nur Apple Silicon** (Mac mit M1 oder neuer). Auf anderen Rechnern bricht das setup mit einer Meldung ab.

## Holen

```bash
aibos --fetch worker-audiveris --from <pfad-zu-diesem-repo>
```

Das setup lädt `Audiveris-5.11.0-macosx-arm64.dmg` (85 MB) aus dem GitHub-Release von Audiveris, prüft die SHA-256-Prüfsumme, kopiert `Audiveris.app` (162 MB) in die Installation und legt `bin/audiveris` an.

**Lizenz von Audiveris:** GNU AGPL 3.0. Das DMG fragt beim Öffnen nach der Zustimmung; das setup beantwortet die Frage mit „Akzeptieren“. Wer das Paket holt, stimmt damit der AGPL 3.0 für Audiveris zu. Dieses Paket selbst (die Skripte) steht unter Apache-2.0.

## Aufruf

Über den Weiterleiter `~/.aibos/bin/audiveris`:

```bash
~/.aibos/bin/audiveris -batch -export -output <ordner> -- <scan.pdf>
```

Ergebnis: `<ordner>/<name>.mxl` (bei mehreren Sätzen `<name>.mvt<n>.mxl`) und das Buch `<name>.omr`. Ein Lauf für eine Seite dauert etwa 15 Sekunden. Audiveris erkennt Noten, Pausen, Taktarten und Text; Akkordsymbole und verschachtelte Wiederholungen oft nicht zuverlässig. Das Ergebnis ist ein Entwurf, den man gegen den Scan prüft.

## Grenzen

- Eine neue Version von Audiveris ist eine neue Version des Pakets.
- Einstellungen schreibt Audiveris nach `~/Library/Application Support/AudiverisLtd/`; sie bleiben beim Entfernen.
