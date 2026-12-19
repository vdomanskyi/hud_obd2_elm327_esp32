include <common.scad>

part = "all";
layer = "pcb";
mode = "car";

pb_l = 89;
pb_w = 54;
pb_t = 1.6;
pb_under = 8;
pb_row1 = (pb_l - 29 * 2.54) / 2;

esp_l = 51.5;
esp_w = 28.3;
esp_t = 1.6;
esp_row1 = 8;
esp_lift = 11;
esp_over = 7.8;

lm_l = 43;
lm_w = 21;
lm_t = 1.6;
lm_lift = 2;

cap_d = 13;
cap_l = 26;

gx_d = 16.2;
gx_nut = 22;
gx_depth = 20;

usbc_sock = [9.4, 3.6];
usbc_plug = [12.5, 7];
usbc_recess = 1.4;
usbc_depth = 16;
usbc_y = 16;
usbc_z = 13;

mu_hole = [12, 8.5];
mu_plug = [11, 8];

bay_l = 13;
sh_t = 2;
sh_x = -11.4;
sh_len = 24;
sh_travel = 24;
sh_clear = 0.25;
sh_groove = 1.2;
rib_x = -13;
rib_t = 4.6;
rib_h = 13.5;

col_gap = 2;
floor_t = 2;
lid_t = 2;
boss_d = 8;
ear_l = 12;

col_a = pb_w + 2 * gap;
col_b = lm_w + 2 * gap;
esp_x0 = wall + gap + 1;
pb_x0 = max(wall + gap, esp_x0 + esp_row1 - pb_row1);
prot_x0 = wall + gx_depth + 1;
cap_x0 = prot_x0 + 12;
lm_x0 = cap_x0 + cap_l + 3;
in_l = max(pb_x0 + pb_l + usbc_depth, lm_x0 + lm_l + 1) - wall;
in_w = col_a + col_gap + col_b;
in_h = pb_under + pb_t + esp_lift + esp_t + esp_over;
out_l = in_l + 2 * wall;
out_w = in_w + 2 * wall;
out_h = floor_t + in_h;

a_c = wall + col_a / 2;
b_c = wall + col_a + col_gap + col_b / 2;
pb_z = floor_t + pb_under;
esp_z = pb_z + pb_t + esp_lift;
esp_y = a_c - 1.27;
cap_z = floor_t + cap_d / 2 + 0.5;
gx_z = floor_t + gx_nut / 2 + 0.3;
gx_y = b_c;
mu_z = esp_z + esp_t + 1.5;

sh_y0 = esp_y - mu_hole[0] / 2 - 0.5;
sh_z0 = rib_h - sh_groove;
sh_h = out_h + sh_groove - sh_z0;

boss_pos = [
    for (x = [10, out_l - 10], y = [-boss_d / 2 + 1, out_w + boss_d / 2 - 1]) [x, y]
];
pb_corners = [for (x = [pb_x0, pb_x0 + pb_l - 4], y = [a_c - pb_w / 2, a_c + pb_w / 2 - 4]) [x, y]];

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
            translate([-bay_l, 0, 0]) rounded_box([out_l + bay_l, out_w, out_h], 3);
            for (p = boss_pos) translate([p[0], p[1], 0]) cylinder(d = boss_d, h = out_h);
            translate([out_l - 1, out_w / 2 - 9, 0]) cube([ear_l + 1, 18, 3]);
        }
        translate([wall, wall, floor_t]) cube([in_l, in_w, in_h + 1]);
        translate([-bay_l - 1, wall, floor_t]) cube([bay_l + 1, in_w, in_h + 1]);
        translate([-1, esp_y, mu_z]) rotate([0, 90, 0]) slot(mu_hole, wall + 2);
        translate([-1, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = gx_d, h = wall + 2);
        translate([out_l + 1, usbc_y, usbc_z]) rotate([0, -90, 0]) {
            slot(usbc_sock, wall + 2);
            slot(usbc_plug, usbc_recess + 1);
        }
        for (i = [0 : 5])
            translate([22 + i * 9, -1, floor_t + 8]) cube([3, out_w + 2, 8]);
        for (p = boss_pos) translate([p[0], p[1], floor_t]) cylinder(d = m3_tap, h = out_h);
        translate([-4.2, out_w / 2, -1]) cylinder(d = m3_clear, h = 5);
        translate([out_l + ear_l / 2, out_w / 2, -1]) cylinder(d = 4.4, h = 5);
    }
    difference() {
        translate([rib_x, wall - 1, 0]) cube([rib_t, gx_y - 10 - wall + 1, rib_h]);
        translate([sh_x - sh_clear, sh_y0 - sh_clear, rib_h - sh_groove]) cube([sh_t + 2 * sh_clear, out_w, 3]);
    }
    for (p = pb_corners) translate([p[0], p[1], floor_t - 0.1]) cube([4, 4, pb_under + 0.1]);
    for (x = [pb_x0 + 30, pb_x0 + pb_l - 12])
        translate([x, a_c + pb_w / 2 + gap, floor_t - 0.1]) cube([8, 1.6, pb_under + pb_t + 1.6]);
    for (y = [a_c - pb_w / 2 + 2, a_c + pb_w / 2 - 10])
        translate([pb_x0 + pb_l + gap, y, floor_t - 0.1]) cube([1.6, 8, pb_under + pb_t + 1.6]);
    translate([lm_x0, b_c, floor_t]) cradle([lm_l, lm_w], lm_lift);
    saddle();
}

module lid() {
    difference() {
        union() {
            outline(lid_t);
            translate([-bay_l, 0, 0]) rounded_box([bay_l + 6, out_w, lid_t], 3);
            translate([wall + gap, wall + gap, lid_t]) difference() {
                cube([in_l - 2 * gap, in_w - 2 * gap, 3]);
                translate([1.6, 1.6, -1]) cube([in_l - 2 * gap - 3.2, in_w - 2 * gap - 3.2, 5]);
            }
            for (p = pb_corners)
                translate([p[0] + (p[0] > pb_x0 ? 1 : 0), out_w - p[1] - (p[1] > a_c ? 4 : 3), lid_t - 0.1])
                    cube([3, 3, in_h - pb_under - pb_t - 0.2 + 0.1]);
        }
        for (p = boss_pos) translate([p[0], p[1], -1]) cylinder(d = m3_clear, h = lid_t + 2);
        translate([wall, out_w - gx_y - gx_nut / 2 - 1, lid_t]) cube([4, gx_nut + 2, 4]);
        translate([wall, out_w - esp_y - 8, lid_t]) cube([4, 16, 4]);
        translate([sh_x - sh_clear, out_w - (sh_y0 + sh_len + sh_travel + sh_clear), lid_t - sh_groove])
            cube([sh_t + 2 * sh_clear, sh_len + sh_travel + 2 * sh_clear, sh_groove + 1]);
        for (i = [0 : 5])
            translate([esp_x0 + 8 + i * 7, out_w - esp_y - 8, -1]) cube([2.5, 16, lid_t + 2]);
        for (i = [0 : 4])
            translate([lm_x0 + 6 + i * 7, out_w - b_c - 6, -1]) cube([2.5, 12, lid_t + 2]);
    }
}

module shutter() {
    translate([0, sh_y0, sh_z0]) {
        cube([sh_t, sh_len, sh_h - 0.3]);
        for (y = [sh_len / 2 - 4, sh_len / 2 + 3]) translate([-0.8, y, 2]) cube([0.81, 1, sh_h - 4.5]);
    }
}

module board_mock(layer) {
    y0 = a_c - pb_w / 2;
    ey = esp_y - esp_w / 2;
    top = pb_z + pb_t;
    r1 = pb_x0 + pb_row1;
    function row(n) = r1 + (n - 1) * 2.54;
    if (layer == "board") translate([pb_x0, y0, pb_z]) cube([pb_l, pb_w, pb_t]);
    if (layer == "pcb") translate([esp_x0, ey, esp_z]) cube([esp_l, esp_w, esp_t]);
    if (layer == "metal") {
        translate([esp_x0 + esp_l - 19, esp_y - 8, esp_z + esp_t]) cube([17, 16, 3]);
        translate([esp_x0 - 1, esp_y - 4, esp_z + esp_t]) cube([6, 8, 3]);
    }
    if (layer == "dark") {
        translate([esp_x0 + esp_l - 25.5, esp_y - 9, esp_z + esp_t]) cube([25.5, 18, 0.8]);
        for (d = [-1, 1])
            translate([row(1) - 1.27, esp_y + d * 12.7 - 1.25, top]) cube([15 * 2.54, 2.5, esp_lift]);
        for (n = [22, 26]) translate([row(n) - 1.1, a_c - 3.3, top]) cube([4.7, 6.6, 4]);
        translate([row(29) - 1.3, a_c - 18.5, top]) cube([2.6, 5, 2.6]);
    }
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
        translate([out_l - usbc_recess, usbc_y, usbc_z]) rotate([0, -90, 0]) slot([8.9, 3.2], 7.3);
        translate([wall, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = 15, h = 15);
        translate([wall + 0.5, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = gx_nut, h = 2.5, $fn = 6);
        translate([0, gx_y, gx_z]) rotate([0, -90, 0]) { cylinder(d = 19, h = 2); cylinder(d = 15.8, h = 9); }
    }
    if (layer == "fuse") translate([prot_x0 + 10.5, b_c - 3.5, floor_t + 2]) cube([2.2, 7, 7.5]);
    if (layer == "cable") {
        translate([out_l - usbc_recess + 0.2, usbc_y, usbc_z]) rotate([0, 90, 0]) slot([usbc_plug[0] - 0.5, usbc_plug[1] - 0.5], 25);
        if (mode == "car") translate([-34, gx_y, gx_z]) rotate([0, 90, 0]) cylinder(d = 19, h = 25);
        if (mode == "flash") translate([-40, esp_y, mu_z]) rotate([0, 90, 0]) slot([mu_plug[0] - 0.5, mu_plug[1] - 1], 40.2);
    }
}

module parts(layer) {
    board_mock(layer);
    power_mock(layer);
}

module assembly() {
    color("dimgray") box();
    color("seagreen") parts("pcb");
    color("wheat") parts("board");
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
else if (part == "shutter") rotate([0, -90, 0]) translate([0, -sh_y0, -sh_z0]) shutter();
