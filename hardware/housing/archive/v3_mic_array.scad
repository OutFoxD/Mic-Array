// =====================================================================
//  Mikrofon-Array Puck v3
//  3x INMP441 (100/120/140°) · ESP32-S3-DevKitC-1 · 2x18650 + BMS
//  BMI160 · WS2812 · Lader + Power-Platine innen
//  Einzige Buchse außen: USB-C-Breakout an den USB-Pins des ESP32 (GPIO19/20)
//  -> Laden, Flashen, USB-Audio
//
//  part = "lid"     Deckel (Druckausrichtung: Oberseite aufs Bett)
//         "base"    Unterteil
//         "parts"   Kleinteile: 3 Mic-Klemmringe, 6 Klemmfinger, 2 Akkubügel
//         "tpu"     TPU: 3 Dichtringe + 4 Füße
//         "assembly" / "cutaway" / "layout"  Vorschau mit Bauteilen
//
//  Alles mit >>> MESSEN <<< markierte bitte am echten Teil nachmessen.
// =====================================================================

part    = "assembly";
explode = 0;
$fn = 64;

// ---------------- Gehäuse ----------------
outer_d  = 140;
wall     = 2.5;
floor_t  = 2.5;
base_h   = 42;          // Außenhöhe Unterteil
lid_t    = 3.0;
chamfer  = 1.2;
inner_r  = outer_d/2 - wall;

lid_screw_angles = [60, 160, 290];   // M3 Senkkopf x 12, von oben
lid_boss_d  = 8;
lid_screw_r = inner_r - lid_boss_d/2 + 1.5;

m3_pilot = 2.6;  m3_clear = 3.4;  m3_csk = 6.4;
m2_pilot = 1.7;  m2_clear = 2.3;

// ---------------- Mikrofone (INMP441, rund 14 mm) ----------------
mic_angles  = [0, 100, 220];
mic_radius  = 45;
mic_pcb_d   = 14.0;     // laut Händlerbild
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
led_pcb_d   = 10.0;
led_pcb_t   = 1.0;      // >>> MESSEN <<<
led_xs      = [-14, 0, 14];
led_labels  = ["AN", "REC", "CLOUD"];
led_plat_l  = 56; led_plat_w = 24;
led_plat_h  = 4;
led_light_d = 4.5;
led_bar_y   = 6.5;      // Klemmleisten oberhalb/unterhalb der LED-Reihe
led_bar_x   = 23;       // Schrauben der Klemmleisten

// ---------------- microSD-Modul (SPI, 3,3 V) ----------------
sd_w = 18; sd_l = 21; sd_t = 1.6;        // >>> MESSEN <<<
sd_x0 = -9; sd_y0 = -51.5; sd_z = 3;

// ---------------- Akkuhalter 2x18650 + BMS ----------------
batt_l = 80;            // >>> MESSEN <<< (inkl. BMS)
batt_w = 41;            // >>> MESSEN <<<
batt_h = 22;            // >>> MESSEN <<< Oberkante Zellen/Box
batt_y0 = 8;            // Unterkante in y
batt_strap_x = [-15, 15];
batt_post_d = 9;

// ---------------- ESP32-S3-DevKitC-1 ----------------
esp_l = 68.6;           // >>> MESSEN <<< (Nachbauten ~63–69 mm)
esp_w = 25.5;
esp_t = 1.6;
esp_z = 13;             // Platinen-Unterseite über Boden (Stiftleisten hängen frei)
esp_y = [-28, -28 + 25.5];
esp_press_usb = esp_t + 3.2;   // Klemmfinger drückt auf USB-C-Buchsen (+x Seite)
esp_press_ant = esp_t + 0.8;   // ... und auf den Antennenteil des Moduls (−x Seite)

// ---------------- BMI160 ----------------
imu_w = 13;  imu_l = 18;  imu_t = 1.6;   // >>> MESSEN <<<
imu_x0 = 45; imu_y0 = -14;               // Ecke unten links
imu_z  = 4;

// ---------------- USB-C Breakout (mit D+/D−) an der Wand ----------------
bo_w = 15; bo_l = 13; bo_t = 1.6;        // >>> MESSEN <<<
bo_z = 3;                                // Platine über Boden
bo_y_out = -sqrt(inner_r*inner_r - (bo_w/2)*(bo_w/2)) + 0.3;   // Buchsenseite an der Wand
bo_y_in  = bo_y_out + bo_l;
usb_cut_w = 10.2; usb_cut_h = 4.4;
usb_zc    = floor_t + bo_z + bo_t + 1.6;
usb_recess_w = 13.5; usb_recess_h = 7.5; usb_recess_d = 1.5;

// ---------------- Lader (innen) + Power-Platine (Lochraster) ----------------
chg_l = 28; chg_w = 17.5; chg_t = 1.6;   // >>> MESSEN <<<  (liegt längs in x)
chg_x0 = -40; chg_y0 = -52; chg_z = 3;
pwr_l = 28; pwr_w = 18; pwr_t = 1.6;     // Lochraster: Power-Path, Teiler, Pulldowns + Buck-Boost
pwr_x0 = 12;  pwr_y0 = -52; pwr_z = 4;

// ---------------- Beschriftung ----------------
label_name  = "MIC ARRAY";               // Name oben am Rand (graviert)
label_font  = "Liberation Sans:style=Bold";
engrave     = 0.6;

finger_w = 7; finger_t = 2; finger_len = 9;
bo_post_x = bo_w/2 + 6;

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
        arc_text(label_name, outer_d/2-13, 270, 5.5, 5.2);                 // Name unten am Rand
        for (a=mic_angles) polar(a, mic_radius) ring(6.4, 7.6, engrave+1);  // Ringe um die Schalllöcher
        for (i=[0:2]) translate([led_xs[i],0,0]) {
            ring(8.6, 9.8, engrave+1);                                        // Ring um jede LED
            translate([0,-8.6,0]) linear_extrude(engrave+1)
                text(led_labels[i], size=2.8, font=label_font, halign="center", valign="center");
        }
    }
}
module base_labels() {
    wall_text("USB-C", 270, usb_zc + 8.5, 4.2, 3.9);
    // Boden (gespiegelt, damit es von unten lesbar ist)
    translate([0,0,-1]) linear_extrude(1+engrave) mirror([1,0,0]) {
        translate([0, 14]) text(str(label_name, " · v3"), size=5, font=label_font, halign="center");
        translate([0, 5])  text("2× 18650 Li-Ion parallel (1S2P)", size=3.4, font=label_font, halign="center");
        translate([0, -2]) text("USB-C 5 V DC · Laden · Audio · Daten", size=3.4, font=label_font, halign="center");
        translate([0, -9]) text("LED an = Aufnahme läuft", size=3.4, font=label_font, halign="center");
        translate([0,-16]) text("Pfeil oben = Mic 1 = 0°", size=3.4, font=label_font, halign="center");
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
module lid() {
    difference() {
        union() {
            chamfered_disc(outer_d, lid_t, ct=chamfer);
            for (a=mic_angles) polar(a, mic_radius) mic_mount_pos();
            led_plateau();
        }
        for (a=mic_angles) polar(a, mic_radius) mic_mount_neg();
        led_neg();
        for (a=lid_screw_angles) polar(a, lid_screw_r) {
            translate([0,0,-1]) cylinder(d=m3_clear, h=lid_t+2);
            translate([0,0,lid_t-(m3_csk-m3_clear)/2]) cylinder(d1=m3_clear, d2=m3_csk, h=(m3_csk-m3_clear)/2+0.01);
        }
        // 0°-Pfeil + Mic-Nummern
        translate([outer_d/2-chamfer-7, 0, lid_t-0.6]) linear_extrude(1) polygon([[4,0],[-1,2.6],[-1,-2.6]]);
        for (i=[0:len(mic_angles)-1]) polar(mic_angles[i], mic_radius-16)
            translate([0,0,lid_t-0.6]) rotate(-mic_angles[i]) linear_extrude(1)
                text(str(i+1), size=5, halign="center", valign="center", font="Liberation Sans:style=Bold");
        lid_labels();
    }
}

// =====================================================================
//  UNTERTEIL
// =====================================================================
module base() {
    difference() {
        union() {
            difference() {
                chamfered_disc(outer_d, base_h, cb=chamfer);
                translate([0,0,floor_t]) cylinder(r=inner_r, h=base_h);
            }
            intersection() {
                cylinder(r=inner_r+0.1, h=base_h);
                translate([0,0,floor_t-0.01]) union() {
                    battery_mount();
                    esp_mount();
                    imu_mount();
                    charger_mount();
                }
            }
            for (a=lid_screw_angles) polar(a, lid_screw_r) cylinder(d=lid_boss_d, h=base_h);
        }
        for (a=lid_screw_angles) polar(a, lid_screw_r) translate([0,0,base_h-12]) cylinder(d=m3_pilot, h=13);
        // USB-C Durchbruch + Aussparung für den Stecker
        translate([0, -inner_r+2, usb_zc]) rotate([90,0,0]) hull() for (s=[-1,1])
            translate([s*(usb_cut_w-usb_cut_h)/2, 0, 0]) cylinder(d=usb_cut_h, h=wall+4);
        translate([0, -outer_d/2 - 1 + usb_recess_d/2, usb_zc])
            cube([usb_recess_w, 2 + usb_recess_d, usb_recess_h], center=true);
        // Gummifüße
        for (i=[0:3]) rotate(45+i*90) translate([outer_d/2-18,0,-0.01]) cylinder(d=10.5, h=1.0);
        base_labels();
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
module esp_mount() {
    x0=-esp_l/2; x1=esp_l/2; y0=esp_y[0]; y1=esp_y[1]; yc=(y0+y1)/2;
    for (x=[x0, x1-3]) translate([x, yc-5, 0]) cube([3, 10, esp_z]);
    for (sx=[-1,1], sy=[-1,1]) corner_guide(sx<0?x0:x1, sy<0?y0:y1, sx, sy, esp_z+esp_t+1.5, a=4);
    translate([x1+4.5, yc, 0]) post(7, esp_z+esp_press_usb-0.2, m2_pilot, 8);
    translate([x0-7.5, yc, 0]) post(7, esp_z+esp_press_ant-0.2, m2_pilot, 8);
}
// BMI160: 4 Auflagepunkte, Haken an einer Schmalseite, Klemmfinger an der anderen
module imu_mount() {
    x0=imu_x0; x1=imu_x0+imu_w; y0=imu_y0; y1=imu_y0+imu_l;
    for (x=[x0, x1-3], y=[y0, y1-3]) translate([x,y,0]) cube([3,3,imu_z]);
    for (sx=[-1,1]) corner_guide(sx<0?x0:x1, y0, sx, -1, imu_z+imu_t+1);
    // Haken (Platine wird darunter geschoben)
    translate([x0+2, y1+0.3, 0]) cube([imu_w-4, 2, imu_z+imu_t+1.8]);
    translate([x0+2, y1-1.7, imu_z+imu_t+0.2]) cube([imu_w-4, 2.01, 1.6]);
    translate([(x0+x1)/2, y0-6, 0]) post(7, imu_z+imu_t-0.2, m2_pilot, 7);
}
// USB-C Breakout: Auflageschienen, Seitenführungen, Anschlag innen, Klemmfinger
module usb_mount() {
    yo=bo_y_out; yi=bo_y_in;
    for (s=[-1,1]) translate([s*(bo_w/2-1.5)-1, yo, 0]) cube([2, bo_l, bo_z]);
    for (s=[-1,1]) translate([s>0 ? bo_w/2+0.3 : -bo_w/2-0.3-1.6, yo-1, 0]) cube([1.6, bo_l-5, bo_z+bo_t+1]);
    translate([-5, yi+0.2, 0]) cube([10, 1.8, bo_z+bo_t+0.6]);
    translate([bo_post_x, yi-3.5, 0]) post(7, bo_z+bo_t-0.2, m2_pilot, 6);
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
module charger_mount() {
    sd_mount();
    usb_mount();
    board_bay(chg_x0, chg_y0, chg_l, chg_w, chg_z, chg_t, "bottom");
    board_bay(pwr_x0, pwr_y0, pwr_l, pwr_w, pwr_z, pwr_t, "right");   // unten wäre der Deckel-Dom im Weg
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
    for (i=[0:2]) translate([i*24, 0, 0]) mic_clamp();
    for (i=[0:2]) translate([i*10 - 2, 22, 0]) rotate(90) finger(9);   // ESP x2, BMI160
    for (i=[0:2]) translate([30 + i*10 - 2, 42, 0]) rotate(90) finger(5);  // USB-Breakout, Lader, Power-Platine
    for (i=[0:1]) translate([20, 62 + i*9, 0]) led_bar();                // WS2812-Klemmleisten
    for (i=[0:1]) translate([75 + i*14, 10, 0]) batt_strap();
}
module tpu() {
    for (i=[0:2]) translate([i*9, 0, 0]) difference() {
        cylinder(d=gasket_od, h=gasket_t); translate([0,0,-1]) cylinder(d=gasket_id, h=gasket_t+2);
    }
    for (i=[0:3]) translate([i*13, 13, 0]) cylinder(d=10.2, h=4);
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
        color("gold") translate([s*pad_col_dx-1.25, -3.8, -mic_pcb_t-2.5]) cube([2.5, 7.6, 2.5]);
        color("silver") for (j=[-1:1]) translate([s*pad_col_dx-0.32, j*2.54-0.32, -mic_pcb_t-8.5]) cube([0.64,0.64,8.5]);
    }
    color([0.15,0.15,0.15]) translate([0,0,0]) difference() {
        cylinder(d=gasket_od, h=gasket_t-gasket_sq); translate([0,0,-1]) cylinder(d=gasket_id, h=3);
    }
}
module ws2812_dummy() {
    color("white") translate([0,0,-led_plat_h-0.2]) cylinder(d=led_pcb_d, h=led_pcb_t);
    color("ivory") translate([-2.5,-2.5,-led_plat_h-0.2+led_pcb_t]) cube([5,5,1.6]);
}
module esp_dummy() {
    x0=-esp_l/2; y0=esp_y[0]; z=floor_t+esp_z;
    color([0.1,0.1,0.12]) translate([x0, y0, z]) cube([esp_l, esp_w, esp_t]);
    color([0.05,0.05,0.05]) translate([x0-0.5, y0+3.25, z+esp_t]) cube([6, 19, 0.8]);     // Antenne (−x)
    color("silver") translate([x0+5.5, y0+3.25, z+esp_t]) cube([13, 19, 3.1]);           // Modul-Abschirmung
    color("lightgray") for (dy=[4, 14]) translate([esp_l/2-7.3, y0+dy, z+esp_t]) cube([7.5, 9, 3.2]); // 2x USB-C
    color("gold") for (y=[y0+1.27, y0+esp_w-1.27]) translate([x0+5, y-1.27, z-2.5]) cube([esp_l-10, 2.54, 2.5]);
    color("lime") translate([10, y0+esp_w/2, z+esp_t]) cylinder(d=2, h=1);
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
    color("darkgreen") translate([x1_b(), y0+8, floor_t+4]) cube([3, batt_w-16, 12]);  // BMS an der Stirnseite
}
function x1_b() = batt_l/2 - 3.2;
module imu_dummy() {
    color([0.5,0.2,0.6]) translate([imu_x0, imu_y0, floor_t+imu_z]) cube([imu_w, imu_l, imu_t]);
    color([0.15,0.15,0.15]) translate([imu_x0+imu_w/2-1.5, imu_y0+imu_l/2-1.25, floor_t+imu_z+imu_t]) cube([3,2.5,0.8]);
}
module sd_dummy() {
    color([0.1,0.1,0.12]) translate([sd_x0, sd_y0, floor_t+sd_z]) cube([sd_w, sd_l, sd_t]);
    color("silver") translate([sd_x0+2.5, sd_y0+1, floor_t+sd_z+sd_t]) cube([13, 14, 1.8]);
}
module charger_dummy() {
    sd_dummy();
    // USB-C Breakout
    color([0.1,0.1,0.1]) translate([-bo_w/2, bo_y_out, floor_t+bo_z]) cube([bo_w, bo_l, bo_t]);
    color("lightgray") translate([-4.5, bo_y_out-0.6, floor_t+bo_z+bo_t]) cube([9, 7.5, 3.2]);
    color("gold") for (i=[0:5]) translate([-6.35+i*2.54-0.3, bo_y_in-2.5, floor_t+bo_z+bo_t]) cube([0.64,0.64,3]);
    // Lader
    color([0.15,0.3,0.75]) translate([chg_x0, chg_y0, floor_t+chg_z]) cube([chg_l, chg_w, chg_t]);
    color([0.1,0.1,0.1]) translate([chg_x0+12, chg_y0+6, floor_t+chg_z+chg_t]) cube([5,4,1.2]);
    // Power-Platine (Lochraster) mit Buck-Boost-Modul
    color([0.75,0.55,0.25]) translate([pwr_x0, pwr_y0, floor_t+pwr_z]) cube([pwr_l, pwr_w, pwr_t]);
    color([0.1,0.35,0.15]) translate([pwr_x0+2, pwr_y0+2, floor_t+pwr_z+pwr_t]) cube([14, 12, 1.6]);
    color([0.15,0.15,0.15]) translate([pwr_x0+20, pwr_y0+5, floor_t+pwr_z+pwr_t]) cube([4, 6, 2.5]);
}
module hardware_in_base() {
    esp_dummy(); battery_dummy(); imu_dummy(); charger_dummy();
    // Klemmfinger + Bügel
    yc=(esp_y[0]+esp_y[1])/2;
    color("orange") {
        translate([esp_l/2+4.5, yc, floor_t+esp_z+esp_press_usb-0.2]) rotate(180) finger();
        translate([-esp_l/2-7.5, yc, floor_t+esp_z+esp_press_ant-0.2]) finger();
        translate([imu_x0+imu_w/2, imu_y0-6, floor_t+imu_z+imu_t-0.2]) rotate(90) finger();
        translate([bo_post_x, bo_y_in-3.5, floor_t+bo_z+bo_t-0.2]) rotate(180) finger(5);
        translate([chg_x0+chg_l/2, chg_y0-4.5, floor_t+chg_z+chg_t-0.2]) rotate(90) finger(5);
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
}

// =====================================================================
// ---- Einzelteile in Einbaulage (für das Produkt-Rendering) ----
module usb_receptacle() {
    yf = bo_y_out - 0.6;
    translate([0, yf, usb_zc]) rotate([-90,0,0]) {
        difference() {
            hull() for (s=[-1,1]) translate([s*(8.9-3.2)/2,0,0]) cylinder(d=3.2, h=7);
            translate([0,0,-1]) hull() for (s=[-1,1]) translate([s*(8.3-2.6)/2,0,0]) cylinder(d=2.6, h=9);
        }
    }
}
module usb_tongue() { translate([-3.3, bo_y_out-0.6+0.8, usb_zc-0.35]) cube([6.6, 6, 0.7]); }

if (part == "lid_asm") {
    translate([0,0,base_h]) lid();
} else if (part == "feet_asm") {
    for (i=[0:3]) rotate(45+i*90) translate([outer_d/2-18,0,-3]) cylinder(d=10.2, h=4);
} else if (part == "usb_metal") {
    usb_receptacle();
} else if (part == "usb_tongue") {
    usb_tongue();
} else if (part == "led_glow0" || part == "led_glow1" || part == "led_glow2") {
    i = part == "led_glow0" ? 0 : (part == "led_glow1" ? 1 : 2);
    translate([led_xs[i],0,base_h+lid_t-1.25]) cylinder(d=led_light_d+1.6, h=0.3);
} else if (part == "lid") {
    translate([0,0,lid_t]) rotate([180,0,0]) lid();
} else if (part == "base") {
    base();
} else if (part == "parts") {
    parts();
} else if (part == "tpu") {
    tpu();
} else if (part == "lid_view") {
    rotate([180,0,0]) { color([0.95,0.95,0.95]) lid(); hardware_in_lid(); }
} else if (part == "layout") {
    color([0.85,0.85,0.85]) base();
    hardware_in_base();
} else if (part == "cutaway") {
    color([0.85,0.85,0.85]) base();
    hardware_in_base();
    translate([0,0,base_h + explode]) {
        hardware_in_lid();
        color([0.9,0.92,0.95,0.30]) lid();
    }
} else {
    color([0.85,0.85,0.85]) base();
    hardware_in_base();
    translate([0,0,base_h + explode]) {
        color([0.95,0.95,0.95]) lid();
        hardware_in_lid();
    }
}
