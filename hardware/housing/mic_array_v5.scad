// =====================================================================
//  Mikrofon-Array Puck v4  ("seamless")
//  3x INMP441 (100/120/140°) · ESP32-S3-DevKitC-1 · 2x18650 + BMS
//  BMI160 · WS2812 · Lader + Power-Platine innen
//  Einzige Buchse außen: USB-C-Breakout an den USB-Pins des ESP32 (GPIO19/20)
//
//  v4: Oberschale = Deckfläche + Wand aus einem Stück, oben 5 x 45° Fase,
//      keine Naht und keine Schrauben von oben/seitlich sichtbar.
//      Bodenplatte trägt die ganze Elektronik, wird von unten mit 3x M3
//      Senkkopf in Dome der Schale geschraubt und sitzt 1 mm zurückversetzt
//      in der Wand -> die Fuge liegt auf der Unterseite.
//      3 Mulden Ø10 für Gummifüße.
//
//  part = "shell"   Oberschale  (Druck: Deckfläche aufs Bett)
//         "plate"   Bodenplatte (Druck: Unterseite aufs Bett)
//         "parts"   Kleinteile: 3 Mic-Klemmringe, 6 Klemmfinger, 2 LED-Leisten, 2 Akkubügel
//         "tpu"     TPU: 3 Dichtringe + 3 Füße (falls keine gekauften Gummifüße)
//         "assembly" / "section" / "bottom" / "layout" / "shell_view"  Vorschau
//
//  Alles mit >>> MESSEN <<< markierte bitte am echten Teil nachmessen.
// =====================================================================

part    = "assembly";
explode = 0;
$fn = 64;
shell_fn = 180;          // Rundung der Außenhaut

// ---------------- Gehäuse ----------------
outer_d     = 140;
wall        = 2.5;
top_t       = 3.0;              // Deckfläche
lid_t       = top_t;            // (Name aus v3, Deckel-Features beziehen sich darauf)
top_chamfer = 5.0;              // Fase oben 5 x 45°
bot_chamfer = 0.6;              // kleine Kantenbrechung unten
plate_inset = 1.0;              // Bodenplatte sitzt so weit über der Wandkante
plate_t     = 2.5;
plate_gap   = 0.25;             // Spiel Platte <-> Wand (radial)
floor_t     = plate_inset + plate_t;   // Oberkante Bodenplatte = Bezug aller Halter
base_h      = 43;               // Innenseite Deckfläche
shell_h     = base_h + top_t;   // Gesamthöhe Schale (46)
chamfer     = 1.2;              // (v3, nur noch für Kleinteile)
inner_r     = outer_d/2 - wall;
plate_r     = inner_r - plate_gap;

// Innenkontur folgt der Fase mit voller Wandstärke
R_o  = outer_d/2;
K_ch = R_o + shell_h - top_chamfer - wall*sqrt(2);
z_c1 = K_ch - inner_r;          // ab hier wird der Innenraum oben enger
r_c2 = K_ch - base_h;           // Radius der flachen Innendecke

// Bodenplatten-Verschraubung: 3x M3 Senkkopf x 12 von unten.
// Absichtlich nicht 120°-symmetrisch -> Platte passt nur in einer Lage (USB fluchtet).
plate_screw_angles = [90, 215, 325];
plate_screw_r = 61;
plate_boss_d  = 8;

// Gummifüße
feet_angles   = [30, 150, 270];
feet_r        = 50;
foot_d        = 10;
foot_recess_d = 10.4;
foot_recess_t = 1.0;
foot_h        = 3.5;            // TPU-Fuß; gekaufte Füße >= 3 mm

m3_pilot = 2.6;  m3_clear = 3.4;  m3_csk = 6.4;
m2_pilot = 1.7;  m2_clear = 2.3;

// ---------------- Mikrofone (INMP441 / MS3625, rund 14 mm) ----------------
// 4 Mics im Quadrat (Kosten/Nutzen-Rechnung vom 7.12.). Für 3 Mics: [0, 100, 220] und Radius 45.
mic_angles  = [45, 135, 225, 315];      // Mic 1..4, 0° = +x
mic_radius  = 50;
mic_pcb_d   = 14.0;     // gemessen (über die Einkerbungen 12,2)
mic_pcb_t   = 1.2;      // >>> MESSEN <<<
pad_col_dx  = 4.0;      // Lötpad-Spalten liegen ±4 mm neben dem Schallloch
pad_col_len = 9.0;
port_d      = 2.0;
gasket_id   = 2.6;      // TPU-Dichtring: klein, damit er die Lötstellen nicht berührt
gasket_od   = 5.6;
gasket_t    = 1.2;
gasket_sq   = 0.3;      // Verpressung
collar_w    = 1.2;
collar_ci   = (mic_pcb_d + 0.4)/2;
collar_h    = mic_pcb_t + 1.0;
mic_screw_off = 11.5;   // M2 x 5 Schrauben für den Klemmring
clamp_t     = 1.6;
clamp_lip_h = collar_h - mic_pcb_t + 0.2;

// ---------------- 3x WS2812 (rund 10 mm) in einer Reihe ----------------
//  links: blau = aktiv · Mitte: rot = Aufnahme · rechts: grün = Cloud
led_pcb_d   = 9.9;      // gemessen
led_pcb_t   = 1.0;      // >>> MESSEN <<<
led_xs      = [-14, 0, 14];
led_labels  = ["ON", "REC", "CLOUD"];
led_plat_l  = 56; led_plat_w = 24;
led_plat_h  = 4;
led_light_d = 4.5;
led_bar_y   = 6.5;      // Klemmleisten oberhalb/unterhalb der LED-Reihe
led_bar_x   = 23;       // Schrauben der Klemmleisten

// ---------------- microSD-Modul (SPI, 3,3 V) ----------------
with_sd = false;        // microSD-Modul (SPI) verbaut? Aktuell nicht -> kein Halter auf der Bodenplatte
sd_w = 18; sd_l = 21; sd_t = 1.6;        // >>> MESSEN <<<
sd_x0 = -9; sd_y0 = -51.5; sd_z = 3;

// ---------------- Akkuhalter 2x18650 (ohne eigenes BMS, der Schutz sitzt auf dem TP4056-Modul) ----------------
batt_l = 77.1;          // gemessen (Stirnseiten mit Lötfahnen)
batt_w = 40.35;         // gemessen
batt_h = 21.7;          // gemessen (Halter ohne Zellen)
batt_y0 = 12;           // Unterkante in y
batt_strap_x = [-15, 15];
batt_post_d = 9;

// ---------------- ESP32-S3-DevKitC-1 (YD-ESP32-S3) ----------------
// Gemessen: Platine 57,2 x 28,1, Modul ragt 6 mm über die Schmalseite (Antenne), 2x USB-C am anderen Ende.
// Platinen-Koordinaten (lx, ly): lx=0 Modul-Ende, lx=57,2 USB-Ende; ly=0 Stiftreihe J3 (GND TX RX 1 2 42 …),
// ly=28,1 Stiftreihe J1 (3V3 3V3 RST 4 5 6 … 14 5Vin GND). Die Buchse neben J1 ist die native USB/OTG-Buchse
// (Web-Tool, Daten), die neben J3 der USB-Seriell-Wandler (CH343, bleibt innen).
// v5: USB-Ende an der Wand bei 270° (unten), Modul/Antenne zeigt nach +y, J1 nach −x.
// Die native Buchse liegt damit bei x = −8,5 und kommt durch das obere Fenster; der Lader liegt darunter.
esp_l   = 57.2;
esp_w   = 28.1;
esp_t   = 1.6;
esp_ant = 6.0;          // Überstand Modul/Antenne
esp_usb = 1.0;          // >>> MESSEN <<< Überstand USB-C-Buchsen über die Platinenkante
esp_z   = 22;           // Platinen-Unterseite über Bodenplatte: darunter passen Dupont-Stecker (2,5 + 14,5 + Biegung)
esp_xc  = 0;            // Welt-x der Platinenmitte
// Welt-y des USB-Endes: Platinenecken 0,7 mm vor der Wand und die Buchsenfront mind. 0,4 mm innerhalb der Wand
// (sonst stößt sie beim Aufsetzen der Schale an). Größerer Überstand -> Platine rückt automatisch nach innen.
esp_yu  = max(-sqrt(66.8*66.8 - 14.05*14.05), -sqrt(inner_r*inner_r - 8.5*8.5) + 0.4 + esp_usb);
esp_mod_y  = [3.5, 21.5];                 // Modul in ly (aus Foto)
esp_usbc_y = [[7.1, 15.4], [18.2, 26.9]]; // 2x USB-C in ly (aus Foto)
esp_press = esp_t + 3.15;                 // Klemmfinger drücken auf Modul-Schirmblech bzw. USB-C-Buchsen
function esp_w2(lx, ly) = [esp_xc + esp_w/2 - ly, esp_yu + esp_l - lx];   // Platinen- -> Weltkoordinaten
esp_port_x = esp_w2(0, (esp_usbc_y[1][0] + esp_usbc_y[1][1])/2)[0];  // native Buchse (−8,5)
esp_port_z = floor_t + esp_z + esp_t + 3.15/2;                     // Mitte der Buchse

// ---------------- BMI160 (v5: im Deckel – dort spürt er Fingertipps stärker als Stöße über den Tisch) ----------------
imu_w = 12.8;  imu_l = 18.3;  imu_t = 1.6;   // gemessen; Lochreihen an den Längsseiten bleiben frei
imu_x0 = -imu_w/2; imu_y0 = 22;          // Deckel-Koordinaten, Ecke; Pfosten bei y0−6 (vor der LED-Leiste)
imu_z  = 4;                              // Abstand Platine – Deckel (Chip zeigt zum Deckel)

// ---------------- Lader TP4056 (USB-C, mit Schutz DW01/8205) an der Wand bei 270° ----------------
// Liegt längs in y unter dem USB-Ende des ESP, Buchse zeigt nach −y (unteres Fenster, wie die alte USB-Öffnung).
chg_l = 28; chg_w = 17.5; chg_t = 1.6;   // passt (Foto), Länge in y, Breite in x
chg_usb = 0.6;                           // >>> MESSEN <<< Überstand der Buchse über die Platinenkante
chg_z = 3;                               // Platine über Boden
chg_y0 = max(-sqrt(66.9*66.9 - (chg_w/2)*(chg_w/2)), -sqrt(inner_r*inner_r - 4.5*4.5) + 0.4 + chg_usb);   // Platinenkante an der Buchse
usb_zc = floor_t + chg_z + chg_t + 1.6;  // Mitte der Ladebuchse (= alte USB-Öffnung)

// Fenster in der Wand: so groß wie ein Stecker-Umspritzung (13 x 7), damit jedes Kabel ganz einrastet
port_w = 13.2; port_h = 7.2; port_r = 1.6;
ports = [[0, usb_zc, "LADEN"], [esp_port_x, esp_port_z, "DATEN"]];

// ---------------- Lochraster: Spannungsteiler (Akku, Ladebuchse) + 2 Pulldowns ----------------
pwr_l = 28; pwr_w = 18; pwr_t = 1.6;
pwr_x0 = 20;  pwr_y0 = -24; pwr_z = 4;

// ---------------- Beschriftung ----------------
label_name  = "MIC ARRAY";               // Name oben am Rand (graviert)
label_font  = "Liberation Sans:style=Bold";
engrave     = 0.6;

finger_w = 7; finger_t = 2; finger_len = 9;

// =====================================================================
//  Hilfsmodule
// =====================================================================
module chamfered_disc(d, h, ct=0, cb=0) {
    hull() {
        translate([0,0,cb]) cylinder(d=d, h=max(0.01, h-ct-cb));
        cylinder(d=d-2*cb, h=0.01);
        translate([0,0,h-0.01]) cylinder(d=d-2*ct, h=0.01);
    }
}
module polar(a, r) rotate(a) translate([r,0,0]) children();
module post(d, h, pilot, depth) {
    difference() {
        cylinder(d=d, h=h);
        translate([0,0,h-depth]) cylinder(d=pilot, h=depth+1);
    }
}
// L-förmige Eckführung um eine Platinenecke (cx,cy), sx/sy = Richtung nach außen
module corner_guide(cx, cy, sx, sy, h, g=0.3, b=1.8, a=5) {
    translate([cx, cy, 0]) mirror([sx<0?1:0,0,0]) mirror([0,sy<0?1:0,0]) {
        translate([-a, g, 0]) cube([a+g+b, b, h]);
        translate([g, -a, 0]) cube([b, a+g+b, h]);
    }
}

// =====================================================================
//  BESCHRIFTUNG
// =====================================================================
module arc_text(txt, r, a_center, size, spacing) {
    n = len(txt); stepd = spacing / r * 180 / PI;
    for (i=[0:n-1]) rotate(a_center + (i - (n-1)/2) * stepd) translate([r,0,0]) rotate(90)
        linear_extrude(engrave+1) text(txt[i], size=size, font=label_font, halign="center", valign="center");
}
module wall_text(txt, a_center, zc, size, spacing) {
    R = outer_d/2; n = len(txt); stepd = spacing / R * 180 / PI;
    for (i=[0:n-1]) rotate(a_center - 270 + (i - (n-1)/2) * stepd)
        translate([0, -(R - engrave), zc]) rotate([90,0,0])
            linear_extrude(engrave+2) text(txt[i], size=size, font=label_font, halign="center", valign="center");
}
module ring(d_in, d_out, h) { difference() { cylinder(d=d_out, h=h); translate([0,0,-1]) cylinder(d=d_in, h=h+2); } }
module lid_labels() {
    translate([0,0,lid_t-engrave]) {
        arc_text(label_name, R_o-top_chamfer-9, 270, 5.5, 5.2);           // Name unten am Rand
        for (a=mic_angles) polar(a, mic_radius) ring(6.4, 7.6, engrave+1);  // Ringe um die Schalllöcher
        for (i=[0:2]) translate([led_xs[i],0,0]) {
            ring(8.6, 9.8, engrave+1);                                        // Ring um jede LED
            translate([0,-8.6,0]) linear_extrude(engrave+1)
                text(led_labels[i], size=2.8, font=label_font, halign="center", valign="center");
        }
    }
}
module plate_labels() {
    // Unterseite (gespiegelt, damit es von unten lesbar ist)
    translate([0,0,plate_inset-1]) linear_extrude(1+engrave) mirror([1,0,0]) {
        translate([0, 14]) text(str(label_name, " · v5"), size=5, font=label_font, halign="center");
        translate([0, 5])  text("2× 18650 Li-Ion parallel (1S2P)", size=3.4, font=label_font, halign="center");
        translate([0, -2]) text("USB-C unten: Laden 5 V · oben: Daten", size=3.4, font=label_font, halign="center");
        translate([0, -9]) text("LED an = Aufnahme läuft", size=3.4, font=label_font, halign="center");
        translate([0,-16]) text("Pfeil oben zeigt auf Mic 1", size=3.4, font=label_font, halign="center");
    }
}

// =====================================================================
//  DECKEL   (z=0 Innenseite, z=lid_t Oberseite)
// =====================================================================
module mic_mount_pos() {
    translate([0,0,-collar_h]) difference() {
        cylinder(r=collar_ci+collar_w, h=collar_h+0.01);
        translate([0,0,-1]) cylinder(r=collar_ci, h=collar_h+2);
    }
    for (s=[-1,1]) translate([0, s*mic_screw_off, -collar_h]) cylinder(d=5.5, h=collar_h+0.01);
}
module mic_mount_neg() {
    translate([0,0,-0.01]) cylinder(d=gasket_od+0.4, h=gasket_t-gasket_sq+0.01);   // Dichtring-Tasche
    translate([0,0,-1]) cylinder(d=port_d, h=lid_t+2);                                // Schallkanal
    translate([0,0,lid_t-0.5]) cylinder(d1=port_d, d2=port_d+1, h=0.51);
    for (s=[-1,1]) translate([s*pad_col_dx-1.4, -pad_col_len/2, -0.01]) cube([2.8, pad_col_len, 1.2]); // Lötstellen
    for (s=[-1,1]) translate([0, s*mic_screw_off, -collar_h-1]) cylinder(d=m2_pilot, h=collar_h+1+lid_t-1.0);
}
module led_neg() {
    for (x=led_xs) translate([x,0,0]) {
        translate([0,0,-led_plat_h-0.01]) cylinder(d=led_pcb_d+0.6, h=led_plat_h-2.4+0.01);  // Platine + Bauteile
        translate([0,0,-2.41]) cylinder(d=7.6, h=0.82);                                       // LED-Gehäuse 5x5
        translate([0,0,-1.61]) cylinder(d=led_light_d, h=lid_t+2);                            // Lichtkanal
        translate([0,0,lid_t-1.2]) cylinder(d1=led_light_d, d2=led_light_d+3, h=1.21);
    }
    // Kabelkanäle zwischen den LEDs (DOUT -> DIN)
    translate([-led_xs[2], -2.5, -led_plat_h-0.01]) cube([2*led_xs[2], 5, 1.2]);
    for (sx=[-1,1], sy=[-1,1]) translate([sx*led_bar_x, sy*led_bar_y, -led_plat_h-1]) cylinder(d=m2_pilot, h=led_plat_h+lid_t);
}
module led_plateau() {
    translate([0,0,-led_plat_h]) linear_extrude(led_plat_h+0.01)
        offset(r=4) square([led_plat_l-8, led_plat_w-8], center=true);
}
// Markierungen auf der Deckfläche (Deckel-Koordinaten: z=0 Innenseite, z=lid_t Oberseite)
module top_marks() {
    // 0°-Pfeil + Mic-Nummern
    rotate(mic_angles[0]) translate([R_o-top_chamfer-6, 0, lid_t-0.6]) linear_extrude(1) polygon([[-4,0],[1,2.6],[1,-2.6]]);   // zeigt auf Mic 1
    for (i=[0:len(mic_angles)-1]) polar(mic_angles[i], mic_radius-16)
        translate([0,0,lid_t-0.6]) rotate(-mic_angles[i]) linear_extrude(1)
            text(str(i+1), size=5, halign="center", valign="center", font="Liberation Sans:style=Bold");
    lid_labels();
}

// =====================================================================
//  OBERSCHALE  (z=0 Unterkante Wand, z=shell_h Oberseite)
// =====================================================================
// Querschnitt (r,z) der Schale: Wand + Deckfläche + Fasen, innen mit Einführschräge
function shell_profile() = [
    [0, base_h], [r_c2, base_h], [inner_r, z_c1],
    [inner_r, 0.5], [inner_r+0.5, 0],                     // Einführschräge für die Platte
    [R_o-bot_chamfer, 0], [R_o, bot_chamfer],
    [R_o, shell_h-top_chamfer], [R_o-top_chamfer, shell_h],
    [0, shell_h]
];
// Innenraum (für das Beschneiden der Dome)
function cavity_profile() = [[0,-1], [inner_r,-1], [inner_r, z_c1], [r_c2, base_h], [0, base_h]];
module cavity(grow=0) {
    rotate_extrude($fn=shell_fn) intersection() {
        offset(delta=grow) polygon(cavity_profile());
        translate([0,-5]) square([R_o, shell_h+10]);
    }
}
// Schraubdom mit Steg zur Wand; Unterkante = Oberkante Bodenplatte
module plate_boss(a) {
    hull() {
        polar(a, plate_screw_r) translate([0,0,floor_t]) cylinder(d=plate_boss_d, h=base_h-floor_t+0.01);
        polar(a, inner_r+0.3) translate([-0.5, -plate_boss_d/2, floor_t]) cube([1, plate_boss_d, base_h-floor_t+0.01]);
    }
}
module shell() {
    difference() {
        union() {
            rotate_extrude($fn=shell_fn) polygon(shell_profile());
            translate([0,0,base_h]) {
                for (a=mic_angles) polar(a, mic_radius) mic_mount_pos();
                led_plateau();
                mirror([0,0,1]) imu_mount();          // BMI160 hängt unter dem Deckel
            }
            intersection() {
                cavity(0.6);                   // Stege enden in der Wand, nie außen
                union() for (a=plate_screw_angles) plate_boss(a);
            }
        }
        translate([0,0,base_h]) {
            for (a=mic_angles) polar(a, mic_radius) mic_mount_neg();
            led_neg();
            top_marks();
        }
        // Gewinde-Kernloch M3 (selbstschneidend), 12 mm tief
        for (a=plate_screw_angles) polar(a, plate_screw_r) translate([0,0,floor_t-0.01]) cylinder(d=m3_pilot, h=12);
        // Zwei Stecker-Fenster bei 270°: unten Laden (TP4056), oben Daten (native USB-Buchse des ESP)
        for (p=ports) {
            translate([p[0], -inner_r + 3, p[1]]) rotate([90,0,0]) linear_extrude(wall + 6)
                offset(r=port_r) square([port_w - 2*port_r, port_h - 2*port_r], center=true);
            wall_text(p[2], 270 + atan2(p[0], R_o) , p[1] + port_h/2 + 3.2, 4.0, 3.9);
        }
    }
}

// =====================================================================
//  BODENPLATTE  (Einbaulage: Unterseite z=plate_inset, Oberseite z=floor_t)
// =====================================================================
module plate() {
    difference() {
        union() {
            translate([0,0,plate_inset]) cylinder(r=plate_r, h=plate_t, $fn=shell_fn);
            intersection() {
                cylinder(r=plate_r-0.15, h=base_h);
                translate([0,0,floor_t-0.01]) union() {
                    battery_mount();
                    esp_mount();
                    charger_mount();
                }
            }
        }
        // M3 Senkkopf von unten
        for (a=plate_screw_angles) polar(a, plate_screw_r) {
            translate([0,0,plate_inset-1]) cylinder(d=m3_clear, h=plate_t+2);
            translate([0,0,plate_inset-0.01]) cylinder(d1=m3_csk, d2=m3_clear, h=(m3_csk-m3_clear)/2+0.01);
        }
        // Mulden für Gummifüße
        for (a=feet_angles) polar(a, feet_r) translate([0,0,plate_inset-0.01]) cylinder(d=foot_recess_d, h=foot_recess_t+0.01);
        // Griffmulde am Rand (Platte lässt sich mit dem Fingernagel heraushebeln)
        polar(270, plate_r) translate([0,0,plate_inset-0.01]) scale([1,2.2,1]) cylinder(r=2.0, h=0.8);
        plate_labels();
    }
}

// Akkuhalter: Eckführungen + 4 Pfosten für 2 Spannbügel (M3)
module battery_mount() {
    x0=-batt_l/2; x1=batt_l/2; y0=batt_y0; y1=batt_y0+batt_w;
    for (sx=[-1,1], sy=[-1,1]) corner_guide(sx<0?x0:x1, sy<0?y0:y1, sx, sy, 5, g=0.5, b=2, a=6);
    for (x=batt_strap_x, y=[y0-0.5-batt_post_d/2, y1+0.5+batt_post_d/2])
        translate([x,y,0]) post(batt_post_d, batt_h-0.3, m3_pilot, 12);
}
// ESP32: Auflagen an den Schmalseiten, Eckführungen, 2 Pfosten für Klemmfinger
// Platinen- -> Weltkoordinaten: (lx, ly) -> (esp_xc + 14,05 − ly, esp_yu + 57,2 − lx)
module esp_frame() { translate([esp_xc + esp_w/2, esp_yu + esp_l, 0]) multmatrix([[0,-1,0,0],[-1,0,0,0],[0,0,1,0],[0,0,0,1]]) children(); }
// ESP: zwei Stirnböcke. Die Platine liegt nur an den Schmalseiten auf (Modul-Ende: mittig unter dem Modul,
// USB-Ende: unter den beiden USB-C-Buchsen). Beide Stiftreihen hängen frei -> Dupont-Stecker von unten.
module esp_mount() {
    zt = esp_z + esp_t + 1.5;
    esp_frame() {
        // Modul-Ende (lx < 0): Stirnwand bis knapp unter die Platinen-Oberseite (Modul ragt darüber), Auflage, Seitenwangen
        translate([-3.3, -2.1, 0]) cube([3.0, esp_w + 4.2, esp_z + 1.4]);
        translate([-0.31, 4, 0]) cube([3.3, 20, esp_z]);
        for (y=[-2.1, esp_w + 0.3]) translate([-3.3, y, 0]) cube([6.3, 1.8, zt]);
        // USB-Ende an der Wand: Brücke über dem Lader. Zwei Wände zwischen Lader und Stiftleisten,
        // darauf ein Deck unter der Platinenmitte (die Dupont-Stecker der letzten Pins bleiben frei).
        translate([esp_l - 4.5, bridge_ly[0], esp_z - 3]) cube([4.5, bridge_ly[1] - bridge_ly[0], 3]);
        for (ly=[bridge_ly[0], bridge_ly[1] - 1.8]) translate([esp_l - 4.5, ly, 0]) cube([4.5, 1.8, esp_z]);
        for (y=[-2.1, esp_w + 0.3]) translate([esp_l - 6.0, y, 0]) cube([6.0, 1.8, zt]);   // Seitenwangen
        // Pfosten für die Klemmfinger: Modul-Ende hinter der Antenne, USB-Ende neben J1 (Finger auf die USB-Buchse)
        translate([-esp_ant - 4.5, esp_w/2, 0]) post(7, esp_z + esp_press - 0.2, m2_pilot, 8);
        translate([esp_l - 7, esp_w + 4.5, 0]) post(7, esp_z + esp_press - 0.2, m2_pilot, 8);
        translate([esp_l - 8, esp_w + 0.3, 0]) cube([2, 1.5, esp_z * 0.6]);                 // Steg Wange – Pfosten
        // Versteifung: Steg zwischen Stirnwand und Pfosten
        translate([-esp_ant - 4.5, esp_w/2 - 1, 0]) cube([esp_ant + 4.5 - 3.3, 2, esp_z * 0.6]);
    }
}
bridge_ly = [esp_w/2 - 11.05, esp_w/2 + 11.05];   // Brücke: |x| ≤ 11,05 (Dupont-Stecker ab 11,5, Lader bis 8,75)
// BMI160: 4 Auflagepunkte, Haken an einer Schmalseite, Klemmfinger an der anderen.
// v5: im Deckel (in shell() gespiegelt eingebaut, z zählt dort vom Deckel nach unten)
module imu_mount() {
    x0=imu_x0; x1=imu_x0+imu_w; y0=imu_y0; y1=imu_y0+imu_l;
    for (x=[x0, x1-3], y=[y0, y1-3]) translate([x,y,0]) cube([3,3,imu_z]);
    for (sx=[-1,1]) corner_guide(sx<0?x0:x1, y0, sx, -1, imu_z+imu_t+1);
    // Haken (Platine wird darunter geschoben)
    translate([x0+2, y1+0.3, 0]) cube([imu_w-4, 2, imu_z+imu_t+1.8]);
    translate([x0+2, y1-1.7, imu_z+imu_t+0.2]) cube([imu_w-4, 2.01, 1.6]);
    translate([(x0+x1)/2, y0-6, 0]) post(7, imu_z+imu_t-0.2, m2_pilot, 7);
}
// Platine mit 4 Eckführungen, 2 Auflageschienen, 1 Klemmfinger-Pfosten (unten)
module board_bay(x0, y0, l, w, z, t, side="bottom") {
    for (y=[y0+1, y0+w-3]) translate([x0+2, y, 0]) cube([l-4, 2, z]);
    for (sx=[-1,1], sy=[-1,1]) corner_guide(sx<0?x0:x0+l, sy<0?y0:y0+w, sx, sy, z+t+1, a=4);
    translate(side=="bottom" ? [x0+l/2, y0-4.5, 0] : [x0+l+4.5, y0+w/2, 0]) post(7, z+t-0.2, m2_pilot, 6);
}
module sd_mount() {
    x0=sd_x0; y0=sd_y0; x1=sd_x0+sd_w; y1=sd_y0+sd_l;
    for (x=[x0+1, x1-3]) translate([x, y0+2, 0]) cube([2, sd_l-4, sd_z]);            // Auflage
    for (sx=[-1,1]) corner_guide(sx<0?x0:x1, (y0+y1)/2, sx, 1, sd_z+sd_t+1, a=4);    // seitliche Führung
    // Haken oben (Platine drunterschieben)
    translate([x0+3, y1+0.3, 0]) cube([sd_w-6, 1.8, sd_z+sd_t+1.8]);
    translate([x0+3, y1-1.4, sd_z+sd_t+0.2]) cube([sd_w-6, 1.71, 1.6]);
    // Schnapphaken unten (federt beim Einsetzen)
    translate([x0+5, y0-0.3-1.0, 0]) {
        cube([sd_w-10, 1.0, sd_z+sd_t+2.2]);
        translate([0, 0, sd_z+sd_t+0.2]) hull() {
            cube([sd_w-10, 1.0+0.7, 0.8]);
            translate([0,0,1.9]) cube([sd_w-10, 1.0, 0.1]);
        }
    }
}
// Lader längs in y: 2 Auflageschienen, Eckführungen hinten, Klemmfinger hinten.
// Vorne (Buchse) führen die Wände der ESP-Brücke seitlich; die Wand der Schale ist der Anschlag.
module charger_mount() {
    if (with_sd) sd_mount();
    x0 = -chg_w/2; y0 = chg_y0; y1 = chg_y0 + chg_l;
    for (x=[x0 + 1, -x0 - 3]) translate([x, y0 + 0.5, 0]) cube([2, chg_l - 1, chg_z]);
    for (sx=[-1,1]) corner_guide(sx*chg_w/2, y1, sx, 1, chg_z + chg_t + 1, a=4);
    translate([0, y1 + 4.5, 0]) post(7, chg_z + chg_t - 0.2, m2_pilot, 6);
    board_bay(pwr_x0, pwr_y0, pwr_l, pwr_w, pwr_z, pwr_t, "right");
}

// =====================================================================
//  KLEINTEILE
// =====================================================================
module mic_clamp() {          // liegt mit der Andrucklippe nach oben
    difference() {
        hull() {
            cylinder(r=collar_ci+collar_w, h=clamp_t);
            for (s=[-1,1]) translate([0, s*mic_screw_off, 0]) cylinder(r=3, h=clamp_t);
        }
        translate([-5.8, -4.4, -1]) cube([11.6, 8.8, clamp_t+2]);   // Platz für Chip, Pins, Kabel
        for (s=[-1,1]) translate([0, s*mic_screw_off, -1]) cylinder(d=m2_clear, h=clamp_t+2);
    }
    // Andrucklippen an den freien Rändern (keine Lötpads dort)
    translate([0,0,clamp_t-0.01]) intersection() {
        difference() { cylinder(r=collar_ci-0.4, h=clamp_lip_h+0.01); translate([0,0,-1]) cylinder(r=5.4, h=clamp_lip_h+2); }
        translate([-2.8, -10, 0]) cube([5.6, 20, clamp_lip_h+1]);
    }
}
module finger(len=finger_len) {   // Klemmfinger mit Langloch (2,5 mm verstellbar)
    difference() {
        hull() {
            cylinder(d=finger_w, h=finger_t);
            translate([len,0,0]) cylinder(d=finger_w, h=finger_t);
        }
        hull() for (x=[0, 2.5]) translate([x,0,-1]) cylinder(d=m2_clear, h=finger_t+2);
    }
}
module led_bar() {           // Klemmleiste für 3 LEDs
    difference() {
        hull() for (sx=[-1,1]) translate([sx*led_bar_x, 0, 0]) cylinder(d=6, h=finger_t);
        for (sx=[-1,1]) translate([sx*led_bar_x, 0, -1]) cylinder(d=m2_clear, h=finger_t+2);
    }
}
module batt_strap() {
    L = batt_w + 1 + batt_post_d;
    difference() {
        translate([-batt_post_d/2, -L/2 - batt_post_d/2, 0]) cube([batt_post_d, L + batt_post_d, 2.5]);
        for (s=[-1,1]) translate([0, s*L/2, -1]) cylinder(d=m3_clear, h=5);
    }
}
module parts() {
    for (i=[0:len(mic_angles)-1]) translate([i*24, 0, 0]) mic_clamp();
    translate([-2, 22, 0]) rotate(90) finger(14.5);                    // ESP Modul-Ende
    for (i=[1:2]) translate([i*10 - 2, 22, 0]) rotate(90) finger(9);   // ESP USB-Ende, BMI160 (Deckel)
    for (i=[0:1]) translate([30 + i*10 - 2, 42, 0]) rotate(90) finger(5);  // Lader, Lochraster
    for (i=[0:1]) translate([20, 62 + i*9, 0]) led_bar();                // WS2812-Klemmleisten
    for (i=[0:1]) translate([97 + i*14, 10, 0]) batt_strap();
}
module tpu() {
    for (i=[0:len(mic_angles)-1]) translate([i*9, 0, 0]) difference() {
        cylinder(d=gasket_od, h=gasket_t); translate([0,0,-1]) cylinder(d=gasket_id, h=gasket_t+2);
    }
    for (i=[0:2]) translate([i*13, 13, 0]) foot();
}
module foot() {               // Fuß Ø9,8 mit gerundeter Lauffläche
    hull() {
        translate([0,0,0.8]) cylinder(d=foot_d-0.2, h=foot_h-0.8);
        cylinder(d=foot_d-1.6, h=0.01);
    }
}
module screw_m3_csk(len=12) {  // Senkkopf DIN 7991, Kopf unten (Einbaulage von unten)
    color([0.55,0.56,0.58]) {
        cylinder(d1=6, d2=3, h=1.65);
        cylinder(d=2.9, h=len);
    }
}

// =====================================================================
//  BAUTEIL-ATTRAPPEN (nur Vorschau)
// =====================================================================
module inmp441_dummy() {      // im Deckel-Koordinatensystem, Port-Seite am Deckel
    color([0.08,0.08,0.08]) translate([0,0,-mic_pcb_t]) difference() {
        cylinder(d=mic_pcb_d, h=mic_pcb_t);
        for (s=[-1,1]) translate([s*7.4,0,-1]) cylinder(d=1.6, h=3);
    }
    color("silver") translate([-2.4,-1.9,-mic_pcb_t-1]) cube([4.7,3.8,1]);
    for (s=[-1,1]) {
        color(s>0 ? "red" : "yellow") for (j=[-1:1]) translate([s*pad_col_dx, j*2.54, -mic_pcb_t-5]) cylinder(d=1.2, h=5);
    }
    color([0.15,0.15,0.15]) translate([0,0,0]) difference() {
        cylinder(d=gasket_od, h=gasket_t-gasket_sq); translate([0,0,-1]) cylinder(d=gasket_id, h=3);
    }
}
module ws2812_dummy() {
    color("white") translate([0,0,-led_plat_h-0.2]) cylinder(d=led_pcb_d, h=led_pcb_t);
    color("ivory") translate([-2.5,-2.5,-led_plat_h-0.2+led_pcb_t]) cube([5,5,1.6]);
}
module esp_dummy(dupont=true) {
    translate([0,0,floor_t+esp_z]) esp_frame() {
        color([0.1,0.1,0.12]) cube([esp_l, esp_w, esp_t]);
        color([0.05,0.05,0.06]) translate([-esp_ant, esp_mod_y[0], esp_t]) cube([25.5, esp_mod_y[1]-esp_mod_y[0], 0.8]);   // Modul-Platine
        color("silver") translate([0.6, esp_mod_y[0]+0.8, esp_t+0.8]) cube([18.4, esp_mod_y[1]-esp_mod_y[0]-1.6, 2.35]);  // Schirmblech
        color("lightgray") for (yy=esp_usbc_y) translate([esp_l-7.0, yy[0], esp_t]) cube([7.0+esp_usb, yy[1]-yy[0], 3.15]);
        color("white") translate([36.1, 18, esp_t]) cube([5, 5, 1.6]);                                 // RGB-LED
        color([0.3,0.3,0.3]) for (x=[23.3, 28.4]) translate([x-2, 7.3, esp_t]) cube([4, 4, 1.5]);      // RST, BOOT
        for (ly=[1.27, esp_w-1.27]) {
            color([0.12,0.12,0.12]) translate([0.42, ly-1.27, -2.5]) cube([22*2.54, 2.54, 2.5]);       // Leistenkörper
            color("gold") for (i=[0:21]) translate([1.69+i*2.54-0.32, ly-0.32, -8.5]) cube([0.64, 0.64, 6]);
        }
        // ein paar Dupont-Buchsen zur Kontrolle des Freiraums
        if (dupont) for (p=[[1.27,[5:8]], [esp_w-1.27,[3:8]]]) for (i=p[1]) {
            color([0.1,0.1,0.1]) translate([1.69+i*2.54-1.25, p[0]-1.25, -17]) cube([2.5, 2.5, 14.5]);
            color(i%2 ? "red" : "yellow") translate([1.69+i*2.54, p[0], -22]) cylinder(d=1.3, h=5);
        }
    }
}
module battery_dummy() {
    x0=-batt_l/2; y0=batt_y0;
    color([0.12,0.12,0.12]) difference() {
        translate([x0, y0, floor_t]) cube([batt_l, batt_w, 16]);
        translate([x0+3, y0+2, floor_t+2]) cube([batt_l-6, batt_w-4, 20]);
    }
    for (j=[0:1]) {
        color([0.2,0.45,0.85]) translate([x0+5, y0+batt_w/4 + j*batt_w/2, floor_t+batt_h-9.25]) rotate([0,90,0]) cylinder(d=18.5, h=65);
    }
}
module imu_dummy() {          // Deckel-Koordinaten (z nach oben = zum Deckel), Chip zeigt zum Deckel
    color([0.5,0.2,0.6]) translate([imu_x0, imu_y0, -imu_z-imu_t]) cube([imu_w, imu_l, imu_t]);
    color([0.15,0.15,0.15]) translate([imu_x0+imu_w/2-1.5, imu_y0+imu_l/2-1.25, -imu_z]) cube([3,2.5,0.8]);
    color("red") for (j=[0:4]) translate([imu_x0+1.3, imu_y0+2.5+j*2.54, -imu_z-imu_t-4]) cylinder(d=1.2, h=4);  // angelötete Litzen
}
module sd_dummy() {
    color([0.1,0.1,0.12]) translate([sd_x0, sd_y0, floor_t+sd_z]) cube([sd_w, sd_l, sd_t]);
    color("silver") translate([sd_x0+2.5, sd_y0+1, floor_t+sd_z+sd_t]) cube([13, 14, 1.8]);
}
module charger_dummy() {
    if (with_sd) sd_dummy();
    // Lader TP4056 (Buchse nach −y)
    color([0.15,0.3,0.75]) translate([-chg_w/2, chg_y0, floor_t+chg_z]) cube([chg_w, chg_l, chg_t]);
    color("lightgray") translate([-4.5, chg_y0-chg_usb, floor_t+chg_z+chg_t]) cube([9, 7.3, 3.2]);
    color([0.1,0.1,0.1]) for (y=[11, 19]) translate([-2.5, chg_y0+y, floor_t+chg_z+chg_t]) cube([5,4,1.2]);
    // Lochraster mit Teilern
    color([0.75,0.55,0.25]) translate([pwr_x0, pwr_y0, floor_t+pwr_z]) cube([pwr_l, pwr_w, pwr_t]);
    color([0.15,0.15,0.15]) for (i=[0:5]) translate([pwr_x0+3+i*3.6, pwr_y0+5, floor_t+pwr_z+pwr_t]) cube([1.8, 8, 1.8]);
}
module hardware_in_base() {
    esp_dummy(); battery_dummy(); charger_dummy();
    // Klemmfinger + Bügel
    color("orange") {
        translate(concat(esp_w2(-esp_ant-4.5, esp_w/2), [floor_t+esp_z+esp_press-0.2])) rotate(-90) finger(14.5);
        translate(concat(esp_w2(esp_l-7, esp_w+4.5), [floor_t+esp_z+esp_press-0.2])) finger(9);
        translate([0, chg_y0+chg_l+4.5, floor_t+chg_z+chg_t-0.2]) rotate(-90) finger(5);
        translate([pwr_x0+pwr_l+4.5, pwr_y0+pwr_w/2, floor_t+pwr_z+pwr_t-0.2]) rotate(180) finger(5);
        for (x=batt_strap_x) translate([x, batt_y0+batt_w/2, floor_t+batt_h-0.3]) batt_strap();
    }
}
module hardware_in_lid() {   // Deckel-Koordinaten
    for (a=mic_angles) polar(a, mic_radius) {
        inmp441_dummy();
        color("orange") translate([0,0,-collar_h-clamp_t]) mic_clamp();
    }
    for (x=led_xs) translate([x,0,0]) ws2812_dummy();
    color("orange") for (sy=[-1,1]) translate([0, sy*led_bar_y, -led_plat_h-finger_t]) led_bar();
    imu_dummy();
    color("orange") translate([0, imu_y0-6, -imu_z-imu_t+0.2-finger_t]) rotate(90) finger();
}

// =====================================================================
// ---- Einzelteile in Einbaulage (für das Produkt-Rendering) ----
usb_faces = [[0, chg_y0 - chg_usb, usb_zc], [esp_port_x, esp_yu - esp_usb, esp_port_z]];
module usb_receptacle() {
    for (f=usb_faces) translate([f[0], f[1], f[2]]) rotate([-90,0,0]) {
        difference() {
            hull() for (s=[-1,1]) translate([s*(8.9-3.2)/2,0,0]) cylinder(d=3.2, h=7);
            translate([0,0,-1]) hull() for (s=[-1,1]) translate([s*(8.3-2.6)/2,0,0]) cylinder(d=2.6, h=9);
        }
    }
}
module usb_tongue() { for (f=usb_faces) translate([f[0]-3.3, f[1]+0.8, f[2]-0.35]) cube([6.6, 6, 0.7]); }

// Einbaulage: Füße hängen unter der Platte
module feet_installed() {
    for (a=feet_angles) polar(a, feet_r)
        translate([0,0,plate_inset+foot_recess_t]) mirror([0,0,1]) foot();
}
module shell_hw() { translate([0,0,base_h]) hardware_in_lid(); }
module plate_hw() {
    hardware_in_base();
    for (a=plate_screw_angles) polar(a, plate_screw_r) translate([0,0,plate_inset]) screw_m3_csk(12);
}
module cut_half() {             // Schnitt in der Ebene x=−4 (durch beide USB-Buchsen und den Dom bei 90°)
    intersection() { children(); translate([-4,-100,-20]) cube([200,200,100]); }
}

if (part == "none") {
} else if (part == "shell_asm") {
    shell();
} else if (part == "plate_asm") {
    plate();
} else if (part == "feet_asm") {
    feet_installed();
} else if (part == "usb_metal") {
    usb_receptacle();
} else if (part == "usb_tongue") {
    usb_tongue();
} else if (part == "led_glow0" || part == "led_glow1" || part == "led_glow2") {
    i = part == "led_glow0" ? 0 : (part == "led_glow1" ? 1 : 2);
    translate([led_xs[i],0,base_h+lid_t-1.25]) cylinder(d=led_light_d+1.6, h=0.3);
} else if (part == "shell") {
    translate([0,0,shell_h]) rotate([180,0,0]) shell();
} else if (part == "plate") {
    translate([0,0,-plate_inset]) plate();
} else if (part == "parts") {
    parts();
} else if (part == "tpu") {
    tpu();
} else if (part == "shell_view") {
    rotate([180,0,0]) translate([0,0,-shell_h]) { color([0.9,0.9,0.9]) shell(); shell_hw(); }
} else if (part == "layout") {
    color([0.85,0.85,0.85]) plate();
    plate_hw();
} else if (part == "section") {
    cut_half() {
        color([0.78,0.79,0.80]) shell();
        color([0.62,0.64,0.68]) plate();
        color([0.12,0.12,0.12]) feet_installed();
    }
    cut_half() { shell_hw(); }
    plate_hw();
} else if (part == "bottom") {
    rotate([180,0,0]) {
        color([0.78,0.79,0.80]) shell();
        color([0.70,0.71,0.73]) plate();
        color([0.12,0.12,0.12]) feet_installed();
        for (a=plate_screw_angles) polar(a, plate_screw_r) translate([0,0,plate_inset]) screw_m3_csk(12);
    }
} else if (part == "exploded") {
    translate([0,0,explode]) { color([0.85,0.86,0.88]) shell(); shell_hw(); }
    color([0.70,0.71,0.73]) plate(); plate_hw();
    translate([0,0,-explode/3]) color([0.12,0.12,0.12]) feet_installed();
} else {
    color([0.80,0.81,0.83]) shell();
    color([0.12,0.12,0.12]) feet_installed();
}
