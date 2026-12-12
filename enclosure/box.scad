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
usb_w = 12;
usb_h = 7;

opto_l = 30;
opto_w = 20;
opto_t = 1.6;
opto_under = 4;

cable_d = 6.5;
floor_t = 2;
lid_t = 2;
boss_d = 8;
ear_l = 12;

in_l = gap + esp_l + 4 + opto_l + gap + 2;
in_w = max(esp_w, opto_w) + 2 * gap;
in_h = esp_under + esp_t + esp_over;
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h;

esp_x0 = wall + gap;
esp_z = floor_t + esp_under;
opto_x0 = wall + in_l - gap - 2 - opto_l;

boss_pos = [
    for (x = [10, out_l - 10], y = [-boss_d / 2 + 1, out_w + boss_d / 2 - 1]) [x, y]
];

module outline(h) {
    hull() {
        rounded_box([out_l, out_w, h], 3);
        for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = h);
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
        translate([-1, wall + gap + (esp_w - usb_w) / 2, esp_z + esp_t / 2 - usb_h / 2 + 1.5])
            cube([wall + 2, usb_w, usb_h]);
        for (dy = [-1, 1])
            translate([out_l - wall - 1, out_w / 2 + dy * (cable_d / 2 + 2.5), floor_t + opto_under + opto_t + 6])
                rotate([0, 90, 0]) cylinder(d = cable_d, h = wall + 2);
        for (i = [0 : 3])
            translate([esp_x0 + 14 + i * 9, -1, floor_t + 4]) cube([3, out_w + 2, esp_under - 6]);
        for (p = boss_pos) translate([p[0], p[1], floor_t]) cylinder(d = m3_tap, h = out_h);
        for (x = [-ear_l / 2, out_l + ear_l / 2])
            translate([x, out_w / 2, -1]) cylinder(d = 4.4, h = 5);
    }
    for (x = [esp_x0, esp_x0 + esp_l - esp_seat])
        translate([x, wall, floor_t]) cube([esp_seat, in_w, esp_under]);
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

module cable_mock() {
    for (dy = [-1, 1])
        translate([out_l - wall - 8, out_w / 2 + dy * (cable_d / 2 + 2.5), floor_t + opto_under + opto_t + 6])
            rotate([0, 90, 0]) cylinder(d = cable_d - 0.5, h = 30);
}

module parts(layer) {
    esp_mock(layer);
    opto_mock(layer);
    if (layer == "cable") cable_mock();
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
