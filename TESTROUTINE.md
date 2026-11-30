# Teefax - Testroutine

Vor jedem Release vollständig durchführen. Automatisierte Tests zuerst,
dann manuelle Checks in der Reihenfolge der Liste.

---

## 1. Vorbereitung

- [ ] `teefax.exe` frisch kompiliert (Release-Build, kein Debug)
- [ ] `teefax.ini` im selben Ordner leer oder nicht vorhanden
- [ ] Lautsprecher / Kopfhörer aktiv und Lautstärke hörbar eingestellt
- [ ] Kein anderes `teefax.exe` im Hintergrund aktiv

---

## 2. Automatisierte Smoke-Tests

```
test_teefax.bat
```

- [ ] Alle Tests bestanden (0 Fehlschläge)

Bei Fehlschlägen: Ursache ermitteln, beheben, Skript erneut ausführen, bevor weitergemacht wird.

---

## 3. Anzeige & Ausgabe

### 3.1 Startmeldung und Fortschrittsbalken

```
teefax 5s
```

- [ ] Startmeldung erscheint mit korrekter Versionsnummer
- [ ] Countdown-Anzeige (`Remaining: 5s`) erscheint
- [ ] Zielzeit wird in der Startmeldung angezeigt (z. B. `(bis 14:23:07)`)
- [ ] Fortschrittsbalken füllt sich von links nach rechts
- [ ] Kein Flackern, keine Zeichenmüll-Ausgabe
- [ ] Fenster-Titelleiste zeigt verbleibende Zeit

### 3.2 Abschlussanzeige

- [ ] Balken zeigt am Ende `[##############################]` (vollständig gefüllt)
- [ ] Abschlussmeldung (`Timer finished.` o. ä.) erscheint auf einer neuen Zeile
- [ ] Kein Zeichenmüll zwischen Balken und Abschlussmeldung

### 3.3 Zeitformate in der Ausgabe

```
teefax 1h30m --mute --nomsg
```

- [ ] Startmeldung zeigt `1h 30m` (oder äquivalent)
- [ ] Countdown zählt korrekt herunter

```
teefax 2m30s --mute --nomsg
```

- [ ] Kombination aus Minuten und Sekunden korrekt angezeigt

### 3.4 Fenstertitel mit benutzerdefinierter Notiz

```
teefax 10s --mute --nomsg "Tee fertig"
```

- [ ] Fenstertitel zeigt verbleibende Zeit + Auszug der Notiz

### 3.5 Zweite nackte Zahl als Notiz, nicht als zusätzliche Zeit

```
teefax 3 3 --mute
```

- [ ] Timer läuft **3 Sekunden**, nicht 6 Sekunden
- [ ] Fenstertitel und Benachrichtigungsfenster zeigen die Notiz „3"

```
teefax 1h 30m --mute --nomsg
```

- [ ] Timer läuft **90 Minuten** (Zeitangaben mit Einheit summieren sich weiterhin wie gewohnt)

---

## 4. Ton (Sound)

### 4.1 Eingebetteter Ton

```
teefax 2s
```

- [ ] Alarm ertönt nach Ablauf (eingebetteter Ton)
- [ ] Benachrichtigungsfenster erscheint
- [ ] Ton ist sauber, kein Knacken oder Abbruch

### 4.2 Benutzerdefinierter Ton

```
teefax 2s --sound "C:\Windows\Media\chimes.wav"
```

- [ ] Externe WAV-Datei wird abgespielt

### 4.3 Alarm-Wiederholung

```
teefax 2s --alarm-repeat 3 --alarm-interval 1
```

- [ ] Alarm ertönt 3-mal mit je ~1 Sekunde Abstand

```
teefax 2s --alarm-repeat abc
teefax 2s --alarm-repeat -5
```

- [ ] Warnung auf `stderr` (`invalid --alarm-repeat value`), Alarm ertönt jeweils einmal (Fallback: 1)

### 4.4 Kein Ton

```
teefax 2s --mute
```

- [ ] Kein Ton, Benachrichtigungsfenster erscheint trotzdem

### 4.5 Asynchroner Ton

```
teefax 2s --async
```

- [ ] Timer endet, Ton startet (Programm beendet sich ggf. vor Ende des Tons, Ton und MessageBox gleichzeitig, OK)

---

## 5. Benachrichtigungsfenster

```
teefax 2s --mute
```

- [ ] MessageBox erscheint nach Ablauf
- [ ] Titel lautet `Teefax`
- [ ] Text enthält die Standardmeldung
- [ ] Fenster erscheint im Vordergrund

```
teefax 2s --mute "Tee ist fertig!"
```

- [ ] Benutzerdefinierter Text erscheint in der MessageBox

```
teefax 2s --mute --nomsg
```

- [ ] Kein Benachrichtigungsfenster

---

## 6. Zielzeit (--at)

```
teefax --at HH:MM    (ca. 1-2 Minuten in der Zukunft)
```

- [ ] Countdown läuft bis zur angegebenen Uhrzeit
- [ ] Startmeldung zeigt korrekte Zielzeit

```
teefax --at HH:MM    (Uhrzeit liegt in der Vergangenheit → morgen)
```

- [ ] Suffix `(morgen)` / `(tomorrow)` erscheint in der Ausgabe

```
teefax --at 1999-01-01
```

- [ ] Fehlermeldung, Exit-Code 1 (vergangenes Datum)

---

## 7. Schleife (--loop)

```
teefax 2s --loop 3 --mute --nomsg
```

- [ ] Timer läuft exakt 3-mal durch
- [ ] Durchlaufzähler (`Loop 1`, `Loop 2`, `Loop 3`) wird angezeigt
- [ ] Nach dem 3. Durchlauf: Abschlussmeldung, Programm beendet sich

```
teefax 2s --loop --mute --nomsg
```

- [ ] Timer läuft unbegrenzt
- [ ] `Strg+C` beendet das Programm sauber (kein hängender Prozess)

```
teefax 1s --loop --for 5s --mute --nomsg
```

- [ ] Timer läuft mehrfach durch und endet nach ca. 5 Sekunden Gesamtlaufzeit automatisch (4–5 Durchläufe)
- [ ] Exit-Code 0

```
teefax 5s --loop --for 7s --mute --nomsg
```

- [ ] Genau 2 Durchläufe (5s + 5s = ~10s); zweiter Durchlauf startet bei ~5s, also noch innerhalb der 7s-Grenze
- [ ] Exit-Code 0

```
teefax --daily HH:MM --for 1m    (HH:MM ca. 2 Minuten in der Zukunft)
```

- [ ] Programm beendet sich sofort mit `Zaehler beendet.`, da der nächste Termin außerhalb der --for-Zeit liegt
- [ ] Exit-Code 0

```
teefax 1s --for 3s --mute --nomsg
```

- [ ] Fehlermeldung (`--for erfordert --loop ...`), Exit-Code 1

---

## 8. Voralarm (--prealarm)

```
teefax 10s --prealarm 5 --mute --nomsg
```

- [ ] In den letzten 5 Sekunden ertönt jede Sekunde ein kurzer Beep
- [ ] Erster Beep ertönt gleichzeitig mit dem Anzeigewechsel auf `5s` (nicht erst bei `4s`), **auch mit `--mute`** (Regressionstest: Treiber-Vorwärmung darf nicht an `--mute` gekoppelt sein)
- [ ] Letzter Beep endet **ohne Knacken oder Klicklaut** (Regressionstest: saubere Beendigung der Wiedergabe)
- [ ] Beep auch über Bluetooth-Kopfhörer hörbar (BT-Kopfhörer aus dem Ruhezustand verwenden)

```
teefax 10s --prealarm 5 --nomsg
```

(ohne `--mute`, damit auch der Hauptalarm hörbar ist)

- [ ] Voralarm-Beeps wie oben, **kein Knacken** zwischen letztem Beep und Hauptalarm
- [ ] Hauptalarm setzt unmittelbar nach dem letzten Beep ein, kein Aussetzer

```
teefax 2s --prealarm 5 --mute --nomsg
```

- [ ] Kein Absturz (Timer kürzer als Voralarmfenster), Exit 0
- [ ] Zwei Beeps ertönen (so viele wie die Timerzeit hergibt)
- [ ] Kein Knacken nach dem letzten Beep

---

## 9. Täglicher Alarm (--daily)

```
teefax --daily HH:MM    (ca. 1 Minute in der Zukunft)
```

- [ ] Countdown läuft bis zur angegebenen Uhrzeit
- [ ] Nach Ablauf: Timer wartet automatisch auf den nächsten Zeitpunkt (loop)
- [ ] `Strg+C` beendet sauber

---

## 10. Wiederholender Alarm (--every)

```
teefax --every mon,fri 08:00    (nächsten passenden Wochentag abwarten oder kurz in Zukunft setzen)
```

- [ ] Startmeldung zeigt Wochentage und Uhrzeit
- [ ] Countdown läuft bis zum nächsten passenden Zeitpunkt
- [ ] Nach Ablauf: Timer wartet automatisch auf den übernächsten Termin (loop)
- [ ] `Strg+C` beendet sauber

```
teefax --every 1,15 09:00    (1. und 15. des Monats)
```

- [ ] Startmeldung zeigt Monatstage und Uhrzeit

```
teefax --every xyz
```

- [ ] Fehlermeldung, Exit-Code 1

```
teefax --every mon,1
```

- [ ] Fehlermeldung (gemischte Wochentag- und Monatstag-Angabe), Exit-Code 1

---

## 11. Aktionen nach Ablauf

### 11.1 Datei öffnen

```
teefax 2s --mute --nomsg --open "C:\Windows\notepad.exe"
```

- [ ] Notepad öffnet sich nach Ablauf

```
teefax 2s --mute --nomsg --open "C:\___nx___\datei.txt"
```

- [ ] Fehlermeldung (Datei nicht gefunden), kein Absturz, Exit 0

```
teefax 5s --loop 2 --mute --nomsg --open "C:\___nx___\datei.txt"
```

- [ ] `Warnung: Datei ... nicht gefunden` erscheint **beim Start** (vor dem Balken)
- [ ] Schleife läuft beide Runden durch, Fehlermeldung erscheint nach Abschluss aller Durchläufe

### 11.2 Konsolenbefehl

```
teefax 2s --mute --nomsg --cmd "echo teefax_cmd_test_ok"
```

- [ ] Befehl wird ausgeführt, Ausgabe erscheint in der Konsole

```
teefax 2s --mute --nomsg --cmd "notepad.exe"
```

- [ ] Notepad öffnet sich nach Ablauf *(Programm wartet auf Schließen von Notepad erwartet)*

### 11.3 Fensterfokus (--focus)

```
:: Notepad öffnen, dann:
teefax 5s --mute --nomsg --focus "Editor"
```

- [ ] **Keine** `Warnung: Fenster ... nicht gefunden` erscheint (Fenster ist offen)
- [ ] Nach Ablauf: Notepad-Fenster erscheint im Vordergrund

```
teefax 5s --mute --nomsg --focus "___nichtvorhanden___"
```

- [ ] `Warnung: Fenster ... nicht gefunden` **erscheint** beim Start
- [ ] Nach Ablauf: Warnung erscheint erneut, Timer endet normal (kein Absturz, Exit 0)

```
teefax 5s --loop 2 --mute --nomsg --focus "___nichtvorhanden___"
```

- [ ] Warnung erscheint nach der Startmeldung und **einmalig** nach Abschluss aller Durchläufe
- [ ] Zwischen den Durchläufen erscheint **keine** zusätzliche Warnung
- [ ] Schleife läuft beide Runden durch (kein Abbruch)

### 11.4 Aktionen im Loop

```
teefax 2s --loop 3 --mute --nomsg --cmd "echo loop_cmd"
```

- [ ] Befehl wird nach jedem Durchlauf ausgeführt (3-mal)
- [ ] Ausgaben der einzelnen Durchläufe erscheinen sauber untereinander, kein Zeichenmüll

---

## 12. Interaktive Modi

### 12.1 Uhrzeitanzeige

```
teefax --time
```

- [ ] Datum und Uhrzeit werden angezeigt und aktualisieren sich jede Sekunde
- [ ] Datum und Uhrzeit sind auch im Fenstertitel sichtbar
- [ ] `Strg+C` beendet sauber

### 12.2 Stoppuhr

```
teefax --stopwatch
```

- [ ] Stoppuhr läuft (Zentisekunden sichtbar)
- [ ] `Leertaste` oder `P` pausiert, `[PAUSED]` erscheint in der Anzeige
- [ ] Erneute `Leertaste` setzt fort, Zeit stimmt weiter
- [ ] `R` setzt die Stoppuhr auf 0 zurück und pausiert sie
- [ ] Nach Reset: erneute `Leertaste` startet neu
- [ ] `Strg+C` beendet sauber

---

## 13. Sprachversionen

Jeweils prüfen, ob Startmeldung in der richtigen Sprache erscheint:

```
teefax 2s --mute --nomsg --lang en
teefax 2s --mute --nomsg --lang de
teefax 2s --mute --nomsg --lang fr
teefax 2s --mute --nomsg --lang pt
teefax 2s --mute --nomsg --lang ru
```

- [ ] EN: `Teefax [v...] started`
- [ ] DE: `Teefax [v...] gestartet`
- [ ] FR: `Teefax [v...] demarre`
- [ ] PT: `Teefax [v...] iniciado`
- [ ] RU: `Teefax [v...] zapushchen`

---

## 14. Konfigurationsdatei (teefax.ini)

Testdatei `teefax.ini` anlegen:

```ini
--mute
--lang en
```

```
teefax 2s
```

- [ ] Kein Ton (`--mute` aus INI)
- [ ] Ausgabe auf Englisch (`--lang` aus INI)
- [ ] Kommandozeilenwert überschreibt INI:
  ```
  teefax 2s --lang de
  ```
  - [ ] Ausgabe auf Deutsch (CLI hat Vorrang)

INI danach wieder löschen / leeren.

---

## 15. Makro-System

### 15.1 Makro anlegen und ausführen

```
teefax --macro add tee 3m --mute --nomsg
```

- [ ] Bestätigung `Makro 'tee' gespeichert.` erscheint
- [ ] Eintrag in `teefax.ini` sichtbar (`macro tee = 3m --mute --nomsg`)

```
teefax --macro list
```

- [ ] Makro `tee` erscheint in der Liste

```
teefax tee
```

- [ ] Startet einen 3-Minuten-Timer (oder entsprechend den gespeicherten Argumenten)

### 15.2 Makro überschreiben

```
teefax --macro add tee 5m --mute --nomsg
```

- [ ] Rückfrage `... bereits vorhanden. Überschreiben?` erscheint
- [ ] Bei `n`: Makro bleibt unverändert
- [ ] Bei `j` / `y`: Makro wird aktualisiert

### 15.3 Makro entfernen

```
teefax --macro remove tee
```

- [ ] Bestätigung erscheint, Eintrag ist aus `teefax.ini` entfernt

```
teefax --macro remove nichtvorhanden
```

- [ ] Fehlermeldung, Exit-Code 1

### 15.4 Fehlerbehandlung

```
teefax --macro add bad-name 1s
```

- [ ] Fehlermeldung (ungültiger Name — Sonderzeichen nicht erlaubt), Exit-Code 1

### 15.5 Anzeige beim Start

```
teefax --macro add tee 5s --mute "Tee fertig"
teefax tee
```

- [ ] Die Startzeile endet mit ` | Makro: "tee"` (Meldungsfenster nach Ablauf mit OK schließen)
- [ ] Der Zusatz steht hinter der Zeitangabe und vor etwaigen weiteren Zusätzen (`(async sound)`, `| Fokus:`, `| Oeffnet:`)
- [ ] Sprachen: mit `--lang de|en|fr|pt|ru` lautet der Zusatz `Makro` / `Macro` / `Macro` / `Macro` / `Makros`
- [ ] Ohne Makro (`teefax 5s`) erscheint kein solcher Zusatz

### 15.6 Vorrang der Kommandozeile vor dem Makro

Voraussetzung: Makro `tee` wie in 15.5 (`5s --mute "Tee fertig"`).

```
teefax tee 2s
teefax 2s tee
```

- [ ] Startzeile zeigt `2s` (**nicht** `7s`); die Reihenfolge der Angaben spielt keine Rolle
- [ ] Meldungsfenster zeigt weiterhin „Tee fertig" (Notiz des Makros bleibt erhalten)

```
teefax tee 2
```

- [ ] Läuft **2 Sekunden** (nackte Zahl ersetzt die Makrozeit, wie bei `teefax 2`)
- [ ] Notiz bleibt „Tee fertig"

```
teefax tee "Eigener Text"
teefax "Eigener Text" tee
```

- [ ] Dauer bleibt 5 s (aus dem Makro)
- [ ] Fenstertitel und Meldungsfenster zeigen „Eigener Text", **nicht** „Tee fertig" (in beiden Reihenfolgen)

```
teefax tee 2s "Eigener Text"
```

- [ ] Beides ersetzt: 2 s, Notiz „Eigener Text"

```
teefax --macro add teepa 8s --prealarm 3 --mute --nomsg
teefax teepa 5s
```

- [ ] Läuft 5 s (**nicht** 13 s)
- [ ] Voralarm des Makros bleibt erhalten: drei Beeps in den letzten 3 Sekunden; kein Alarmton, kein Meldungsfenster

```
teefax --macro add schleife 10s --loop 3 --mute --nomsg
teefax schleife 2s
```

- [ ] 3 Durchläufe zu je 2 s (**nicht** je 12 s)

```
teefax --macro add termin --at HH:MM "Termin"    (HH:MM ca. 2 Minuten in der Zukunft)
teefax termin 5m
teefax 5m termin
```

- [ ] Der feste Zeitpunkt des Makros bleibt maßgebend (**kein** 5-Minuten-Timer)
- [ ] Die Dauer `5m` erscheint **nicht** als Notiz; Meldungsfenster zeigt „Termin" (in beiden Reihenfolgen)

Danach die Testmakros entfernen: `teefax --macro remove tee`, `teepa`, `schleife`, `termin`.

INI danach wieder löschen / leeren.

---

## 16. Verhalten beim Doppelklick

`teefax.exe` direkt per Doppelklick starten (kein Terminal):

- [ ] Hilfe wird angezeigt
- [ ] `Weiter mit beliebiger Taste ...` erscheint (pause-Prompt)
- [ ] Fenster schließt sich nach Tastendruck

---

## 17. Sonderfälle

```
teefax 5s --mute --nomsg
:: Während der Laufzeit mit der Maus in die Konsole klicken
```

- [ ] QuickEdit-Modus deaktiviert: Mausklick friert Timer **nicht** ein

```
teefax 5s --loop --mute --nomsg --cmd "teefax 2s --mute --nomsg"
:: Während die innere Instanz läuft, mit der Maus in die Konsole klicken
```

- [ ] Mausklick friert den äußeren Timer **nicht** ein (QuickEdit bleibt auch im Loop+Cmd-Fall deaktiviert)
- [ ] Insbesondere: mehrfach genau im Augenblick des Übergangs klicken, also kurz bevor bzw. während „Befehl gestartet: ..." erscheint (Regressionstest: das QuickEdit-Zeitfenster ist seit v0.31.2 auf die reine Aufrufdauer von `CreateProcessW` begrenzt, nicht mehr auf die vorangehende Zeichenkettenverarbeitung und Bildschirmausgabe). Da es sich um ein Zeitfenster von wenigen Millisekunden handelt, lässt sich ein Fehlschlag hierbei nie mit letzter Sicherheit ausschließen; mehrere Versuche erhöhen die Aussagekraft

```
teefax 5s --mute --nomsg
:: Strg+C während der Laufzeit
```

- [ ] Programm beendet sich sauber, kein hängender Prozess

```
teefax 5s --loop --mute --nomsg --cmd "teefax 2s --mute --nomsg"
:: Nach 2-3 Durchläufen Strg+C
```

- [ ] Beide Instanzen beenden sich, keine Zombie-Prozesse

### 17.1 Eco-Modus

```
teefax 5s --mute --nomsg --eco
```

- [ ] Timer läuft durch, Exit-Code 0
- [ ] Keine Fehlermeldung (kein falscher `WARN_TIMER_PERIOD`-Hinweis auf stderr)

```
teefax 5s --eco --prealarm 3 --nomsg
```

- [ ] Voralarm ertönt, Timer endet sauber

### 17.2 Sehr lange Timer und weit entfernte Daten

```
teefax 5000yr --mute --nomsg
```

- [ ] Timer startet ohne Absturz oder Fehlermeldung
- [ ] Countdown-Anzeige zeigt `5000y` (Remaining / Verbleibend), **nicht** ~50 Jahre oder andere fehlerhafte Werte
- [ ] Fortschrittsbalken erscheint und aktualisiert sich jede Sekunde
- [ ] Keine Zielzeit `(bis HH:MM:SS)` in der Startmeldung (nur bei < 24 h sinnvoll)
- [ ] `Strg+C` beendet sauber, Exit-Code 0

```
teefax --at 5000-01-01 --mute --nomsg
```

- [ ] Timer startet ohne Absturz oder Fehlermeldung
- [ ] Verbleibende Zeit zeigt ~2975 Jahre (nicht ~50 Jahre), exakter Wert abhängig vom aktuellen Datum
- [ ] `Strg+C` beendet sauber, Exit-Code 0

```
teefax --at 10999-12-12 --mute --nomsg
```

- [ ] Timer startet ohne Absturz oder Fehlermeldung
- [ ] Verbleibende Zeit zeigt ~8974 Jahre + ~5 Jahre aus den Schaltjahren (nicht ~205 Jahre)
- [ ] `Strg+C` beendet sauber, Exit-Code 0

```
teefax --at 2200-06-01 --mute --nomsg
```

- [ ] Verbleibende Zeit zeigt ~174 Jahre (keinen verfälschten Wert aus dem Nanosekunden-Überlauf)
- [ ] `Strg+C` beendet sauber

---

## 18. Binärdatei

- [ ] Dateigröße plausibel (~1,5 MB ± 500 KB)
- [ ] Icon erscheint korrekt im Explorer (16×16 bis 256×256 erkennbar)
- [ ] Dateieigenschaften → Details: Firmenname, Produktname, Beschreibung, Copyright befüllt
- [ ] Version in den Dateieigenschaften stimmt mit `teefax --version` überein

---

## Ergebnis

| Bereich | Status |
|---|---|
| Smoke-Tests (automatisch) | ☐ OK ☐ Fehler |
| Anzeige & Ausgabe | ☐ OK ☐ Fehler |
| Ton | ☐ OK ☐ Fehler |
| Benachrichtigung | ☐ OK ☐ Fehler |
| Zielzeit --at | ☐ OK ☐ Fehler |
| Schleife --loop | ☐ OK ☐ Fehler |
| Voralarm --prealarm | ☐ OK ☐ Fehler |
| Täglicher Alarm --daily | ☐ OK ☐ Fehler |
| Wiederholender Alarm --every | ☐ OK ☐ Fehler |
| Aktionen nach Ablauf | ☐ OK ☐ Fehler |
| Interaktive Modi | ☐ OK ☐ Fehler |
| Sprachen | ☐ OK ☐ Fehler |
| INI-Datei | ☐ OK ☐ Fehler |
| Makro-System | ☐ OK ☐ Fehler |
| Doppelklick | ☐ OK ☐ Fehler |
| Sonderfälle | ☐ OK ☐ Fehler |
| Eco-Modus | ☐ OK ☐ Fehler |
| Binärdatei | ☐ OK ☐ Fehler |

**Freigabe:** ☐ Release OK &nbsp;&nbsp; ☐ Nicht freigegeben | offene Punkte: ___________