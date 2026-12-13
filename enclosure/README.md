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
| `box.scad` | `lm_l`, `lm_w` | 43 × 21 | LM2596 converter board (HW-411) |
| `box.scad` | `cap_d`, `cap_l` | 13 × 26 | 1000 µF capacitor, lying |
| `box.scad` | `gx_nut` | 22 | GX16 nut across the corners |

Then export the STL in OpenSCAD, or from the terminal:

```sh
openscad -D 'part="housing"' -o stl/display_housing.stl display.scad
```

Parts: `display.scad` → `housing`, `cover`, `base`; `box.scad` → `box`, `lid`. Without `part` you get the assembly; `-D tilt=12` shows it tilted.

## Printing

- **Material: ASA, PETG at a pinch.** A dashboard gets hotter than 80 °C in the sun, PLA will warp. Mount the box out of direct sun, for example under the dashboard.
- 0.2 mm layers, 4 walls, 25 % infill, no supports.
- Orientation: housing with the window face down, covers flat side down, base and box on their bottom.

| STL | Size, mm |
|---|---|
| `display_housing.stl` | 66 × 51 × 12 |
| `display_cover.stl` | 63 × 40 × 7 |
| `display_base.stl` | 66 × 51 × 11 |
| `box.stl` | 136 × 72 × 25 |
| `lid.stl` | 124 × 72 × 19 |
| `shutter.stl` | 24 × 13.4 × 2.8 |

## Hardware

| Qty | Part | Where |
|---|---|---|
| 1 | M3 × 12 set screw (grub screw, hex socket) | tilt |
| 4 | M3 × 10 screw | box lid |
| 1 | GX16 6-pin panel socket and plug | input: 12 V, ground, turn signals |
| 2 | Panel-mount USB-C socket with a 4-wire pigtail (VBUS, GND, D+, D−) | box output and display input |
| 1 | USB-C to USB-C data cable (not a charge-only one) | box to display |
| 1 | LM2596 (HW-411) converter set to 5.0 V, with the protection parts from the [checklist](../CHECKLIST.md) | power for the ESP32 |
| — | 3M VHB tape or 2 countersunk self-tapping screws ≤ 3.5 mm | base and box to the dashboard |

The M3 screws and the set screw cut their own thread in the plastic.

The USB-C cable does not carry USB here: VBUS and GND carry 3.3 V from the ESP32 `3V3` pin, D+ and D− carry SDA and SCL of the display. Never plug either end into a computer or a charger. In the box, put a 1N5817 or SS14 Schottky between 3V3 and the VBUS wire, band towards the socket, so a charger plugged in by mistake cannot push 5 V into the ESP32; add pull-ups of about 5 kΩ from SDA and SCL to 3V3 and keep the cable at most 0.5 m.

## Assembly

1. Solder the four pigtail wires of a USB-C socket to the display pins: VCC → VBUS, GND → GND, SDA → D+, SCL → D−. Do the same in the box from the ESP32 (3V3 through the diode, GND, SDA, SCL) to the other socket. The openings are still sized for a small socket board and will be adapted to the panel sockets once they are measured. Put the display board in the cover between the low ribs, socket towards the back wall: it comes out at the slot in the middle of the back wall. There is 5 mm of room behind the display PCB, no Dupont connectors.
2. Put the display in the housing, glass down. Hook the front tongue of the cover into the housing and press the back edge until it clicks in: its pins press the PCB in place.
3. Screw the M3 × 12 set screw into the small hole at the back edge, right above the hinge and 18 mm to the right of the USB slot, from the top, with a 1.5 mm hex key, until its end just shows at the bottom.
4. Stick the base to the dashboard (VHB tape or two screws).
5. Slide the housing onto the base from the side: the groove at the back of the housing goes over the round rail of the base. The end of the set screw sits in the small groove of the base and keeps the housing from sliding sideways.
6. Turn the set screw from the top to set the angle: deeper in raises the front edge, from flat to about 25°. One turn of the key is about 6°. Its end rests on the base, so the housing cannot drop. Nothing sticks out of the box.
7. The box has two columns. Left: the USB-C socket board in a low cradle on the floor, socket in the hole of the end wall; above it the ESP32 with its pins down on the end supports, its micro-USB facing the same end wall; then the optocoupler board on its corner supports. Right: the GX16 socket in the round hole of the same end wall (nut inside, the lid rim has a notch for it), then the PTC fuse, the TVS and the Schottky diode, then the 1000 µF capacitor lying in two saddles, then the LM2596 in its cradle. A drop of hot glue holds the cradled parts. The lid presses the ESP32 and the optocoupler board.
8. GX16 pins: 1 — +12 V (after the fuse), 2 — ground, 3 — left turn signal, 4 — right turn signal, 5 and 6 spare. Set the converter to 5 V before connecting the ESP32.
9. Shutter: the connector end of the box is a 13 mm deep open bay, and `shutter.stl` lives inside it, nothing sticks out. Before screwing on the lid, stand the shutter with its ribs facing out in the groove of the small shelf between the display USB-C and the ESP32 micro-USB; the lid holds its top edge in a matching groove. The ends of the grooves are the stops. Pushed toward the box side it covers the micro-USB and leaves GX16 free (in the car); pushed toward the middle it covers GX16 and opens the micro-USB (flashing from a laptop). So the car's 12 V and the laptop can never be plugged in at the same time. The display USB-C under the shelf stays open in both positions.

The full wiring diagram, with the wires grouped and the assembly order, is in [`wiring.html`](wiring.html) (open the file in a browser; it is in Ukrainian).

Before installing in the car, go through the [checklist](../CHECKLIST.md): the display must not block the view or sit in an airbag zone.
