from svgkit import Svg, C

# v5: kein Breakout, kein Buck-Boost. Akku -> TP4056 (mit Schutz) -> 5Vin des ESP-Boards -> Regler auf dem Board.
s = Svg(1480, 830)
s.text(30, 40, "1 · Stromversorgung", 24, weight='bold')

# ---------------- TP4056-Modul ----------------
s.rect(200, 120, 280, 220, fill='#eef3fb', stroke=C['bat'])
s.text(340, 175, "TP4056-Modul", 18, anchor='middle', weight='bold')
s.text(340, 200, "Lader 1S + Schutz", 14, anchor='middle')
s.text(340, 220, "(DW01 + 8205 = BMS)", 13, anchor='middle', color='#555')
s.text(340, 248, "Ladestrom 1 A", 13, anchor='middle', color='#555')
s.text(340, 266, "(R_PROG 1,2 kΩ)", 12, anchor='middle', color='#555')
# eigene USB-C-Buchse am linken Rand
s.rect(170, 195, 40, 60, fill='#e0f2f1', stroke=C['usb'], rx=6)
s.text(150, 205, "USB-C", 14, anchor='end', weight='bold', color=C['usb'])
s.text(150, 224, "LADEN", 14, anchor='end', weight='bold', color=C['usb'])
s.text(150, 243, "unteres", 12, anchor='end', color='#555')
s.text(150, 258, "Fenster", 12, anchor='end', color='#555')
# Anschlüsse
s.text(428, 140, "IN+", 12, weight='bold')
s.text(472, 246, "OUT+", 12, anchor='end', weight='bold')
s.text(472, 306, "OUT−", 12, anchor='end', weight='bold')
s.text(272, 332, "B−", 12, anchor='end', weight='bold')
s.text(412, 332, "B+", 12, weight='bold')

# ---------------- Akkuhalter ----------------
s.rect(185, 410, 310, 240, fill='none', stroke='#999', dash='8 6', rx=14)
s.text(340, 438, "Akkuhalter · 2× 18650 parallel (1S2P)", 13, anchor='middle', color='#666', italic=True)
s.line([(420, 340), (420, 480)], C['bat'])                       # B+
s.line([(300, 480), (420, 480)], C['bat'])
s.line([(260, 340), (260, 380), (215, 380), (215, 610), (420, 610)])   # B−
for x in (300, 420):
    s.dot(x, 480, C['bat']); s.dot(x, 610)
    s.cell(x, 480, 610, "18650")

# ---------------- VSYS ----------------
s.line([(480, 250), (860, 250)], C['vsys'])
s.text(500, 240, "VSYS = Akku 3,0–4,2 V", 14, color=C['vsys'], weight='bold')
s.dot(700, 250, C['vsys'])
# Akku-Teiler -> GPIO1
s.resistor(700, 250, 350, "R4 100k")
s.dot(700, 350)
s.resistor(700, 350, 450, "R5 100k")
s.ground(700, 450)
s.tag(712, 350, "GPIO1 · Akku/2", C['adc'], 'right', 13)
s.cap_h(620, 700, 350, "100 nF")
s.line([(620, 350), (620, 362)]); s.ground(620, 362)

# Masse
s.line([(480, 310), (530, 310), (530, 322)]); s.ground(530, 322)
s.text(500, 290, "Systemmasse = OUT−", 13, weight='bold')

# Ladegerät erkennen: IN+ -> R2/R3 -> GPIO2
s.line([(420, 120), (420, 80), (760, 80)], C['vbus'])
s.text(440, 72, "IN+ = 5 V, wenn das Ladegerät steckt", 13, color=C['vbus'], weight='bold')
s.resistor(760, 80, 150, "R2 100k", color=C['vbus'])
s.dot(760, 150)
s.resistor(760, 150, 205, "")
s.text(774, 185, "R3 100k", 14)
s.ground(760, 205)
s.tag(748, 150, "GPIO2 · Ladegerät", C['adc'], 'left', 13)

# ---------------- ESP-Board (schon vorhanden) ----------------
s.rect(860, 92, 560, 408, fill='#fbfbfb', stroke='#999', dash='8 6', rx=14)
s.text(1140, 116, "auf dem ESP-Board (YD-ESP32-S3) – schon vorhanden", 14, anchor='middle', color='#666', italic=True)
s.text(870, 240, "5Vin", 14, weight='bold')
s.text(870, 278, "J1 Pin 21", 12, color='#555')
s.schottky(880, 1010, 250, "D3", C['vsys'])
# IN-OUT Lötbrücke parallel zu D3
s.line([(905, 250), (905, 205), (985, 205), (985, 250)], '#c0392b', 2.2, dash='6 5')
s.text(945, 196, "IN-OUT: OFFEN!", 13, anchor='middle', color='#c0392b', weight='bold')
# native USB-Buchse -> D1 -> 5-V-Netz
s.rect(880, 128, 156, 46, fill='#e0f2f1', stroke=C['usb'], rx=6)
s.text(958, 148, "USB-C „USB“ (nativ)", 13, anchor='middle', weight='bold', color=C['usb'])
s.text(958, 166, "DATEN · oberes Fenster", 11, anchor='middle', color='#555')
s.schottky(1036, 1080, 151, "D1", C['vbus'])
s.line([(1080, 151), (1080, 250)], C['vbus'])
s.dot(1080, 250, C['vbus'])
s.line([(1010, 250), (1120, 250)], C['vbus'])
s.text(1040, 300, "5-V-Netz", 13, anchor='middle', color=C['vbus'], weight='bold')
s.text(1040, 318, "(COM-Buchse ebenso über D2)", 11, anchor='middle', color='#555')
# Regler
s.rect(1120, 215, 130, 70, fill='#fff6ec', stroke=C['vsys'])
s.text(1185, 243, "LDO CJ6107", 14, anchor='middle', weight='bold')
s.text(1185, 265, "3,3 V · 1 A", 13, anchor='middle')
s.line([(1185, 285), (1185, 300)]); s.ground(1185, 300)
s.line([(1250, 250), (1300, 250)], C['v33'])
s.dot(1300, 250, C['v33'])
s.line([(1300, 250), (1320, 250)], C['v33'])
s.rect(1320, 215, 85, 70, fill='#f2f2f2', stroke='#333')
s.text(1362, 256, "ESP32-S3", 13, anchor='middle', weight='bold')
s.line([(1300, 250), (1300, 500)], C['v33'])
s.text(1310, 490, "3V3-Pin", 12, weight='bold')
s.line([(1300, 500), (1300, 535)], C['v33'])
s.tag(1300, 535, "3V3", C['v33'], 'right', 15)
s.text(1150, 575, "→ 4× INMP441 · BMI160 · 3× WS2812\n   (der 3V3-Pin ist jetzt ein Ausgang)", 13, color=C['v33'])

# ---------------- Hinweise ----------------
notes = [
    "• Lötbrücke IN-OUT auf dem ESP-Board offen lassen (Werkszustand). Geschlossen hinge die USB-Spannung direkt am Akku.",
    "• Untere Buchse (TP4056) lädt den Akku. Die obere (ESP) versorgt das Gerät und überträgt Daten, lädt aber nicht.",
    "• Die 3,3 V macht der Regler auf dem Board (D3 + Regler kosten ~0,3 V). Unter ~3,45 V Akku schaltet die Firmware ab.",
    "• Systemmasse ist OUT− des TP4056 (hinter dem Schutz-MOSFET), nicht B−. Kein separates BMS am Akkuhalter.",
    "• Lädt am PC-USB zu langsam oder bricht ab: R_PROG auf dem Modul 2,4 kΩ statt 1,2 kΩ (500 mA).",
]
s.text(30, 720, "\n".join(notes), 14, color='#333')

open('power.svg', 'w').write(s.render())
