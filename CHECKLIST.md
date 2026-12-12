# Checklist: parts and installation

**English** | [Українська](CHECKLIST.uk.md)

The main rule: the device must not affect the car in any way. It never writes to CAN, never drains the battery, has no galvanic connection to the car's wiring and never gets in the driver's way.

## 1. Parts

**Board and display**
- [ ] **ESP32 DevKit with ESP32-WROOM-32, the classic ESP32.** ESP32-S2, S3 and C3 will not work: they have no Bluetooth Classic, and the code uses `BluetoothSerial`.
- [ ] **OLED SSD1309 128×64, 2.42″, I2C mode.** Many of these modules ship set to SPI and need their jumpers resoldered for I2C. Check before buying or right after.
- [ ] **Glass or film for the HUD.** Plain glass gives a double reflection, a semi-transparent HUD film gives a single one.

**OBD2**
- [ ] **ELM327 with Bluetooth Classic (SPP).** "BLE" or "for iPhone" adapters will not pair with the ESP32.
- [ ] **Adapter name contains `OBDII`, PIN `0000`.** If not, change `DEVICE_NAME` or `PIN` in [bluetooth.h](src/input/bluetooth.h).
- [ ] **Preferably an adapter with a power switch.** The OBD port is always powered, so an adapter left plugged in overnight slowly drains the battery.

**Power**
- [ ] **Safest: a USB charger in the cigarette lighter socket.** It is already built for the voltage swings in a car, and no wires need cutting. Ideally the socket switches off with the ignition.
- [ ] **If you tap into the wiring instead of the lighter socket:**
  - [ ] An add-a-fuse tap on an ACC circuit, so power is only on with the ignition.
  - [ ] A separate 1–2 A fuse on your wire.
  - [ ] An automotive 12→5 V DC-DC converter rated for at least 30–36 V input. A generic 12 V module will die on a voltage spike.
  - [ ] A TVS diode on the input, for example an SMBJ 24 V part, and reverse polarity protection.

**Turn signals: galvanic isolation is required**
- [ ] **2 optocouplers, PC817 or similar.** The car's ground and 12 V must never connect to the ESP32 directly.
- [ ] **2 resistors of about 2.2 kΩ, 0.25 W**, in series with the optocoupler LED. At 14.4 V that is about 6 mA, which the turn signal circuit will not notice.
- [ ] **2 1N4148 diodes** in reverse parallel with the optocoupler LED, against reverse voltage.
- [ ] **Optocoupler output wiring:** transistor collector to GPIO 32 or 33, emitter to the ESP32 GND. The internal pull-up is already enabled in the code.

**Mounting**
- [ ] 0.5 mm² wire, heat shrink, cable ties.
- [ ] Taps that do not cut the wire, like Posi-Tap. No twisted joints and no "scotch lock" T-connectors that cut the strands.
- [ ] An enclosure for the ESP32 and the optocoupler board.

## 2. Before connecting to the car

- [ ] Everything works in Wokwi and on the bench over USB.
- [ ] The optocoupler circuit is tested from a 12–14.4 V bench supply: the arrow on the screen lights up when voltage is applied to the input.
- [ ] The turn signal wire is found with a multimeter: 0 V at rest and a blinking ~12 V with the turn signal on. In some modern cars the turn signals are controlled over CAN and there is no plain 12 V wire. In that case skip this part for now.
- [ ] `command_guard` is still in the firmware. Do not remove it and do not add commands that bypass it.

## 3. Installation

- [ ] The fuse is as close to the tap point as possible, no more than 10–15 cm away.
- [ ] The optocoupler resistor sits at the tap point, not at the ESP32. That way an accidental short in the wire does not touch the turn signal circuit.
- [ ] Wires are secured away from the pedals, the steering column and moving parts.
- [ ] Nothing sits in an airbag deployment zone: the top of the dashboard above the passenger airbag, the steering wheel cover.
- [ ] The OBD adapter does not get in the way of the driver's knee or the pedals.
- [ ] The display does not block the view and is mounted so it cannot fly off under hard braking.
- [ ] The enclosure is out of direct sunlight: a dashboard gets hotter than 80 °C in summer.

## 4. First start in the car, step by step

- [ ] Ignition off: the device is dark and nothing gets warm.
- [ ] Ignition on, engine off: the adapter connects and the screen shows 0 km/h.
- [ ] Engine running: the RPM on the screen matches the tachometer.
- [ ] Turn signals: the arrows blink in sync with the lamps, with no dashboard warnings and no fast blinking, which means a "burnt-out bulb".
- [ ] A slow drive: the speed matches the speedometer. A small difference is normal, since speedometers read slightly high.
- [ ] After the drive: no new warnings on the dashboard.
- [ ] Leave the car overnight and check the battery voltage in the morning. It should be the same as the evening before.
