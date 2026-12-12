$fn = 64;

gap = 0.4;
wall = 2.4;

m3_clear = 3.4;
m3_tap = 2.6;
m3_nut_flat = 5.7;
m3_nut_t = 2.6;

module rounded_box(size, r) {
    hull()
        for (x = [r, size[0] - r], y = [r, size[1] - r])
            translate([x, y, 0]) cylinder(r = r, h = size[2]);
}
