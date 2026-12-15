// =====================================================================
//  Mikrofon-Array Puck v2
//  3x INMP441 (100/120/140°) · ESP32-S3-DevKitC-1 · 2x18650 + BMS
//  BMI160 · WS2812 · Lademodul (einziger USB-C nach außen)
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
outer_d  = 130;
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

// ---------------- WS2812 (rund 10 mm) ----------------
led_pcb_d   = 10.0;
led_pcb_t   = 1.0;      // >>> MESSEN <<<
led_plat_d  = 26;
led_plat_h  = 4;
led_light_d = 5;
led_finger_x = 10;

// ---------------- Akkuhalter 2x18650 + BMS ----------------
batt_l = 80;            // >>> MESSEN <<< (inkl. BMS)
batt_w = 41;            // >>> MESSEN <<<
batt_h = 22;            // >>> MESSEN <<< Oberkante Zellen/Box
batt_y0 = 5;            // Unterkante in y
batt_strap_x = [-15, 15];
batt_post_d = 9;

// ---------------- ESP32-S3-DevKitC-1 ----------------
esp_l = 68.6;           // >>> MESSEN <<< (Nachbauten ~63–69 mm)
esp_w = 25.5;
esp_t = 1.6;
esp_z = 13;             // Platinen-Unterseite über Boden (Stiftleisten hängen frei)
esp_y = [-30.5, -30.5 + 25.5];
esp_press_usb = esp_t + 3.2;   // Klemmfinger drückt auf USB-C-Buchsen (+x Seite)
esp_press_ant = esp_t + 0.8;   // ... und auf den Antennenteil des Moduls (−x Seite)

// ---------------- BMI160 ----------------
imu_w = 13;  imu_l = 18;  imu_t = 1.6;   // >>> MESSEN <<<
imu_x0 = 43.5; imu_y0 = -12;               // Ecke unten links
imu_z  = 4;

// ---------------- Lademodul (z.B. TP4056 USB-C) ----------------
chg_w = 17.5; chg_l = 28; chg_t = 1.6;   // >>> MESSEN <<<
chg_z = 3;
chg_y_out = -sqrt(inner_r*inner_r - (chg_w/2)*(chg_w/2)) + 0.3;  // Außenende an der Wand
chg_y_in  = chg_y_out + chg_l;
usb_cut_w = 10.2; usb_cut_h = 4.4;
usb_zc    = floor_t + chg_z + chg_t + 1.6;
usb_recess_w = 13.5; usb_recess_h = 7.5; usb_recess_d = 1.5;

finger_w = 7; finger_t = 2; finger_len = 9;
chg_post_x = chg_w/2 + 6;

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
    translate([0,0,-led_plat_h-0.01]) cylinder(d=led_pcb_d+0.6, h=led_plat_h-2.4+0.01);  // Platine + Bauteile
    translate([0,0,-2.41]) cylinder(d=7.6, h=0.82);                                       // LED-Gehäuse 5x5
    translate([0,0,-1.61]) cylinder(d=led_light_d, h=lid_t+2);                            // Lichtkanal
    translate([0,0,lid_t-1.2]) cylinder(d1=led_light_d, d2=led_light_d+3, h=1.21);
    for (s=[-1,1]) translate([s*led_finger_x, 0, -led_plat_h-1]) cylinder(d=m2_pilot, h=led_plat_h+lid_t);
}
module lid() {
    difference() {
        union() {
            chamfered_disc(outer_d, lid_t, ct=chamfer);
            for (a=mic_angles) polar(a, mic_radius) mic_mount_pos();
            translate([0,0,-led_plat_h]) cylinder(d=led_plat_d, h=led_plat_h+0.01);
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
// Lademodul: Auflageschienen, Seitenführungen, Anschlag innen, Klemmfinger
module charger_mount() {
    yo=chg_y_out; yi=chg_y_in;
    for (s=[-1,1]) translate([s*(chg_w/2-1.5)-1, yo, 0]) cube([2, chg_l, chg_z]);
    for (s=[-1,1]) translate([s>0 ? chg_w/2+0.3 : -chg_w/2-0.3-1.6, yo-1, 0]) cube([1.6, chg_l-10, chg_z+chg_t+1]);
    translate([-6, yi+0.2, 0]) cube([12, 1.8, chg_z+chg_t+0.6]);
    translate([chg_post_x, yi-5, 0]) post(7, chg_z+chg_t-0.2, m2_pilot, 6);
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
    translate([30-2, 22, 0]) rotate(90) finger(5);                       // Lader
    for (i=[0:1]) translate([40 + i*10 - 2, 22, 0]) rotate(90) finger(3); // WS2812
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
module charger_dummy() {
    color([0.15,0.3,0.75]) translate([-chg_w/2, chg_y_out, floor_t+chg_z]) cube([chg_w, chg_l, chg_t]);
    color("lightgray") translate([-4.5, chg_y_out-0.6, floor_t+chg_z+chg_t]) cube([9, 7.5, 3.2]);
    color([0.1,0.1,0.1]) translate([-2.5, chg_y_out+12, floor_t+chg_z+chg_t]) cube([5,4,1.2]);
}
module hardware_in_base() {
    esp_dummy(); battery_dummy(); imu_dummy(); charger_dummy();
    // Klemmfinger + Bügel
    yc=(esp_y[0]+esp_y[1])/2;
    color("orange") {
        translate([esp_l/2+4.5, yc, floor_t+esp_z+esp_press_usb-0.2]) rotate(180) finger();
        translate([-esp_l/2-7.5, yc, floor_t+esp_z+esp_press_ant-0.2]) finger();
        translate([imu_x0+imu_w/2, imu_y0-6, floor_t+imu_z+imu_t-0.2]) rotate(90) finger();
        translate([chg_post_x, chg_y_in-5, floor_t+chg_z+chg_t-0.2]) rotate(180) finger(5);
        for (x=batt_strap_x) translate([x, batt_y0+batt_w/2, floor_t+batt_h-0.3]) batt_strap();
    }
}
module hardware_in_lid() {   // Deckel-Koordinaten
    for (a=mic_angles) polar(a, mic_radius) {
        inmp441_dummy();
        color("orange") translate([0,0,-collar_h-clamp_t]) mic_clamp();
    }
    ws2812_dummy();
    color([0.25,0.85,1.0]) translate([0,0,lid_t-1.3]) cylinder(d=led_light_d+2, h=0.3);   // "Leuchten" (nur Vorschau)
    color("orange") for (s=[-1,1]) translate([s*led_finger_x, 0, -led_plat_h-finger_t]) rotate(s>0?180:0) finger(3);
}

// =====================================================================
if (part == "lid") {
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
