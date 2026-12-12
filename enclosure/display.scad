include <common.scad>

part = "all";
tilt = 10;

pcb_w = 60.5;
pcb_h = 37.0;
pcb_t = 1.6;
glass_h = 29.5;
glass_t = 2.2;
glass_dy = 0;
window_w = 56;
window_h = 28.5;
window_dx = 0;
window_dy = 0;
back_space = 5;

front_t = 1.6;
cover_t = 2;
rim = 1.2;

usb_w = 12.5;
usb_h = 7;
stop_x = 18;
stop_len = 12;

side_gap = 0.2;
ear_t = 3.2;
ear_r = 3.5;
ear_clear = 0.4;
pivot_in = 3;
base_t = 2.5;
rest_gap = 1.2;
max_tilt = 25;

tongue_t = 1.2;
tongue_l = 1.0;

cav_w = pcb_w + 2 * gap;
cav_h = pcb_h + 2 * gap;
body_w = cav_w + 2 * wall;
body_h = front_t + glass_t + pcb_t + back_space;
full_h = body_h + cover_t;
front_y = -cav_h / 2 - wall;
pocket_y0 = -cav_h / 2;
pocket_y1 = cav_h / 2 + 1.2;
snap_r = 0.5;
pivot_y = pocket_y1 + 1.0 + ear_r + ear_clear;
pivot_z = full_h - pivot_in;
back_y = pivot_y + ear_r + ear_clear;
total_d = back_y - front_y;

axis_height = base_t + rest_gap + pivot_in;
ear_x = body_w / 2 - ear_t;
notch_x = ear_x - side_gap;
reach = pivot_y - front_y;
stop_y = pocket_y1 + 1.0 + m3_tap / 2;
stop_reach = pivot_y - stop_y;

module housing() {
    difference() {
        translate([-body_w / 2, front_y, 0]) rounded_box([body_w, total_d, full_h], 3);
        translate([-body_w / 2 + rim, pocket_y0, body_h]) rounded_box([body_w - 2 * rim, pocket_y1 - pocket_y0, cover_t + 1], 2);
        translate([-(cav_w - 8) / 2, pocket_y0 - tongue_l - 0.2, body_h - tongue_t - 0.3]) cube([cav_w - 8, tongue_l + 1.2, tongue_t + 0.31]);
        translate([-window_w / 2 + window_dx, -window_h / 2 + window_dy, -1])
            cube([window_w, window_h, front_t + 2]);
        translate([-cav_w / 2, -(glass_h + 1) / 2 + glass_dy, front_t])
            cube([cav_w, glass_h + 1, glass_t + 0.01]);
        translate([-cav_w / 2, -cav_h / 2, front_t + glass_t])
            cube([cav_w, cav_h, body_h]);
        translate([0, pocket_y1, body_h + cover_t / 2]) rotate([0, 90, 0]) cylinder(r = snap_r + 0.15, h = cav_w - 8, center = true, $fn = 16);
        translate([0, cav_h / 2 - 1, body_h - usb_h / 2 - 0.5]) rotate([-90, 0, 0]) hull()
            for (x = [-1, 1]) translate([x * (usb_w - usb_h) / 2, 0, 0]) cylinder(d = usb_h, h = back_y - cav_h / 2 + 2);
        for (s = [-1, 1]) {
            translate([s < 0 ? -body_w / 2 - 1 : notch_x, pivot_y, pivot_z]) rotate([180, 0, 0]) hull()
                for (a = [0, max_tilt + 3]) rotate([-a, 0, 0]) {
                    rotate([0, 90, 0]) cylinder(r = ear_r + ear_clear, h = body_w / 2 - notch_x + 1);
                    translate([0, -ear_r - ear_clear, -20]) cube([body_w / 2 - notch_x + 1, 2 * (ear_r + ear_clear), 20]);
                }
            translate([s * (notch_x + 0.01), pivot_y, pivot_z]) rotate([0, -s * 90, 0]) cylinder(d = m3_tap, h = 8);
        }
        translate([stop_x, stop_y, -1]) cylinder(d = m3_tap, h = full_h + 2);
    }
}

module cover() {
    w = body_w - 2 * rim - 0.4;
    y0 = pocket_y0 + 0.2;
    d = pocket_y1 - pocket_y0 - 0.4;
    translate([-w / 2, y0, 0]) rounded_box([w, d, cover_t], 2);
    translate([-(cav_w - 9) / 2, y0 - tongue_l, cover_t]) cube([cav_w - 9, tongue_l + 2, tongue_t]);
    for (sx = [-1, 1], sy = [-1, 1])
        translate([sx * (pcb_w / 2 - 3), sy * (pcb_h / 2 - 3), cover_t])
            cylinder(d = 3, h = back_space);
    translate([0, y0 + d, cover_t / 2]) rotate([0, 90, 0]) cylinder(r = snap_r, h = cav_w - 10, center = true, $fn = 16);
}

module ear() {
    rotate([90, 0, 90]) linear_extrude(ear_t) hull() {
        translate([0, axis_height]) circle(r = ear_r);
        translate([-ear_r, 0]) square([2 * ear_r, base_t]);
    }
}

module base() {
    w = body_w;
    difference() {
        union() {
            translate([-w / 2, -(back_y - pivot_y), 0]) rounded_box([w, total_d, base_t], 3);
            for (s = [-1, 1]) translate([s < 0 ? -ear_x - ear_t : ear_x, 0, 0]) ear();
        }
        for (s = [-1, 1])
            translate([s * (ear_x + ear_t), 0, axis_height]) rotate([0, -s * 90, 0]) {
                translate([0, 0, -1]) cylinder(d = m3_clear, h = ear_t + 2);
                translate([0, 0, -0.01]) cylinder(d1 = 6.4, d2 = 0, h = 3.2);
            }
        for (x = [-1, 1])
            translate([x * 18, reach / 2, -1]) {
                cylinder(d = 3.6, h = base_t + 2);
                translate([0, 0, base_t - 0.2]) cylinder(d1 = 3.6, d2 = 7, h = 1.21);
            }
    }
}

module assembly() {
    tip_z = pivot_z + (axis_height - base_t + stop_reach * sin(tilt)) / cos(tilt);
    color("dimgray") base();
    for (s = [-1, 1])
        color("silver") translate([s * (ear_x + ear_t), 0, axis_height]) rotate([0, -s * 90, 0]) cylinder(d = 3, h = 10);
    translate([0, 0, axis_height]) rotate([tilt, 0, 0]) rotate([180, 0, 0])
        translate([0, -pivot_y, -pivot_z]) {
            color("steelblue") housing();
            color("lightsteelblue") translate([0, 0, full_h]) mirror([0, 0, 1]) cover();
            color("silver") translate([stop_x, stop_y, tip_z - stop_len]) cylinder(d = 3, h = stop_len);
        }
}

if (part == "housing") housing();
else if (part == "cover") cover();
else if (part == "base") base();
else if (part == "all") assembly();
