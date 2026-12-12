include <common.scad>

part = "all";
base_angle = 12;
tilt = base_angle;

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

screw_len = 16;
trim = 2;
usb_w = 12.5;
usb_h = 7;
usb_x = 0;

bead_d = 4;
neck_t = 1.2;
hinge_gap = 0.3;
base_t = 2.5;
rest_gap = 1.5;

tongue_t = 1.2;
tongue_l = 1.0;

cav_w = pcb_w + 2 * gap;
cav_h = pcb_h + 2 * gap;
body_w = cav_w + 2 * wall;
body_h = front_t + glass_t + pcb_t + back_space;
full_h = body_h + cover_t;
pocket_y0 = -cav_h / 2;
pocket_y1 = cav_h / 2 + 1.2;
snap_r = 0.5;
screw_y = pocket_y0 - tongue_l - 1.0 - m3_tap / 2;
front_y = screw_y - m3_tap / 2 - 1.2;
groove_r = (bead_d + hinge_gap) / 2;
groove_z = full_h - groove_r - 0.8;
wedge = asin(neck_t / 2 / (bead_d / 2)) + base_angle + trim + 2;
groove_y = pocket_y1 + 1.4 + groove_r;
back_y = groove_y + groove_r + 1.0;
total_d = back_y - front_y;

axis_height = base_t + rest_gap + (full_h - groove_z);
reach = groove_y - screw_y;
back_overhang = back_y - groove_y;
base_d = back_overhang + reach + 4;
housing_drop = full_h - groove_z;
pad_depth = screw_len - full_h - 0.8 * trim - 0.2;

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
        translate([0, screw_y, -1]) cylinder(d = m3_tap, h = full_h + 2);
        translate([0, pocket_y1, body_h + cover_t / 2]) rotate([0, 90, 0]) cylinder(r = snap_r + 0.15, h = cav_w - 8, center = true, $fn = 16);
        translate([usb_x, cav_h / 2 - 1, body_h - usb_h / 2 - 0.5]) rotate([-90, 0, 0]) hull()
            for (x = [-1, 1]) translate([x * (usb_w - usb_h) / 2, 0, 0]) cylinder(d = usb_h, h = back_y - cav_h / 2 + 2);
        translate([-body_w / 2 - 1, groove_y, groove_z]) rotate([0, 90, 0]) {
            cylinder(r = groove_r, h = body_w + 2);
            linear_extrude(body_w + 2)
                polygon([[0, 0], [-10 * cos(wedge), 10 * sin(wedge)], [-10, 0], [-10 * cos(wedge), -10 * sin(wedge)]]);
        }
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

module base() {
    bead_len = body_w - 8;
    cut = [usb_x - usb_w / 2 - 2, usb_x + usb_w / 2 + 2];
    difference() {
        translate([-body_w / 2, -back_overhang, 0]) rounded_box([body_w, base_d, base_t], 3);
        for (x = [-1, 1])
            translate([x * 18, base_d / 2 - back_overhang, -1]) {
                cylinder(d = 3.6, h = base_t + 2);
                translate([0, 0, base_t - 0.2]) cylinder(d1 = 3.6, d2 = 7, h = 1.21);
            }
    }
    difference() {
        intersection() {
            translate([0, 0, axis_height]) rotate([base_angle, 0, 0])
                translate([-4, reach - 4, -housing_drop - pad_depth - 40]) cube([8, 8, 40]);
            translate([-4, 0, 0]) cube([8, base_d - back_overhang - 0.5, 40]);
        }
        translate([0, 0, axis_height]) rotate([base_angle, 0, 0]) hull()
            for (y = [-2, 2]) translate([0, reach + y, -housing_drop - pad_depth + 0.9]) sphere(d = 3);
    }
    for (seg = [[-bead_len / 2, cut[0]], [cut[1], bead_len / 2]])
        translate([seg[0], 0, 0]) {
            translate([0, -neck_t / 2, 0]) cube([seg[1] - seg[0], neck_t, axis_height]);
            translate([0, 0, axis_height]) rotate([0, 90, 0]) cylinder(d = bead_d, h = seg[1] - seg[0]);
        }
}

module assembly() {
    tip_z = groove_z + (housing_drop + pad_depth + reach * sin(tilt - base_angle)) / cos(tilt - base_angle);
    color("dimgray") base();
    translate([0, 0, axis_height]) rotate([tilt, 0, 0]) rotate([180, 0, 0])
        translate([0, -groove_y, -groove_z]) {
            color("steelblue") housing();
            color("lightsteelblue") translate([0, 0, full_h]) mirror([0, 0, 1]) cover();
            color("silver") translate([0, screw_y, tip_z - screw_len]) cylinder(d = 3, h = screw_len);
        }
}

if (part == "housing") housing();
else if (part == "cover") cover();
else if (part == "base") base();
else if (part == "all") assembly();
