from svgkit import Svg, C

s = Svg(1640, 1560)
s.text(30, 40, "2 · Signale & Verkabelung", 24, weight='bold')

# ---------------- ESP32 ----------------
EX0, EX1 = 980, 1280
P0, PITCH = 150, 40
J1 = ["3V3", "3V3", "RST", "4", "5", "6", "7", "15", "16", "17", "18", "8", "3", "46",
      "9", "10", "11", "12", "13", "14", "5Vin", "GND"]
J3 = ["GND", "TX", "RX", "1", "2", "42", "41", "40", "39", "38", "37", "36", "35", "0",
      "45", "48", "47", "21", "20", "19", "GND", "GND"]
py = lambda i: P0 + PITCH*i
s.rect(EX0, 100, EX1 - EX0, 950, fill='#f4f4f6', stroke='#333')
s.text((EX0+EX1)/2, 88, "ESP32-S3-DevKitC-1 (N16R8)", 17, anchor='middle', weight='bold')
s.text(EX0 + 8, 122, "J1 (links)", 12, color='#777')
s.text(EX1 - 8, 122, "J3 (rechts)", 12, color='#777', anchor='end')

used_j1 = {0: None, 3: 'sck', 4: 'ws', 5: 'sda_mic', 6: 'sdb_mic', 7: 'sck', 8: 'ws', 9: 'led',
           11: 'sda', 14: 'scl', 15: 'int', 20: None, 21: None}
used_j3 = {0: None, 3: 'adc', 4: 'adc', 20: None, 21: None}
for i, n in enumerate(J1):
    used = i in used_j1
    lab = n if n in ("3V3", "RST", "5V", "5Vin", "GND") else f"GPIO{n}"
    s.text(EX0 + 12, py(i) + 5, lab, 13, color='#111' if used else '#aaa', weight='bold' if used else 'normal')
    s.add(f'<circle cx="{EX0}" cy="{py(i)}" r="4" fill="{"#333" if used else "#ccc"}"/>')
for i, n in enumerate(J3):
    used = i in used_j3
    lab = n if n in ("GND", "TX", "RX") else f"GPIO{n}"
    s.text(EX1 - 12, py(i) + 5, lab, 13, color='#111' if used else '#aaa', anchor='end', weight='bold' if used else 'normal')
    s.add(f'<circle cx="{EX1}" cy="{py(i)}" r="4" fill="{"#333" if used else "#ccc"}"/>')

mid = (EX0 + EX1)/2
s.text(mid, 300, "I2S0 = Master\nTakt raus an GPIO4/5", 13, anchor='middle', color='#444')
s.text(mid, 380, "I2S1 = Slave\nTakt rein an GPIO15/16", 13, anchor='middle', color='#444')
s.text(mid, 460, "→ alle 4 Mics laufen\nim selben Takt", 13, anchor='middle', color='#444', weight='bold')
s.text(mid, 700, "USB nativ (GPIO19/20)\nan der Board-Buchse:\nnicht verdrahten", 13, anchor='middle', color='#444')
s.text(mid, 820, "Strom rein über 5Vin\n(Lötbrücke IN-OUT offen)", 13, anchor='middle', color=C['vbus'], weight='bold')
s.text(mid, 880, "Board-LED GPIO48:\nzeigt den Zustand\n(Prototyping)", 12, anchor='middle', color='#777')

# J1 power
s.line([(EX0, py(0)), (EX0 - 30, py(0))], C['v33']); s.pill(EX0 - 30 - 52, py(0), "3V3", C['v33'])
s.text(EX0 - 90, py(0) + 26, "Ausgang: Mics, BMI160, LEDs", 12, anchor='end', color=C['v33'])
s.line([(EX0, py(21)), (EX0 - 30, py(21))], C['gnd']); s.pill(EX0 - 30 - 52, py(21), "GND", C['gnd'])
# 5Vin = Akku (TP4056 OUT+)
s.line([(EX0, py(20)), (EX0 - 30, py(20))], C['vsys']); s.pill(EX0 - 30 - 52, py(20), "VSYS", C['vsys'])


# ---------------- Busse ----------------
BX = dict(sck=600, ws=640, sda_mic=680, sdb_mic=720, led=760, sda=800, scl=840, int=880)
NAME = dict(sck='SCK', ws='WS', sda_mic='SD A', sdb_mic='SD B', led='LED', sda='SDA', scl='SCL', int='INT')
bus_y = {k: [] for k in BX}

def esp_stub(idx, net, label):
    y = py(idx)
    s.line([(BX[net], y), (EX0, y)], C[net])
    s.dot(BX[net], y, C[net])
    s.text(EX0 - 8, y - 6, label, 11, anchor='end', color=C[net], weight='bold')
    bus_y[net].append(y)

esp_stub(3, 'sck', 'SCK (I2S0 BCLK)')
esp_stub(4, 'ws', 'WS (I2S0 WS)')
esp_stub(5, 'sda_mic', 'SD A (I2S0 DIN)')
esp_stub(6, 'sdb_mic', 'SD B (I2S1 DIN)')
esp_stub(7, 'sck', 'SCK (I2S1 BCLK in)')
esp_stub(8, 'ws', 'WS (I2S1 WS in)')
esp_stub(9, 'led', 'LED DIN')
esp_stub(11, 'sda', 'I²C SDA')
esp_stub(14, 'scl', 'I²C SCL')
esp_stub(15, 'int', 'IMU INT (Wecken)')

MX0, MX1 = 140, 470

def module(y0, title, sub, pins, color='#333', fill='#fafafa'):
    """pins: list of (name, kind, arg) ; kind: 'bus'->net, 'pill'->(text,color), 'nc'->text"""
    h = 52 + 26*len(pins)
    s.rect(MX0, y0, MX1 - MX0, h, fill=fill, stroke=color)
    s.text(MX0 + 12, y0 + 24, title, 15, weight='bold')
    s.text(MX0 + 12, y0 + 42, sub, 12, color='#666')
    for k, (name, kind, arg) in enumerate(pins):
        y = y0 + 64 + 26*k
        s.text(MX1 - 10, y + 5, name, 13, anchor='end', weight='bold')
        if kind == 'bus':
            s.line([(MX1, y), (BX[arg], y)], C[arg])
            s.dot(BX[arg], y, C[arg])
            bus_y[arg].append(y)
        elif kind == 'pill':
            txt, col = arg
            s.line([(MX1, y), (MX1 + 16, y)], col)
            s.pill(MX1 + 16, y, txt, col, 12)
        elif kind == 'nc':
            s.text(MX1 + 10, y + 5, arg, 12, color='#999')
    return y0 + h

V33 = ('3V3', C['v33']); GND = ('GND', C['gnd'])
mic_pins = lambda sd, lr: [('SCK', 'bus', 'sck'), ('WS', 'bus', 'ws'), ('SD', 'bus', sd),
                           ('L/R', 'pill', lr), ('VDD', 'pill', V33), ('GND', 'pill', GND)]
y = 70
y = module(y, "Mic 1 · INMP441/MS3625  (45°, Pfeil)", "I2S0 links · Datenleitung A", mic_pins('sda_mic', ('GND = links', C['gnd']))) + 18
y = module(y, "Mic 3 · gegenüber  (225°)", "I2S0 rechts · Datenleitung A", mic_pins('sda_mic', ('3V3 = rechts', C['v33']))) + 18
y = module(y, "Mic 2  (135°)", "I2S1 links · Datenleitung B", mic_pins('sdb_mic', ('GND = links', C['gnd']))) + 18
y = module(y, "Mic 4 · gegenüber  (315°)", "I2S1 rechts · Datenleitung B", mic_pins('sdb_mic', ('3V3 = rechts', C['v33']))) + 18
y = module(y, "BMI160 (GY-BMI160) · im Deckel", "I²C-Adresse 0x68 · Litzen direkt anlöten", [
    ('VIN', 'pill', V33), ('GND', 'pill', GND), ('SCL', 'bus', 'scl'), ('SDA', 'bus', 'sda'),
    ('CS', 'pill', ('3V3 (I²C-Modus)', C['v33'])), ('SAO', 'pill', ('GND (Adr. 0x68)', C['gnd'])),
    ('INT1', 'bus', 'int')]) + 18
y = module(y, "3× WS2812 in Kette (Deckel)", "LED 1 blau · LED 2 rot · LED 3 grün", [
    ('VDD', 'pill', ('3V3 (alle 3)', C['v33'])), ('GND', 'pill', ('GND (alle 3)', C['gnd'])), ('DIN', 'bus', 'led'),
    ('DOUT', 'nc', '→ DIN LED 2 → DIN LED 3')])

# draw buses
for net, ys in bus_y.items():
    s.line([(BX[net], min(ys)), (BX[net], max(ys))], C[net], 3)

# pulldowns 100k on SD lines
xa = BX['sda_mic']; ya = min(bus_y['sda_mic'])
s.line([(xa, ya), (xa, ya - 6)], C['sda_mic'])
s.resistor(xa, ya - 6, ya - 76, "100k", lside='right', color=C['sda_mic'])
s.pill(xa - 23, ya - 90, "GND", C['gnd'], 12)
xb = BX['sdb_mic']; yb = max(bus_y['sdb_mic'])
s.resistor(xb, yb, yb + 76, "100k", lside='right', color=C['sdb_mic'])
s.pill(xb - 23, yb + 90, "GND", C['gnd'], 12)

# ---------------- rechte Seite: J3 ----------------
def j3_tag(idx, txt, col):
    y = py(idx)
    s.line([(EX1, y), (EX1 + 30, y)], col)
    s.tag(EX1 + 30, y, txt, col, 'right', 12)
s.line([(EX1, py(0)), (EX1 + 30, py(0))], C['gnd']); s.pill(EX1 + 30, py(0), "GND", C['gnd'])
j3_tag(3, "Akku/2  (Teiler R4/R5, Plan 1)", C['adc'])
j3_tag(4, "Ladegerät steckt  (Teiler R2/R3, Plan 1)", C['adc'])
for i in (20, 21):
    s.line([(EX1, py(i)), (EX1 + 30, py(i))], C['gnd']); s.pill(EX1 + 30, py(i), "GND", C['gnd'])

# keine microSD verbaut: GPIO39–42 bleiben frei (optional nachrüstbar, siehe README)
s.text(EX1 + 20, py(6) + 5, "GPIO39–42 frei", 13, color='#999')
s.text(EX1 + 20, py(6) + 23, "(optional microSD per SPI)", 12, color='#999')

# USB: die native Buchse des Boards geht direkt durchs obere Fenster – GPIO19/20 bleiben unverdrahtet
s.text(EX1 + 20, py(18) + 5, "GPIO20/19 = USB D+/D− der Board-Buchse", 12, color=C['usb'])
s.text(EX1 + 20, py(18) + 23, "nicht verdrahten", 12, color='#999')

notes = [
    "• Gegenüberliegende Mics teilen sich eine Datenleitung (1+3 an A, 2+4 an B): So misst jeder I2S-Block eine Diagonale, die Klatsch-Kalibrierung wird eindeutig.",
    "• GPIO4↔15 und GPIO5↔16 gehören zum selben Netz: kurze Drahtbrücke am Header J1 (Takt für den Slave-I2S von Mic 2 und 4).",
    "• 100 kΩ Pulldown an jeder SD-Leitung (Empfehlung im INMP441-Datenblatt, weil die Mics ihre Leitung abwechselnd freigeben).",
    "• BMI160 sitzt im Deckel (spürt Fingertipps stärker als Stöße über den Tisch): 5 Litzen direkt anlöten. Ohne Pull-ups auf dem Modul: je 4,7 kΩ von SDA/SCL nach 3V3. INT1 an GPIO10 weckt.",
    "• WS2812 an 3,3 V geht für Status-LEDs (Blau etwas dunkler). DOUT der ersten LED an DIN der zweiten usw.",
    "• Keine SD-Karte verbaut: Aufnahmen gehen per WLAN an den Server (45 s Puffer für Aussetzer). Nachrüstbar: microSD-Modul (3,3 V) an GPIO42/41/40/39 = MISO/MOSI/SCK/CS, dann SD_ENABLE 1.",
]
s.text(30, 1420, "\n".join(notes), 14, color='#333')
open('signal.svg', 'w').write(s.render())
