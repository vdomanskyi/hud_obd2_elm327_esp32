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
back_space = 11;
header_x = -24;

front_t = 1.6;
post_zone = 5;
cover_t = 2;
rim = 1.2;

strip_l = 8;
rail_l = 10;
screw_len = 20;

bead_d = 6;
neck_t = 1.6;
hinge_gap = 0.4;
base_t = 2.5;
rest_gap = 1.5;

cav_w = pcb_w + 2 * gap;
cav_h = pcb_h + 2 * gap;
body_w = cav_w + 2 * (wall + post_zone);
body_d = cav_h + 2 * wall;
body_h = front_t + glass_t + pcb_t + back_space;
full_h = body_h + cover_t;
total_d = strip_l + body_d + rail_l;

post_x = cav_w / 2 + post_zone / 2 + wall / 2;
post_y = body_d / 2 - 9;

screw_y = -body_d / 2 - strip_l / 2;
groove_r = (bead_d + hinge_gap) / 2;
groove_y = body_d / 2 + rail_l / 2;
groove_z = full_h - groove_r - 0.8;
max_tilt = 20;
wedge = asin(neck_t / 2 / (bead_d / 2)) + max_tilt + 2;

axis_height = base_t + rest_gap + (full_h - groove_z);
reach = groove_y - screw_y;

module housing() {
    difference() {
        union() {
            translate([-body_w / 2, -body_d / 2, 0]) rounded_box([body_w, body_d, body_h], 3);
            translate([-body_w / 2, -body_d / 2 - strip_l, 0]) rounded_box([body_w, total_d, full_h], 3);
        }
        translate([-body_w / 2 + rim, -body_d / 2, body_h]) rounded_box([body_w - 2 * rim, body_d, cover_t + 1], 2);
        translate([-window_w / 2 + window_dx, -window_h / 2 + window_dy, -1])
            cube([window_w, window_h, front_t + 2]);
        translate([-cav_w / 2, -(glass_h + 1) / 2 + glass_dy, front_t])
            cube([cav_w, glass_h + 1, glass_t + 0.01]);
        translate([-cav_w / 2, -cav_h / 2, front_t + glass_t])
            cube([cav_w, cav_h, body_h]);
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * post_x, sy * post_y, front_t + 2]) cylinder(d = m3_tap, h = body_h);
        translate([0, screw_y, -1]) cylinder(d = m3_tap, h = full_h + 2);
        translate([0, groove_y, groove_z]) rotate([0, 90, 0]) {
            cylinder(r = groove_r, h = body_w + 2, center = true);
            linear_extrude(body_w + 2, center = true)
                polygon([[0, 0], [-10 * cos(wedge), 10 * sin(wedge)], [-10, 0], [-10 * cos(wedge), -10 * sin(wedge)]]);
        }
    }
}

module cover() {
    difference() {
        union() {
            translate([-body_w / 2 + rim + 0.2, -body_d / 2 + 0.2, 0]) rounded_box([body_w - 2 * rim - 0.4, body_d - 0.4, cover_t], 2);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([sx * (pcb_w / 2 - 3), sy * (pcb_h / 2 - 3), cover_t])
                    cylinder(d = 3, h = back_space);
        }
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * post_x, sy * post_y, -1]) cylinder(d = m3_clear, h = cover_t + 2);
        translate([header_x, 0, -1]) hull()
            for (y = [-5, 5]) translate([0, y, 0]) cylinder(d = 7, h = cover_t + 2);
    }
}

module base() {
    bead_len = body_w - 8;
    difference() {
        translate([-body_w / 2, -rail_l / 2, 0]) rounded_box([body_w, total_d, base_t], 3);
        translate([0, reach, base_t]) hull()
            for (y = [-1, 8]) translate([0, y, 0]) sphere(d = 3);
        for (x = [-1, 1])
            translate([x * 18, total_d / 2 - rail_l / 2, -1]) {
                cylinder(d = 3.6, h = base_t + 2);
                translate([0, 0, base_t - 0.2]) cylinder(d1 = 3.6, d2 = 7, h = 1.21);
            }
    }
    translate([-bead_len / 2, -neck_t / 2, 0]) cube([bead_len, neck_t, axis_height]);
    translate([0, 0, axis_height]) rotate([0, 90, 0]) cylinder(d = bead_d, h = bead_len, center = true);
}

module assembly() {
    tip_z = groove_z - (base_t - axis_height - reach * sin(tilt)) / cos(tilt);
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
else assembly();
