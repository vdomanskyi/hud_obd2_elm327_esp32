# Enclosure

**English** | [Українська](README.uk.md)

Two 3D-printed groups of parts: a compact display housing on a flat base with a tilt screw, and a box for the ESP32 and the optocoupler board. Ready STL files are in [`stl/`](stl), the sources are parametric [OpenSCAD](https://openscad.org/) files.

| Display with tilt screw | Electronics box |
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

Parts: `display.scad` → `housing`, `cover`, `base`, `knob`; `box.scad` → `box`, `lid`. Without `part` you get the assembly; `-D tilt=20` shows it tilted.

## Printing

- **Material: PETG or ASA.** A dashboard gets hotter than 80 °C in the sun, PLA will warp.
- 0.2 mm layers, 4 walls, 25 % infill, no supports.
- Orientation: housing with the window face down, covers flat side down, base and box on their bottom, knob with the hex pocket up.

| STL | Size, mm |
|---|---|
| `display_housing.stl` | 76 × 57 × 16 |
| `display_cover.stl` | 76 × 43 × 13 |
| `display_base.stl` | 85 × 66 × 16 |
| `display_knob.stl` | 16 × 16 × 8 |
| `box.stl` | 121 × 48 × 25 |
| `lid.stl` | 97 × 48 × 19 |

## Hardware

| Qty | Part | Where |
|---|---|---|
| 2 | M3 × 10 screw | display hinge |
| 1 | M4 × 40 hex head screw + M4 nut | tilt screw |
| 4 | M3 × 10 screw | display cover |
| 4 | M3 × 10 screw | box lid |
| — | 3M VHB tape or 2 countersunk self-tapping screws ≤ 3.5 mm | base and box to the dashboard |

The M3 screws cut their own thread in the plastic.

## Assembly

1. Push the M4 nut into the hex pocket of the housing tab from the back.
2. Put the display in the housing, glass down. Route the cable through the slot in the cover and screw the cover on: its pins press the PCB in place.
3. Press the M4 screw head into the knob and screw it into the tab from the screen side.
4. Put the housing between the base ears and screw in the two M3 × 10 hinge screws. Tighten them until the housing turns with a little friction, so it does not rattle.
5. The housing rests on the tip of the M4 screw, which sits in the groove of the base. Turn the knob to raise or lower the front edge: from flat to about 25°.
6. In the box: the ESP32 lies with its pins down on the two end supports, the USB socket at the slot. The optocoupler board sits on the corner supports. The lid presses both boards.

Before installing in the car, go through the [checklist](../CHECKLIST.md): the display must not block the view or sit in an airbag zone.
