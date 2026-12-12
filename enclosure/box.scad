include <common.scad>

part = "all";
layer = "pcb";

esp_l = 55;
esp_w = 28.5;
esp_t = 1.6;
esp_under = 14;
esp_over = 7;
esp_seat = 2.5;
antenna_t = 1;
esp_foot = 3;

opto_l = 30;
opto_w = 20;
opto_t = 1.6;
opto_under = 4;

gx_d = 16.2;
gx_depth = 20;

usbc_bl = 11;
usbc_bw = 15;
usbc_t = 1.6;
usbc_lift = 2;
usbc_sock = [9.4, 3.6];
usbc_plug = [12.5, 7];
usbc_recess = 1.4;

dcdc_l = 22;
dcdc_w = 17;
dcdc_t = 1.6;
floor_t = 2;
lid_t = 2;
boss_d = 8;
ear_l = 12;

in_l = gap + esp_l + 4 + opto_l + 2 + gx_depth;
in_w = max(esp_w, opto_w) + 2 * gap;
in_h = esp_under + esp_t + esp_over;
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h;

esp_x0 = wall + gap;
esp_z = floor_t + esp_under;
opto_x0 = esp_x0 + esp_l + 4;
gx_z = floor_t + in_h / 2 + 1;
usbc_z = floor_t + usbc_lift + usbc_t + usbc_sock[1] / 2;
dcdc_x0 = wall + usbc_bl + 3;

boss_pos = [
    for (x = [10, out_l - 10], y = [-boss_d / 2 + 1, out_w + boss_d / 2 - 1]) [x, y]
];

module outline(h) {
    hull() {
        rounded_box([out_l, out_w, h], 3);
        for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = h);
    }
}

module slot(s, h) {
    hull() for (d = [-1, 1]) translate([0, d * (s[0] - s[1]) / 2, 0]) cylinder(d = s[1], h = h);
}

module cradle(s, lift) {
    for (x = [0, s[0] - 3], d = [-1, 1])
        translate([x, d < 0 ? -s[1] / 2 - 1.2 : s[1] / 2 - 1.8, 0]) difference() {
            cube([3, 3, lift + 2]);
            translate([-1, d < 0 ? 1.2 : 0, lift]) cube([5, 1.8 + gap / 2, 3]);
        }
}

module box() {
    difference() {
        union() {
            rounded_box([out_l, out_w, out_h], 3);
            for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = out_h);
            for (x = [-ear_l, out_l - 1])
                translate([x, out_w / 2 - 9, 0]) cube([ear_l + 1, 18, 3]);
        }
        translate([wall, wall, floor_t]) cube([in_l, in_w, in_h + 1]);
        translate([-1, out_w / 2, usbc_z]) rotate([0, 90, 0]) {
            slot(usbc_sock, wall + 2);
            slot(usbc_plug, usbc_recess + 1);
        }
        translate([out_l - wall - 1, out_w / 2, gx_z]) rotate([0, 90, 0]) cylinder(d = gx_d, h = wall + 2);
        for (i = [0 : 3])
            translate([esp_x0 + 14 + i * 9, -1, floor_t + 4]) cube([3, out_w + 2, esp_under - 6]);
        for (p = boss_pos) translate([p[0], p[1], floor_t]) cylinder(d = m3_tap, h = out_h);
        for (x = [-ear_l / 2, out_l + ear_l / 2])
            translate([x, out_w / 2, -1]) cylinder(d = 4.4, h = 5);
    }
    for (y = [wall, wall + in_w - esp_foot])
        translate([esp_x0, y, floor_t]) cube([esp_seat, esp_foot, esp_under]);
    translate([esp_x0 + esp_l - esp_seat, wall, floor_t]) cube([esp_seat, in_w, esp_under]);
    translate([wall, out_w / 2, floor_t]) cradle([usbc_bl, usbc_bw], usbc_lift);
    translate([dcdc_x0, out_w / 2, floor_t]) cradle([dcdc_l, dcdc_w], 1);
    for (x = [opto_x0 - 1, opto_x0 + opto_l - 3], y = [out_w / 2 - opto_w / 2 - 1, out_w / 2 + opto_w / 2 - 3])
        translate([x, y, floor_t]) cube([4, 4, opto_under]);
}

module lid() {
    difference() {
        union() {
            outline(lid_t);
            translate([wall + gap, wall + gap, lid_t]) difference() {
                cube([in_l - 2 * gap, in_w - 2 * gap, 3]);
                translate([1.6, 1.6, -1]) cube([in_l - 2 * gap - 3.2, in_w - 2 * gap - 3.2, 5]);
            }
            translate([esp_x0 + esp_l - esp_seat, wall + 2, lid_t])
                cube([esp_seat, in_w - 4, esp_over - antenna_t]);
            for (x = [opto_x0 + 1, opto_x0 + opto_l - 3], y = [out_w / 2 - opto_w / 2 + 1, out_w / 2 + opto_w / 2 - 3])
                translate([x, y, lid_t]) cube([2, 2, in_h - opto_under - opto_t]);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = m3_clear, h = lid_t + 2);
        for (i = [0 : 5])
            translate([esp_x0 + 8 + i * 7, out_w / 2 - 8, -1]) cube([2.5, 16, lid_t + 2]);
    }
}

module esp_mock(layer) {
    y0 = wall + gap;
    if (layer == "pcb") translate([esp_x0, y0, esp_z]) cube([esp_l, esp_w, esp_t]);
    if (layer == "metal") {
        translate([esp_x0 + esp_l - 25.5 + 6.5, y0 + (esp_w - 18) / 2, esp_z + esp_t]) cube([17, 18, 3]);
        translate([wall - usbc_recess + 0.2, out_w / 2, usbc_z]) rotate([0, 90, 0]) slot([8.9, 3.2], 7.3);
        translate([out_l - wall - 15, out_w / 2, gx_z]) rotate([0, 90, 0]) cylinder(d = 15, h = 15);
        translate([out_l, out_w / 2, gx_z]) rotate([0, 90, 0]) { cylinder(d = 19, h = 3, $fn = 6); cylinder(d = 15.8, h = 9); }
        translate([esp_x0 - 1, y0 + (esp_w - 8) / 2, esp_z + esp_t]) cube([6, 8, 3]);
        for (y = [y0 + 1.3, y0 + esp_w - 1.3], i = [0 : 18])
            translate([esp_x0 + 4 + i * 2.54, y, esp_z - 8.5]) cube([0.6, 0.6, 8.5], center = false);
    }
    if (layer == "dark") {
        translate([esp_x0 + esp_l - 25.5, y0 + (esp_w - 18) / 2, esp_z + esp_t]) cube([25.5, 18, 0.8]);
        for (y = [y0, y0 + esp_w - 2.5])
            translate([esp_x0 + 3, y, esp_z - 2.5]) cube([19 * 2.54, 2.5, 2.5]);
        for (y = [y0 + 3, y0 + esp_w - 7]) translate([esp_x0 + 6, y, esp_z + esp_t]) cube([3.5, 4, 1.5]);
    }
}

module opto_mock(layer) {
    y0 = out_w / 2 - opto_w / 2;
    z = floor_t + opto_under;
    if (layer == "pcb") translate([opto_x0, y0, z]) cube([opto_l, opto_w, opto_t]);
    if (layer == "dark") {
        for (dy = [3, 11]) translate([opto_x0 + 9, y0 + dy, z + opto_t]) cube([6.5, 4.6, 3.5]);
        translate([opto_x0 + 1, y0 + 4, z + opto_t]) cube([2.5, 12, 8.5]);
    }
    if (layer == "blue") translate([opto_x0 + opto_l - 8.5, y0 + 2, z + opto_t]) cube([7.5, 16, 10]);
    if (layer == "metal")
        for (dy = [3.5, 11.5]) translate([opto_x0 + 18, y0 + dy, z + opto_t + 0.8]) rotate([0, 90, 0]) cylinder(d = 1.8, h = 6);
}

module io_mock(layer) {
    if (layer == "pcb") {
        translate([wall + 0.2, out_w / 2 - usbc_bw / 2, floor_t + usbc_lift]) cube([usbc_bl, usbc_bw, usbc_t]);
        translate([dcdc_x0 + 0.2, out_w / 2 - dcdc_w / 2, floor_t + 1]) cube([dcdc_l - 0.4, dcdc_w, dcdc_t]);
    }
    if (layer == "dark") translate([dcdc_x0 + 9, out_w / 2 - 3.5, floor_t + 1 + dcdc_t]) cube([7, 7, 3.5]);
    if (layer == "blue") translate([dcdc_x0 + 3, out_w / 2 + 3, floor_t + 1 + dcdc_t]) cube([4, 4, 3]);
    if (layer == "cable") {
        translate([-25, out_w / 2, usbc_z]) rotate([0, 90, 0]) slot([usbc_plug[0] - 0.5, usbc_plug[1] - 0.5], 25 + usbc_recess - 0.2);
        translate([out_l + 9, out_w / 2, gx_z]) rotate([0, 90, 0]) cylinder(d = 19, h = 25);
    }
}

module parts(layer) {
    esp_mock(layer);
    opto_mock(layer);
    io_mock(layer);
}

module assembly() {
    color("dimgray") box();
    color("seagreen") parts("pcb");
    color("#222") parts("dark");
    color("silver") parts("metal");
    color("royalblue") parts("blue");
    color("black") parts("cable");
    color("lightgray", 0.4) translate([0, out_w, out_h + lid_t]) rotate([180, 0, 0]) lid();
}

if (part == "box") box();
else if (part == "lid") lid();
else if (part == "all") assembly();
else if (part == "parts") parts(layer);
