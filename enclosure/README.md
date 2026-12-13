# Enclosure

**English** | [Українська](README.uk.md)

Two 3D-printed groups of parts: a plain display box on a thin base with a hidden tilt screw, and a box for the ESP32, the optocoupler board and the 12 → 5 V converter, with a GX16 input and a USB-C output to the display. Ready STL files are in [`stl/`](stl), the sources are parametric [OpenSCAD](https://openscad.org/) files.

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
| `box.scad` | `gx_d` | 16.2 | hole for the GX16 socket (12.2 for GX12) |
| `box.scad` | `usbc_bl`, `usbc_bw` | 11 × 15 | USB-C socket board |
| `box.scad` | `dcdc_l`, `dcdc_w` | 22 × 17 | 12 → 5 V converter (MP1584) |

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
| `display_housing.stl` | 66 × 51 × 12 |
| `display_cover.stl` | 63 × 40 × 7 |
| `display_base.stl` | 66 × 51 × 11 |
| `box.stl` | 140 × 48 × 25 |
| `lid.stl` | 116 × 48 × 19 |

## Hardware

| Qty | Part | Where |
|---|---|---|
| 1 | M3 × 12 set screw (grub screw, hex socket) | tilt |
| 4 | M3 × 10 screw | box lid |
| 1 | GX16 6-pin panel socket and plug | input: 12 V, ground, turn signals |
| 2 | USB-C female socket on a small 16-pin breakout board (with D+ and D−; the 6-pin ones carry power only) | box output and display input |
| 1 | USB-C to USB-C data cable (not a charge-only one) | box to display |
| 1 | MP1584 (or Mini-360) DC-DC converter, set to 5 V | power for the ESP32 |
| — | 3M VHB tape or 2 countersunk self-tapping screws ≤ 3.5 mm | base and box to the dashboard |

The M3 screws and the set screw cut their own thread in the plastic.

The USB-C cable does not carry USB here: VBUS and GND carry 3.3 V from the ESP32 `3V3` pin, D+ and D− carry SDA and SCL of the display. Never plug either end into a computer or a charger.

## Assembly

1. Solder four short wires from the display pins to a USB-C socket board: VCC → VBUS, GND → GND, SDA → D+, SCL → D−. Do the same in the box from the ESP32 (3V3, GND, SDA, SCL) to the other socket board. Put the display board in the cover between the low ribs, socket towards the back wall: it comes out at the slot in the middle of the back wall. There is 5 mm of room behind the display PCB, no Dupont connectors.
2. Put the display in the housing, glass down. Hook the front tongue of the cover into the housing and press the back edge until it clicks in: its pins press the PCB in place.
3. Screw the M3 × 12 set screw into the small hole at the back edge, right above the hinge and 18 mm to the right of the USB slot, from the top, with a 1.5 mm hex key, until its end just shows at the bottom.
4. Stick the base to the dashboard (VHB tape or two screws).
5. Slide the housing onto the base from the side: the groove at the back of the housing goes over the round rail of the base. The end of the set screw sits in the small groove of the base and keeps the housing from sliding sideways.
6. Turn the set screw from the top to set the angle: deeper in raises the front edge, from flat to about 25°. One turn of the key is about 6°. Its end rests on the base, so the housing cannot drop. Nothing sticks out of the box.
7. In the box, from the bottom up: the USB-C socket board and the DC-DC converter sit in their low cradles on the floor (a drop of hot glue holds them), the USB-C socket in the hole of the end wall. The ESP32 lies above them with its pins down on the end supports. The optocoupler board sits on the corner supports next to it. The GX16 socket goes into the round hole of the other end wall and is held by its nut. The lid presses both boards.
8. GX16 pins: 1 — +12 V (after the fuse), 2 — ground, 3 — left turn signal, 4 — right turn signal, 5 and 6 spare. Set the converter to 5 V before connecting the ESP32.

Before installing in the car, go through the [checklist](../CHECKLIST.md): the display must not block the view or sit in an airbag zone.
