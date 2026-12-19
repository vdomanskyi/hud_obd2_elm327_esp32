# Enclosure

**English** | [Українська](README.uk.md)

Two 3D-printed groups of parts: a plain display box on a thin base with a hidden tilt screw, and a box for the breadboard with the ESP32 and the 12 → 5 V converter, with a GX16 input and a USB-C output to the display. Ready STL files are in [`stl/`](stl), the sources are parametric [OpenSCAD](https://openscad.org/) files.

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
| `box.scad` | `pb_l`, `pb_w`, `pb_row1` | 89 × 54, 7.7 | 30-row solderable breadboard; distance from its edge to the centre of row 1. **Assumed, measure yours** |
| `box.scad` | `pb_under` | 8 | room under the breadboard for parts soldered from below |
| `box.scad` | `esp_l`, `esp_w`, `esp_row1` | 51.5 × 28.3, 8 | 30-pin ESP32 DevKit V1; distance from its USB edge to the first pin. **Assumed** |
| `box.scad` | `esp_lift` | 11 | from the top of the breadboard to the bottom of the ESP32 in its female headers; sets the height of the micro-USB hole. **Assumed** |
| `box.scad` | `usbc_sock`, `usbc_plug`, `usbc_depth` | 9.4 × 3.6, 12.5 × 7, 16 | USB-C opening and the room behind it. **Not fitted to a panel-mount socket yet** |
| `box.scad` | `gx_d` | 16.2 | hole for the GX16 socket (12.2 for GX12) |
| `box.scad` | `lm_l`, `lm_w` | 43 × 21 | LM2596 converter board (HW-411) |
| `box.scad` | `cap_d`, `cap_l` | 13 × 26 | 1000 µF capacitor, lying |
| `box.scad` | `gx_nut` | 22 | GX16 nut across the corners |

Then export the STL in OpenSCAD, or from the terminal:

```sh
openscad -D 'part="housing"' -o stl/display_housing.stl display.scad
```

Parts: `display.scad` → `housing`, `cover`, `base`; `box.scad` → `box`, `lid`, `shutter`. Without `part` you get the assembly; `-D tilt=12` shows it tilted.

## Printing

- **Material: ASA, PETG at a pinch.** A dashboard gets hotter than 80 °C in the sun, PLA will warp. Mount the box out of direct sun, for example under the dashboard.
- 0.2 mm layers, 4 walls, 25 % infill, no supports.
- Orientation: housing with the window face down, covers flat side down, base and box on their bottom.

| STL | Size, mm |
|---|---|
| `display_housing.stl` | 66 × 51 × 12 |
| `display_cover.stl` | 63 × 40 × 7 |
| `display_base.stl` | 66 × 51 × 11 |
| `box.stl` | 137 × 97 × 32 |
| `lid.stl` | 125 × 97 × 22 |
| `shutter.stl` | 24 × 20.6 × 2.8 |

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

1. Solder the four pigtail wires of a USB-C socket to the display pins: VCC → VBUS, GND → GND, SDA → D+, SCL → D−. Do the same in the box from the ESP32 (3V3 through the diode, GND, SDA, SCL) to the other socket. The layout of the box breadboard is in [`board.html`](board.html), or [`board_no_turns.html`](board_no_turns.html) without the turn signals (both in Ukrainian). The USB-C openings are not fitted to the panel sockets yet: measure them before printing. Put the display board in the cover between the low ribs, socket towards the back wall: it comes out at the slot in the middle of the back wall. There is 5 mm of room behind the display PCB, no Dupont connectors.
2. Put the display in the housing, glass down. Hook the front tongue of the cover into the housing and press the back edge until it clicks in: its pins press the PCB in place.
3. Screw the M3 × 12 set screw into the small hole at the back edge, right above the hinge and 18 mm to the right of the USB slot, from the top, with a 1.5 mm hex key, until its end just shows at the bottom.
4. Stick the base to the dashboard (VHB tape or two screws).
5. Slide the housing onto the base from the side: the groove at the back of the housing goes over the round rail of the base. The end of the set screw sits in the small groove of the base and keeps the housing from sliding sideways.
6. Turn the set screw from the top to set the angle: deeper in raises the front edge, from flat to about 25°. One turn of the key is about 6°. Its end rests on the base, so the housing cannot drop. Nothing sticks out of the box.
7. The box has two columns. One holds the breadboard: it lies on four corner supports 8 mm above the floor, so flat parts can be soldered underneath (insulate their legs and keep the corners free), and the posts of the lid press its corners. The ESP32 sits in female headers with its micro-USB at the hole of the connector end. The other column holds the GX16 socket in the round hole of the same end wall (nut inside), then the PTC fuse, the TVS and the Schottky diode, then the 1000 µF capacitor lying in two saddles, then the LM2596 in its cradle. A drop of hot glue holds the cradled parts. The USB-C socket for the display is in the opposite end wall. One mounting screw (M3) goes through the floor between the shutter wall and the end wall: put it in before the lid.
8. GX16 pins: 1 — +12 V (after the fuse), 2 — ground, 3 — left turn signal, 4 — right turn signal, 5 and 6 spare. Set the converter to 5 V before connecting the ESP32.
9. Shutter: the connector end of the box is a 13 mm deep open bay, and `shutter.stl` lives inside it, nothing sticks out. Before screwing on the lid, stand the shutter with its ribs facing out in the groove on top of the low wall of the bay; the lid holds its top edge in a matching groove. The ends of the lid groove are the stops, the travel is 24 mm. In front of the micro-USB it leaves GX16 free (in the car); pushed over to GX16 it opens the micro-USB (flashing from a laptop). So the car's 12 V and the laptop can never be plugged in at the same time. Unplug the GX16 before moving it.

The full wiring diagram, with the wires grouped and the assembly order, is in [`wiring.html`](wiring.html) (open the file in a browser; it is in Ukrainian).

Before installing in the car, go through the [checklist](../CHECKLIST.md): the display must not block the view or sit in an airbag zone.
