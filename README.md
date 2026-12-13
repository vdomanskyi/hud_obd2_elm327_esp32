# ESP32 OBD2 HUD speedometer

**English** | [Українська](README.uk.md)

[![Run in Wokwi](https://img.shields.io/badge/Run%20in-Wokwi-2ea44f)](https://wokwi.com/projects/483200258646807553)

Shows speed, engine RPM and turn signals on a small OLED display. The image is mirrored so it can be reflected in the windshield as a HUD.

The ESP32 reads speed and RPM from an ELM327 OBD2 adapter over Bluetooth. Turn signals are read directly from two pins.

Built for and used in an **Infiniti FX35 (2007, S50)**. Speed and RPM come from standard OBD2 PIDs, so it should work in other cars too; the turn signal wiring and the place for the display depend on the car.

## Hardware

![Wiring diagram](docs/wiring.svg)

Before buying parts and installing in a car, go through the [parts and safety checklist](CHECKLIST.md). A 3D-printable [enclosure](enclosure/README.md) with a tilt screw for the display is in `enclosure/`.

| Part | Connection |
|---|---|
| ESP32 DevKit | — |
| OLED SSD1309 128×64, I2C | SDA → GPIO 21, SCL → GPIO 22 |
| Left turn signal | GPIO 32 |
| Right turn signal | GPIO 33 |
| ELM327 Bluetooth adapter | name contains `OBDII`, PIN `0000` |

The turn signal pins use the internal pull-up. A turn signal counts as on when its pin is pulled to ground, for example by an optocoupler driven by the lamp. Blinking comes from the signal itself: the firmware shows the arrow whenever the pin is active.

## Flash a ready-made firmware

Every [release](../../releases/latest) has a `hud-esp32-vX.Y.Z.bin` file with everything the board needs. Flash it to offset `0x0`:

- in the browser (Chrome or Edge): open https://espressif.github.io/esptool-js/, connect the board, set the address to `0x0`, pick the file and press Program;
- or from the terminal: `esptool.py --chip esp32 write_flash 0x0 hud-esp32-vX.Y.Z.bin`.

## Build and flash

You need [PlatformIO](https://platformio.org/).

```sh
pio run -e esp32dev            # build
pio run -e esp32dev -t upload  # flash
pio device monitor             # serial log
```

PlatformIO finds the board's port on its own. If several devices are connected, pass the port explicitly: `pio run -t upload --upload-port /dev/cu.usbserial-0001` (`COM3` on Windows).

## Wokwi simulation

Wokwi has no Bluetooth adapter, so the `wokwi` environment uses an ELM327 emulator instead (`src/input/emulator.*`). It runs on top of a software CAN bus with a virtual car (`lib/can_emulator`). The simulated display is an SSD1306. Turn signals are toggled with the buttons or the ← and → keys.

The quickest way is to [open the project in the browser](https://wokwi.com/projects/483200258646807553) and press Start, nothing to install.

To run your own changes locally:

```sh
pio run -e wokwi
```

After building, start the simulation with the Wokwi extension for VS Code. The setup lives in `wokwi.toml` and `diagram.json`.

## Tests

Tests run on your computer, no board needed:

```sh
pio test -e native
```

## Finding turn signals on the CAN bus

A separate `can_sniffer` firmware listens to the CAN bus through the ELM327 and prints every frame to the serial port. It sends only one standard read-only request (`0100`) at start to detect the protocol, then only listens; nothing it sends can change anything in the car. The goal is to find whether the turn signal state is on the bus reachable from the OBD port; if it is, the HUD will not need wires to the turn signals.

1. Ignition on, ELM327 in the OBD port. Connect the ESP32 to a laptop over USB, with the GX16 plug disconnected.
2. Flash and log:
   ```sh
   pio run -e can_sniffer -t upload
   pio device monitor -e can_sniffer | tee can_log.txt
   ```
3. Switch the hazard lights on and press `s`: the sniffer listens to IDs 000–7FF in 8 parts of 20 s each (about 3 minutes).
4. Press `a` to listen to all IDs, or `f` and three hex digits (for example `f35D`) to listen to one candidate ID. Then, about 10 s each: `n` with nothing on, `l` with the left turn signal on, `n`, `r` with the right one, `n`, `h` with the hazard lights.
5. Analyse the log:
   ```sh
   python3 lib/can_sniffer/analyze.py can_log.txt
   ```
   It lists the IDs, the bits that blink like a turn signal and the bits that change only with the left, right or hazard lights on.

Cheap adapters print `BUFFER FULL` on a busy bus. Then use `s` or `f` instead of `a`. If nothing is found, the turn signal state does not reach the OBD port, and the turn signals stay on wires.

## Protection against writing to the car

Every command to the adapter first goes through an allowlist in `src/elm327/command_guard.h`. Only adapter setup (`ATZ`, `ATE0`, `ATL0`, `ATS0`, `ATSP0`) and mode 01 reads (`01XX`) are allowed. Everything else is blocked before it is sent: clearing trouble codes, UDS, raw CAN frames. The `can_sniffer` firmware has its own list, `isAllowedForSniffing`: on top of that it allows only listening (`ATMA`, `ATH1`, `ATS1`, `ATCSM1`, `ATDPN`) and receive filters (`ATAR`, `ATCRA`, `ATCF`, `ATCM` with a 3-digit ID). Commands that would send frames, such as `ATSH` or `ATCSM0`, stay blocked.

## Layout

```
src/
  main.cpp            FreeRTOS tasks: OBD2 polling and screen drawing
  elm327/             ELM327 protocol and the command allowlist
  input/              data sources: Bluetooth, Wokwi emulator, turn signals
  display/            U8g2 screen, logo
  sniffer/            entry point of the can_sniffer firmware
lib/can_emulator/     virtual car on a software CAN bus
lib/can_sniffer/      CAN sniffer and the log analysis script
enclosure/            3D-printable enclosure (OpenSCAD + STL)
test/                 unit tests
```

## Contributing

Found a bug or have an idea? Open an issue or a pull request.

1. Fork the repo and create a branch from `main`.
2. Make sure everything builds and the tests pass:
   ```sh
   pio run -e esp32dev -e wokwi
   pio test -e native
   ```
   GitHub Actions runs the same checks on every PR.
3. A new adapter command has to be allowed in `command_guard.h` and covered by a test. Commands that can write anything to the car are not accepted.

Changes in the README should go to both `README.md` and `README.uk.md`.

## License

[GPL-3.0](LICENSE): you are free to use and modify the code, but derived projects must also be open source under GPL-3.0.
