# Mic-Array Gehäuse v5

Oberschale aus einem Stück (Deckfläche + Wand, oben 5 × 45° Fase), Bodenplatte trägt die Elektronik und wird von unten eingeschraubt. Sie sitzt 1 mm in der Wand zurück, die Fuge liegt nur auf der Unterseite.

## Was gegenüber v4 neu ist

- **Kein USB-C-Breakout mehr.** Zwei Fenster bei 270° (Seite mit „MIC ARRAY“ auf dem Deckel):
  - **unten LADEN**: die USB-C-Buchse des TP4056-Moduls, an derselben Stelle wie die alte USB-Öffnung
  - **oben DATEN**: die native USB-Buchse des ESP („USB“/OTG, die neben 3V3/5Vin) – Web-Tool, Flashen, USB-Audio
- **ESP gedreht**: USB-Ende an der Wand, Modul/Antenne zeigt zur Mitte. Er liegt weiter 22 mm hoch, beide Stiftreihen bleiben von unten für Dupont-Stecker frei. Am USB-Ende trägt ihn eine Brücke über dem Lader; ein Klemmfinger drückt auf die USB-Buchse.
- **TP4056 liegt unter dem USB-Ende des ESP**, zwischen den Brückenwänden, Buchse nach außen.
- **Akkuhalter** auf die gemessenen 77,1 × 40,35 × 21,7 mm angepasst, ohne separates BMS (der Schutz sitzt auf dem TP4056-Modul).
- **BMI160 im Deckel** (spürt Fingertipps dort stärker als Stöße über den Tisch). Halter zwischen LED-Reihe und Akku, Chip zeigt zum Deckel, 5 Litzen direkt anlöten (3V3, GND, SDA, SCL, INT1).
- Fenster in Steckergröße (13 × 7 mm), damit auch dickere Kabel ganz einrasten.

**Neu drucken:** Schale und Bodenplatte. Kleinteile: 2 Klemmfinger weniger, sonst gleich (die alten passen).

## Dateien

| Datei | Inhalt | Druck |
|---|---|---|
| `mic_array_v5_schale.stl` | Oberschale | Deckfläche aufs Bett (liegt schon so), keine Stützen nötig; texturierte PEI-Platte gibt eine schöne Oberseite |
| `mic_array_v5_bodenplatte.stl` | Bodenplatte mit allen Haltern | Unterseite aufs Bett, keine Stützen |
| `mic_array_v5_kleinteile.stl` | 4 Mic-Klemmringe, 5 Klemmfinger, 2 LED-Leisten, 2 Akkubügel | flach, keine Stützen |
| `mic_array_v5_tpu.stl` | 4 Dichtringe + 3 Füße (nur falls keine gekauften Gummifüße) | TPU 95A |
| `mic_array_v5.scad` | parametrisches Modell (OpenSCAD) | – |

PLA, 0,2 mm Schicht, 3 Wände, 20 % Infill.

## Schrauben

- 3× M3 × 12 Senkkopf (DIN 7991) – Bodenplatte in die Schale
- 4× M3 × 8 – Akkubügel
- 8× M2 × 5 – Mic-Klemmringe
- 9× M2 × 6 – Klemmfinger (5) und LED-Leisten (4)

Alle Schrauben schneiden ihr Gewinde selbst in die Kernlöcher.

## Gummifüße

3 Mulden Ø 10,4 × 1 mm. Füße Ø 10 mm, **mindestens 3 mm hoch**.

## Gemessene Maße (eingetragen)

- ESP32-S3-Board 57,2 × 28,1, Modul 6 mm über die Schmalseite
- Akkuhalter 77,1 × 40,35 × 21,7
- Mikro-Platinen Ø 14,0 (12,2 über die Einkerbungen), WS2812-Platinen Ø 9,9
- BMI160-Platine 12,8 × 18,3, Lochreihen an den Längsseiten bleiben frei

## Bitte nachmessen (im .scad mit `>>> MESSEN <<<` markiert)

- **Überstand der USB-C-Buchsen über die Platinenkante**: beim ESP 1,0 mm angenommen (`esp_usb`), beim TP4056 0,6 mm (`chg_usb`). Sind es mehr als ~1,5 mm, stößt die Buchse beim Aufsetzen der Schale an die Wand – dann den Wert eintragen, das Modell rückt die Platine nach innen.
- Dicke der Mikro- und LED-Platinen

## Einbau

1. Mikros mit der glatten Seite (Schallloch) nach oben in die Kragen legen, TPU-Dichtring dazwischen, Lötpad-Reihen quer zum Radius. Klemmring drauf, 2× M2.
2. LEDs in die Taschen, Leisten drüber. BMI160 mit angelöteten Litzen unter den Haken schieben, Klemmfinger drauf.
3. TP4056 zuerst: Akku-, OUT- und IN+-Litzen anlöten, dann unter die Brücke legen, Buchse nach außen, Finger hinten. Danach den ESP auf die Brücke, Finger auf die USB-Buchse und hinter die Antenne.
4. Elektronik verkabeln, Mikro-, LED- und BMI160-Kabel mit etwas Reserve lassen, damit die Platte neben der Schale liegen kann.
5. Platte einsetzen – passt wegen der ungleichen Schraubenteilung (90° / 215° / 325°) nur in einer Lage, dann fluchten beide Buchsen mit den Fenstern. 3× M3 von unten.
6. Füße in die Mulden.
