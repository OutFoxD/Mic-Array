// =====================================================================
//  Mikrofon-Array Gehäuse "Tisch-Puck"  –  3x INMP441 (100/120/140°) + ESP32-S3
//  Parametrisch: Werte unten anpassen, dann in OpenSCAD F6 -> STL
//
//  part = "lid"      Deckel (Druckausrichtung: Oberseite aufs Bett)
//         "base"     Unterteil
//         "tpu"      TPU-Teile: Dichtringe je Mic + Füße (TPU 85A–95A)
//         "assembly" Vorschau zusammengebaut / explodiert
// =====================================================================

part = "assembly";
explode = 25;            // nur für Vorschau

// ---------- Mikrofone -------------------------------------------------
mic_angles  = [0, 100, 220];  // Mic-Winkel -> Abstände 100° / 120° / 140°
                              // symmetrisch wäre [0,120,240] bzw. [0,90,180,270]
mic_radius  = 45;        // Mitte -> Mic [mm]. Sehnen: 68.9 / 77.9 / 84.6 mm
mic_pcb_d   = 14.5;      // Durchmesser INMP441-Platine  >>> NACHMESSEN <<<
mic_pcb_t   = 1.6;       // Platinendicke
mic_clear   = 0.6;       // Spiel um die Platine
port_d      = 2.0;       // Schallloch (>= 1.5 mm)
pocket_t    = 1.0;       // Tasche für den TPU-Dichtring
gasket_t    = 1.2;       // TPU-Dichtring: dicker als Tasche -> wird leicht gepresst
gasket_id   = 3.0;       // Loch im Dichtring (muss das Platinenloch frei lassen)
gasket_od   = 8.0;       // klein halten -> berührt keine Lötstellen am Rand
collar_h    = 3.5;       // Zentrierring unter dem Deckel
collar_w    = 1.2;
slot_w      = 7;         // Kabelschlitze im Zentrierring

// ---------- Gehäuse ---------------------------------------------------
outer_d     = 124;
wall        = 2.5;
lid_t       = 3.0;       // Deckelstärke; am Mic: lid_t - pocket_t = Schallkanal (2 mm)
base_h      = 36;        // Außenhöhe Unterteil
floor_t     = 2.5;
chamfer     = 1.2;

// ---------- Schrauben (M3 Senkkopf, von oben) --------------------------
boss_d        = 8;
screw_r       = outer_d/2 - wall - boss_d/2 + 1.5;   // Lage der Dome (mit Wand verschmolzen)
screw_pilot_d = 2.6;     // 2.6 = M3 selbstschneidend, 4.0 = Einschmelzmutter
screw_depth   = 12;
screw_clear_d = 3.4;
csk_d         = 6.4;

// ---------- Board (ESP32-S3-DevKitC-1)  >>> NACHMESSEN <<< ------------
board_l     = 63;
board_w     = 25.5;
board_t     = 1.6;
board_z     = 13;        // Platinen-Unterseite über Boden (Platz für Stiftleisten + Lötstellen)
usb_w       = 26;        // Ausschnitt deckt beide USB-C-Buchsen ab
usb_h       = 9;

// ---------- Extras ----------------------------------------------------
led_d       = 3.2;       // Aufnahme-LED in der Mitte (0 = keine)
foot_d      = 10.5;      // Mulden für Gummifüße (Klebepuffer)
foot_t      = 1.0;

$fn = 96;
inner_r = outer_d/2 - wall;
n_mics = len(mic_angles);
board_x_end = sqrt(inner_r*inner_r - (board_w/2)*(board_w/2)) - 0.6;  // USB-Ende an der Wand

// =====================================================================
module chamfered_disc(d, h, c_top=0, c_bot=0) {
    hull() {
        translate([0,0,c_bot]) cylinder(d=d, h=h-c_top-c_bot);
        cylinder(d=d-2*c_bot, h=h);
        translate([0,0,h-c_top]) cylinder(d=d, h=0.001);
        translate([0,0,0]) cylinder(d=d-2*c_bot, h=0.001);
        translate([0,0,h-0.001]) cylinder(d=d-2*c_top, h=0.001);
    }
}

// Schrauben jeweils mittig in den Lücken zwischen den Mics
function gap_mid(i) = (mic_angles[i] + (i==n_mics-1 ? mic_angles[0]+360 : mic_angles[i+1])) / 2;
module screw_positions() {
    for (i=[0:n_mics-1]) rotate(gap_mid(i)) translate([screw_r,0,0]) children();
}

module mic_positions() {
    for (a=mic_angles) rotate(a) translate([mic_radius,0,0]) children();
}

// ---------------------------------------------------------------------
// DECKEL  (z=0 = Innenseite, z=lid_t = Oberseite)
// ---------------------------------------------------------------------
module lid() {
    pocket_d = mic_pcb_d + mic_clear;
    difference() {
        union() {
            chamfered_disc(outer_d, lid_t, c_top=chamfer, c_bot=0);
            // Zentrierringe für die Mic-Platinen
            mic_positions()
                translate([0,0,-collar_h])
                    difference() {
                        cylinder(d=pocket_d + 2*collar_w, h=collar_h);
                        translate([0,0,-1]) cylinder(d=pocket_d, h=collar_h+2);
                        // Kabelschlitze (tangential)
                        for (s=[-1,1]) translate([0, s*pocket_d/2, collar_h/2-1])
                            cube([slot_w, 4*collar_w, collar_h+2], center=true);
                    }
        }
        // Mic-Taschen + Schalllöcher
        mic_positions() {
            translate([0,0,-0.01]) cylinder(d=pocket_d, h=pocket_t+0.01);
            translate([0,0,-1]) cylinder(d=port_d, h=lid_t+2);
            // leichte Fase außen gegen Grat
            translate([0,0,lid_t-0.5]) cylinder(d1=port_d, d2=port_d+1, h=0.51);
        }
        // Schraubenlöcher mit Senkung
        screw_positions() {
            translate([0,0,-1]) cylinder(d=screw_clear_d, h=lid_t+2);
            translate([0,0,lid_t-(csk_d-screw_clear_d)/2]) cylinder(d1=screw_clear_d, d2=csk_d, h=(csk_d-screw_clear_d)/2+0.01);
        }
        // LED
        if (led_d > 0) translate([0,0,-1]) cylinder(d=led_d, h=lid_t+2);
        // 0°-Markierung (zeigt Richtung Mic 1 / USB-Kabel)
        translate([outer_d/2-chamfer-6, 0, lid_t-0.6])
            linear_extrude(1) polygon([[4,0],[-1,2.5],[-1,-2.5]]);
        // Mic-Nummern
        mic_positions_numbered();
    }
}

module mic_positions_numbered() {
    for (i=[0:n_mics-1]) rotate(mic_angles[i]) translate([mic_radius-15,0,lid_t-0.6])
        rotate(-mic_angles[i]) linear_extrude(1)
            text(str(i+1), size=5, halign="center", valign="center", font="Liberation Sans:style=Bold");
}

// ---------------------------------------------------------------------
// UNTERTEIL
// ---------------------------------------------------------------------
module base() {
    usb_zc = floor_t + board_z + board_t + 1.6;
    difference() {
        union() {
            difference() {
                chamfered_disc(outer_d, base_h, c_top=0, c_bot=chamfer);
                translate([0,0,floor_t]) cylinder(r=inner_r, h=base_h);
            }
            // Schraubdome (verschmelzen mit der Wand)
            screw_positions() cylinder(d=boss_d, h=base_h);
            intersection() {
                cylinder(r=inner_r+0.1, h=base_h);
                board_cradle();
            }
        }
        // Gewinde-/Einschmelzloch
        screw_positions() translate([0,0,base_h-screw_depth]) cylinder(d=screw_pilot_d, h=screw_depth+1);
        // USB-Ausschnitt
        translate([inner_r-2, 0, usb_zc])
            rotate([0,90,0]) hull() for (s=[-1,1])
                translate([0, s*(usb_w-usb_h)/2, 0]) cylinder(d=usb_h, h=wall+4);
        // Gummifuß-Mulden
        for (i=[0:3]) rotate(45+i*90) translate([outer_d/2-18,0,-0.01]) cylinder(d=foot_d, h=foot_t);
    }
}

// Auflage an den beiden Schmalseiten + Eckposten (Stiftleisten hängen frei nach unten)
module board_cradle() {
    x0 = board_x_end - board_l;
    x1 = board_x_end;
    post_h = floor_t + board_z + board_t + 2;
    // Auflageblöcke (nur in der Mitte, weg von den Stiftleisten)
    for (x=[x0, x1-3]) translate([x, -5, 0]) cube([3, 10, floor_t + board_z]);
    // Eckposten zur seitlichen Führung (am USB-Ende stoppt die Wand)
    g = 0.3; b = 1.8;   // Spiel, Postenstärke
    for (sx=[-1,1], sy=[-1,1]) {
        cx = sx<0 ? x0 : x1;
        cy = sy*board_w/2;
        // entlang der Längskante
        translate([min(cx - sx*6, cx + sx*(g+b)), min(cy + sy*g, cy + sy*(g+b)), 0])
            cube([6+g+b, b, post_h]);
        // entlang der Schmalseite (nur Antennen-Ende)
        if (sx<0)
            translate([cx - g - b, min(cy - sy*4, cy + sy*(g+b)), 0])
                cube([b, 4+g+b, post_h]);
    }
}

// Dummy-Platine für die Vorschau
module board_dummy() {
    color("seagreen") translate([board_x_end-board_l, -board_w/2, floor_t+board_z]) cube([board_l, board_w, board_t]);
    color("silver") translate([board_x_end-18, -board_w/2+2, floor_t+board_z+board_t]) cube([18, 21, 3.2]);
}
module mic_dummies() {
    color("black") mic_positions()
        translate([0,0,-pocket_t-mic_pcb_t]) cylinder(d=mic_pcb_d, h=mic_pcb_t);
    color("orange") mic_positions()
        translate([0,0,-0.0]) cylinder(d=mic_pcb_d-0.5, h=pocket_t-0.01);
}

// =====================================================================
module tpu_parts() {
    // Dichtringe
    for (i=[0:n_mics-1]) translate([i*12, 0, 0])
        difference() { cylinder(d=gasket_od, h=gasket_t); translate([0,0,-1]) cylinder(d=gasket_id, h=gasket_t+2); }
    // Füße (passen in die Mulden im Boden)
    for (i=[0:3]) translate([i*14, 16, 0]) cylinder(d=foot_d-0.3, h=foot_t+3);
}

if (part == "tpu") {
    tpu_parts();
} else if (part == "lid") {
    // Druckausrichtung: Oberseite nach unten
    translate([0,0,lid_t]) rotate([180,0,0]) lid();
} else if (part == "base") {
    base();
} else if (part == "section") {
    // Schnitt durch Mic 1 (Vorschau)
    difference() {
        union() {
            color("lightgray") base();
            board_dummy();
            translate([0,0,base_h]) { color("whitesmoke") lid(); mic_dummies(); }
        }
        translate([-100,0,-10]) cube([200,100,100]);
    }
} else {
    color("lightgray") base();
    board_dummy();
    translate([0,0,base_h + explode]) {
        color("whitesmoke") lid();
        mic_dummies();
    }
}
