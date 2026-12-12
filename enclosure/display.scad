include <common.scad>

part = "all";
tilt = 15;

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

m4_clear = 4.5;
m4_nut_flat = 7.0;
m4_nut_t = 3.2;
tab_l = 14;
tab_w = 16;
tab_t = 8;

ear_t = 4;
base_t = 3;
rest_gap = 1.5;

cav_w = pcb_w + 2 * gap;
cav_h = pcb_h + 2 * gap;
body_w = cav_w + 2 * (wall + post_zone);
body_d = cav_h + 2 * wall;
body_h = front_t + glass_t + pcb_t + back_space;

post_x = cav_w / 2 + post_zone / 2 + wall / 2;
post_y = body_d / 2 - 9;

hinge_y = body_d / 2 - 4;
hinge_z = body_h - 4;
screw_y = -body_d / 2 - tab_l + 7;

axis_height = base_t + rest_gap + cover_t + (body_h - hinge_z);
screw_reach = hinge_y - screw_y;
ear_x = body_w / 2 + 0.3 + ear_t / 2;
base_w = body_w + 2 * (0.3 + ear_t);
base_back = 6;
base_front = screw_reach + 14;

module housing() {
    difference() {
        union() {
            translate([-body_w / 2, -body_d / 2, 0]) rounded_box([body_w, body_d, body_h], 3);
            translate([-tab_w / 2, -body_d / 2 - tab_l, body_h - tab_t])
                rounded_box([tab_w, tab_l + 3, tab_t], 3);
        }
        translate([-window_w / 2 + window_dx, -window_h / 2 + window_dy, -1])
            cube([window_w, window_h, front_t + 2]);
        translate([-cav_w / 2, -(glass_h + 1) / 2 + glass_dy, front_t])
            cube([cav_w, glass_h + 1, glass_t + 0.01]);
        translate([-cav_w / 2, -cav_h / 2, front_t + glass_t])
            cube([cav_w, cav_h, body_h]);
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * post_x, sy * post_y, front_t + 2]) cylinder(d = m3_tap, h = body_h);
        for (s = [-1, 1])
            translate([s * body_w / 2, hinge_y, hinge_z]) rotate([0, 90, 0])
                cylinder(d = m3_tap, h = 2 * (post_zone + wall) - 2, center = true);
        translate([0, screw_y, body_h - tab_t - 1]) cylinder(d = m4_clear, h = tab_t + 2);
        translate([0, screw_y, body_h - m4_nut_t - 0.2])
            cylinder(d = (m4_nut_flat + 0.3) / cos(30), h = m4_nut_t + 1, $fn = 6);
    }
}

module cover() {
    difference() {
        union() {
            translate([-body_w / 2, -body_d / 2, 0]) rounded_box([body_w, body_d, cover_t], 3);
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
    difference() {
        union() {
            translate([-base_w / 2, -base_back, 0]) rounded_box([base_w, base_back + base_front, base_t], 3);
            for (s = [-1, 1])
                translate([s * ear_x, 0, 0]) hull() {
                    translate([-ear_t / 2, -base_back, 0]) cube([ear_t, 2 * base_back, base_t]);
                    translate([0, 0, axis_height]) rotate([0, 90, 0]) cylinder(r = 5, h = ear_t, center = true);
                }
        }
        for (s = [-1, 1])
            translate([s * ear_x, 0, axis_height]) rotate([0, 90, 0]) cylinder(d = m3_clear, h = ear_t + 2, center = true);
        translate([0, screw_reach, base_t]) hull()
            for (y = [-1, 10]) translate([0, y, 0]) sphere(d = 3);
        for (x = [-1, 1])
            translate([x * 18, base_front / 2 + 2, -1]) {
                cylinder(d = 3.6, h = base_t + 2);
                translate([0, 0, base_t - 0.2]) cylinder(d1 = 3.6, d2 = 7, h = 1.21);
            }
    }
}

module knob() {
    difference() {
        hull() {
            cylinder(d = 16, h = 7);
            translate([0, 0, 7]) cylinder(d = 14, h = 1);
        }
        for (i = [0 : 11]) rotate([0, 0, i * 30]) translate([8.3, 0, -1]) cylinder(d = 2, h = 10);
        translate([0, 0, -1]) cylinder(d = m4_clear, h = 10);
        translate([0, 0, 8 - 2.8]) cylinder(d = (7 + 0.3) / cos(30), h = 3, $fn = 6);
    }
}

module assembly() {
    tip_z = hinge_z - (base_t - axis_height - screw_reach * sin(tilt)) / cos(tilt);
    head_z = body_h - tab_t - 8 + 2.8;
    color("dimgray") base();
    translate([0, 0, axis_height]) rotate([tilt, 0, 0]) rotate([180, 0, 0])
        translate([0, -hinge_y, -hinge_z]) {
            color("steelblue") housing();
            color("lightsteelblue") translate([0, 0, body_h + cover_t]) mirror([0, 0, 1]) cover();
            color("orange") translate([0, screw_y, body_h - tab_t]) mirror([0, 0, 1]) knob();
            color("silver") translate([0, screw_y, head_z]) cylinder(d = 4, h = tip_z - head_z);
        }
}

if (part == "housing") housing();
else if (part == "cover") cover();
else if (part == "base") base();
else if (part == "knob") knob();
else assembly();
