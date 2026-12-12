# Enclosure

**English** | [Українська](README.uk.md)

Two 3D-printed groups of parts: a plain display box on a thin base with a friction hinge, and a box for the ESP32 and the optocoupler board. Ready STL files are in [`stl/`](stl), the sources are parametric [OpenSCAD](https://openscad.org/) files.

| Display on a friction hinge | Electronics box |
|---|---|
| ![Display](../docs/enclosure_display.png) | ![Box](../docs/enclosure_box.png) |

## Measure before printing

Module sizes differ between sellers. Check these with calipers and change them at the top of the `.scad` file if needed:

| File | Parameter | Default | What it is |
|---|---|---|---|
| `display.scad` | `pcb_w`, `pcb_h` | 60.5 × 37.0 | display PCB |
| `display.scad` | `glass_h`, `glass_t` | 29.5, 2.2 | glass height and thickness above the PCB |
| `display.scad` | `window_w`, `window_h` | 56 × 28.5 | visible area cut-out |
| `box.scad` | `esp_l`, `esp_w` | 55 × 28.5 | ESP32 board (the 30-pin version is about 51 long) |
| `box.scad` | `opto_l`, `opto_w` | 30 × 20 | optocoupler board |

Then export the STL in OpenSCAD, or from the terminal:

```sh
openscad -D 'part="housing"' -o stl/display_housing.stl display.scad
```

Parts: `display.scad` → `housing`, `cover`, `base`; `box.scad` → `box`, `lid`. Without `part` you get the assembly; `-D tilt=12` shows it tilted.

## Printing

- **Material: PETG or ASA.** A dashboard gets hotter than 80 °C in the sun, PLA will warp.
- 0.2 mm layers, 4 walls, 25 % infill, no supports.
- Orientation: housing with the window face down, covers flat side down, base and box on their bottom.

| STL | Size, mm |
|---|---|
| `display_housing.stl` | 66 × 50 × 12 |
| `display_cover.stl` | 63 × 40 × 7 |
| `display_base.stl` | 66 × 50 × 10 |
| `box.stl` | 121 × 48 × 25 |
| `lid.stl` | 97 × 48 × 19 |

## Hardware

| Qty | Part | Where |
|---|---|---|
| 2 | M3 × 10 countersunk screw (DIN 7991 / ISO 10642) | hinge |
| 4 | M3 × 10 screw | box lid |
| — | 3M VHB tape or 2 countersunk self-tapping screws ≤ 3.5 mm | base and box to the dashboard |

The M3 screws cut their own thread in the plastic.

## Assembly

1. Solder the wires straight to the display pins (there is 5 mm of room behind the PCB, no Dupont connectors) and lead them out through the slot in the middle of the back wall, which also fits a USB-C plug.
2. Put the display in the housing, glass down. Hook the front tongue of the cover into the housing and press the back edge until it clicks in: its pins press the PCB in place.
3. Stick the base to the dashboard (VHB tape or two screws).
4. Set the housing on the base so the two ears of the base go into the notches at the back corners of the housing, then drive an M3 × 10 countersunk screw through each ear into the housing. The first time, the screws cut the thread.
5. Set the angle by hand, from flat to about 25°, and tighten both screws: the ears press against the sides of the housing and hold it by friction. To change the angle, loosen them half a turn.
6. In the box: the ESP32 lies with its pins down on the two end supports, the USB socket at the slot. The optocoupler board sits on the corner supports. The lid presses both boards.

Before installing in the car, go through the [checklist](../CHECKLIST.md): the display must not block the view or sit in an airbag zone.
