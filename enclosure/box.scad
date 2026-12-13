include <common.scad>

part = "all";
layer = "pcb";
mode = "car";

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

lm_l = 43;
lm_w = 21;
lm_t = 1.6;
lm_lift = 2;

cap_d = 13;
cap_l = 26;

gx_d = 16.2;
gx_nut = 22;
gx_depth = 20;

usbc_bl = 11;
usbc_bw = 15;
usbc_t = 1.6;
usbc_lift = 2;
usbc_sock = [9.4, 3.6];
usbc_plug = [12.5, 7];
usbc_recess = 1.4;

mu_hole = [12, 8.5];

sh_t = 2;
sh_gap = 11.4;
sh_travel = 20;
fl_l = 24;
fl_t = 1.6;
lip_w = 1.5;
lip_h = 1.2;
lfl_l = 16;
lfl_t = 2.4;
sh_clear = 0.25;

col_gap = 2;
floor_t = 2;
lid_t = 2;
boss_d = 8;
ear_l = 12;

col_a = esp_w + 2 * gap;
col_b = lm_w + 2 * gap;
prot_x0 = wall + gx_depth + 1;
cap_x0 = prot_x0 + 12;
lm_x0 = cap_x0 + cap_l + 3;
in_l = max(gap + esp_l + 4 + opto_l + 2, lm_x0 + lm_l + 1 - wall);
in_w = col_a + col_gap + col_b;
in_h = esp_under + esp_t + esp_over;
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h;

a_c = wall + col_a / 2;
b_c = wall + col_a + col_gap + col_b / 2;
esp_x0 = wall + gap + 1;
esp_z = floor_t + esp_under;
opto_x0 = esp_x0 + esp_l + 4;
cap_z = floor_t + cap_d / 2 + 0.5;
gx_z = floor_t + gx_nut / 2 + 0.3;
usbc_z = floor_t + usbc_lift + usbc_t + usbc_sock[1] / 2;
mu_z = esp_z + esp_t + 1.5;
gx_y = b_c;

sh_x = -(sh_gap + sh_t);
sh_y0 = a_c - 6.5 - sh_travel - 2;
sh_y1 = gx_y + 12.5;
sh_top = out_h + lid_t - lfl_t + 1;
sh_tab = [28, 4, 0.8];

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

module saddle() {
    for (x = [cap_x0 + 4, cap_x0 + cap_l - 7])
        translate([x, b_c, 0]) difference() {
            translate([0, -cap_d / 2 - 1.5, floor_t]) cube([3, cap_d + 3, cap_d / 2]);
            translate([-1, 0, cap_z]) rotate([0, 90, 0]) cylinder(d = cap_d + 0.4, h = 5);
        }
}

module box() {
    difference() {
        union() {
            rounded_box([out_l, out_w, out_h], 3);
            for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = out_h);
            translate([out_l - 1, out_w / 2 - 9, 0]) cube([ear_l + 1, 18, 3]);
            translate([-fl_l, 0, 0]) cube([fl_l + 1, out_w, fl_t]);
            for (x = [-(sh_gap - sh_clear), sh_x - sh_clear - lip_w])
                translate([x, 0, fl_t]) cube([lip_w, out_w, lip_h]);
        }
        translate([wall, wall, floor_t]) cube([in_l, in_w, in_h + 1]);
        translate([-1, a_c, usbc_z]) rotate([0, 90, 0]) {
            slot(usbc_sock, wall + 2);
            slot(usbc_plug, usbc_recess + 1);
        }
        translate([-1, a_c, mu_z]) rotate([0, 90, 0]) slot(mu_hole, wall + 2);
        translate([-1, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = gx_d, h = wall + 2);
        for (i = [0 : 3])
            translate([esp_x0 + 14 + i * 9, -1, floor_t + 4]) cube([3, out_w + 2, esp_under - 6]);
        for (p = boss_pos) translate([p[0], p[1], floor_t]) cylinder(d = m3_tap, h = out_h);
        for (x = [-fl_l + 4, out_l + ear_l / 2])
            translate([x, out_w / 2, -1]) cylinder(d = 4.4, h = 5);
    }
    for (y = [wall, wall + col_a - esp_foot])
        translate([esp_x0, y, floor_t]) cube([esp_seat, esp_foot, esp_under]);
    translate([esp_x0 + esp_l - esp_seat, wall, floor_t]) cube([esp_seat, col_a, esp_under]);
    translate([wall, a_c, floor_t]) cradle([usbc_bl, usbc_bw], usbc_lift);
    translate([lm_x0, b_c, floor_t]) cradle([lm_l, lm_w], lm_lift);
    saddle();
    for (x = [opto_x0 - 1, opto_x0 + opto_l - 3], y = [a_c - opto_w / 2 - 1, a_c + opto_w / 2 - 3])
        translate([x, y, floor_t]) cube([4, 4, opto_under]);
}

module lid() {
    difference() {
        union() {
            outline(lid_t);
            translate([-lfl_l, 0, 0]) cube([lfl_l + 1, out_w, lid_t]);
            translate([-lfl_l, 0, 0]) cube([lfl_l, out_w, lfl_t]);
            translate([wall + gap, wall + gap, lid_t]) difference() {
                cube([in_l - 2 * gap, in_w - 2 * gap, 3]);
                translate([1.6, 1.6, -1]) cube([in_l - 2 * gap - 3.2, in_w - 2 * gap - 3.2, 5]);
            }
            translate([esp_x0 + esp_l - esp_seat, out_w - wall - col_a + 2, lid_t])
                cube([esp_seat, col_a - 4, esp_over - antenna_t]);
            for (x = [opto_x0 + 1, opto_x0 + opto_l - 3], y = [a_c - opto_w / 2 + 1, a_c + opto_w / 2 - 3])
                translate([x, out_w - y - 2, lid_t]) cube([2, 2, in_h - opto_under - opto_t]);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = m3_clear, h = lid_t + 2);
        translate([wall, out_w - gx_y - gx_nut / 2 - 1, lid_t]) cube([4, gx_nut + 2, 4]);
        translate([sh_x - sh_clear, -1, lfl_t - 1.2]) cube([sh_t + 2 * sh_clear, out_w + 2, 2]);
        translate([sh_x - sh_clear, out_w - (sh_tab[0] + sh_tab[1] + sh_travel + 0.3), lfl_t - 2.2])
            cube([sh_t + 2 * sh_clear, sh_tab[1] + sh_travel + 0.6, 1.01]);
        for (i = [0 : 5])
            translate([esp_x0 + 8 + i * 7, out_w - a_c - 8, -1]) cube([2.5, 16, lid_t + 2]);
        for (i = [0 : 4])
            translate([lm_x0 + 6 + i * 7, out_w - b_c - 6, -1]) cube([2.5, 12, lid_t + 2]);
    }
}

module shutter() {
    difference() {
        union() {
            translate([0, sh_y0, fl_t]) cube([sh_t, sh_y1 - sh_y0, sh_top - fl_t]);
            translate([0, sh_tab[0], sh_top - 0.01]) cube([sh_t, sh_tab[1], sh_tab[2]]);
        }
        translate([-1, a_c - 6.5 - sh_travel, usbc_z - 4]) cube([sh_t + 2, 13 + sh_travel, 8]);
        translate([-1, a_c - 6.5 - sh_travel, mu_z - 4.5]) cube([sh_t + 2, 13, 9]);
        translate([-1, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = 21, h = sh_t + 2);
    }
}

module esp_mock(layer) {
    y0 = wall + gap;
    if (layer == "pcb") translate([esp_x0, y0, esp_z]) cube([esp_l, esp_w, esp_t]);
    if (layer == "metal") {
        translate([esp_x0 + esp_l - 25.5 + 6.5, y0 + (esp_w - 18) / 2, esp_z + esp_t]) cube([17, 18, 3]);
        translate([esp_x0 - 1, y0 + (esp_w - 8) / 2, esp_z + esp_t]) cube([6, 8, 3]);
        for (y = [y0 + 1.3, y0 + esp_w - 1.3], i = [0 : 18])
            translate([esp_x0 + 4 + i * 2.54, y, esp_z - 8.5]) cube([0.6, 0.6, 8.5]);
    }
    if (layer == "dark") {
        translate([esp_x0 + esp_l - 25.5, y0 + (esp_w - 18) / 2, esp_z + esp_t]) cube([25.5, 18, 0.8]);
        for (y = [y0, y0 + esp_w - 2.5])
            translate([esp_x0 + 3, y, esp_z - 2.5]) cube([19 * 2.54, 2.5, 2.5]);
        for (y = [y0 + 3, y0 + esp_w - 7]) translate([esp_x0 + 6, y, esp_z + esp_t]) cube([3.5, 4, 1.5]);
    }
}

module opto_mock(layer) {
    y0 = a_c - opto_w / 2;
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

module power_mock(layer) {
    y0 = b_c - lm_w / 2;
    z = floor_t + lm_lift + lm_t;
    if (layer == "pcb") translate([lm_x0 + 0.2, y0, floor_t + lm_lift]) cube([lm_l - 0.4, lm_w, lm_t]);
    if (layer == "dark") {
        translate([lm_x0 + 14, y0 + 4, z]) cube([12, 12, 7]);
        translate([lm_x0 + 30, y0 + 5, z]) cube([4.5, 10, 4.5]);
        translate([lm_x0 + 6, y0 + 4.5, z]) cylinder(d = 6.3, h = 11);
        translate([lm_x0 + 37, y0 + 15.5, z]) cylinder(d = 8, h = 12);
        translate([cap_x0, b_c, cap_z]) rotate([0, 90, 0]) cylinder(d = cap_d, h = cap_l);
        translate([prot_x0, b_c - 4, floor_t + 4]) rotate([0, 90, 0]) cylinder(d = 5.3, h = 9.5);
        translate([prot_x0, b_c + 4, floor_t + 4]) rotate([0, 90, 0]) cylinder(d = 5.3, h = 9.5);
    }
    if (layer == "blue") translate([lm_x0 + 2, y0 + 12, z]) cube([9.5, 4.5, 10]);
    if (layer == "metal") {
        translate([wall - usbc_recess + 0.2, a_c, usbc_z]) rotate([0, 90, 0]) slot([8.9, 3.2], 7.3);
        translate([wall, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = 15, h = 15);
        translate([wall + 0.5, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = gx_nut, h = 2.5, $fn = 6);
        translate([0, gx_y, gx_z]) rotate([0, -90, 0]) { cylinder(d = 19, h = 2); cylinder(d = 15.8, h = 9); }
    }
    if (layer == "fuse") translate([prot_x0 + 10.5, b_c - 3.5, floor_t + 2]) cube([2.2, 7, 7.5]);
    if (layer == "usbc") translate([wall + 0.2, a_c - usbc_bw / 2, floor_t + usbc_lift]) cube([usbc_bl, usbc_bw, usbc_t]);
    if (layer == "cable") {
        translate([-25, a_c, usbc_z]) rotate([0, 90, 0]) slot([usbc_plug[0] - 0.5, usbc_plug[1] - 0.5], 25 + usbc_recess - 0.2);
        if (mode == "car") translate([-34, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = 19, h = 25);
        if (mode == "flash") translate([-40, a_c, mu_z]) rotate([0, 90, 0]) slot([10.5, 7], 40.2);
    }
}

module parts(layer) {
    esp_mock(layer);
    opto_mock(layer);
    power_mock(layer);
}

module assembly() {
    color("dimgray") box();
    color("seagreen") parts("pcb");
    color("seagreen") parts("usbc");
    color("#222") parts("dark");
    color("silver") parts("metal");
    color("royalblue") parts("blue");
    color("goldenrod") parts("fuse");
    color("black") parts("cable");
    color("lightgray", 0.4) translate([0, out_w, out_h + lid_t]) rotate([180, 0, 0]) lid();
    color("orange") translate([sh_x, mode == "flash" ? sh_travel : 0, 0]) shutter();
}

if (part == "box") box();
else if (part == "lid") lid();
else if (part == "all") assembly();
else if (part == "parts") parts(layer);
else if (part == "shutter") rotate([0, -90, 0]) translate([0, -sh_y0, -fl_t]) shutter();
