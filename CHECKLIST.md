# Checklist: parts and installation

**English** | [Українська](CHECKLIST.uk.md)

The main rule: the device must not affect the car in any way. It never writes to CAN, never drains the battery, connects to the turn signal circuits only through a 10 kΩ resistor and an optocoupler and never gets in the driver's way.

## 1. Parts

**Board and display**
- [ ] **ESP32 DevKit with ESP32-WROOM-32, the classic ESP32.** ESP32-S2, S3 and C3 will not work: they have no Bluetooth Classic, and the code uses `BluetoothSerial`.
- [ ] **OLED SSD1309 128×64, 2.42″, I2C mode.** Many of these modules ship set to SPI and need their jumpers resoldered for I2C. Check before buying or right after.
- [ ] **Glass or film for the HUD.** Plain glass gives a double reflection, a semi-transparent HUD film gives a single one.

**OBD2**
- [ ] **ELM327 with Bluetooth Classic (SPP).** "BLE" or "for iPhone" adapters will not pair with the ESP32.
- [ ] **Adapter name contains `OBDII`, PIN `0000`.** If not, change `DEVICE_NAME` or `PIN` in [bluetooth.h](src/input/bluetooth.h).
- [ ] **Preferably an adapter with a power switch.** The OBD port is always powered, so an adapter left plugged in overnight slowly drains the battery.

**Power: from the car's 12 V to 5 V, in this order**

| # | Part | Why |
|---|---|---|
| 1 | Add-a-fuse tap on an ACC circuit with a 2 A fuse | power only with the ignition on, the car's own circuit stays protected. Check the fuse type in the FX35 fuse box (mini or low-profile mini) and put the tap in the right way round: the added fuse must be on the load side |
| 2 | XF050 resettable fuse (marked X72 XF050: 0.5 A, 72 V), in series | cuts off a short inside the box |
| 3 | TVS diode 1.5KE18CA, from + to ground, before the Schottky | clamps voltage spikes of the car's wiring; it is bidirectional, so it also takes a reverse spike, and the PTC limits the current through it |
| 4 | Schottky diode SS34 or 1N5822, in series | reverse polarity protection |
| 5 | Capacitor 1000 µF 50 V, 105 °C, from + to ground, observe polarity | smooths short dips and noise. It will not keep the device on while cranking: ACC is cut then, so the device restarts after the engine starts, which is normal |
| 6 | LM2596 module (HW-411), set to 5.0 V | the main 12 → 5 V converter; the chip takes up to 40 V, the board's input capacitor (220 µF 35 V) up to 35 V |
| 7 | ESP32 `5V` pin | consumer; the display gets 3.3 V from the ESP32 `3V3` pin |

- [ ] **Set the LM2596 to 5.0 V with a multimeter before connecting the ESP32.** Out of the box it may give any voltage up to the input voltage. Do it on the bench, then fix the trimmer with a drop of varnish or nail polish so vibration does not turn it. Optional: a 5 V TVS (SMBJ5.0A) or a 5.6 V zener from the 5 V output to ground, in case the converter fails.
- [ ] **The small converter with the 1.8–12 V pads is a spare.** It usually takes at most about 24 V at the input, and the 1.5KE18CA clamps a strong spike only down to about 25 V, so there is no margin. Use it instead of the LM2596 only if the seller's specs say at least 28 V input; then close only the `5V` pad.
- [ ] **The display is powered from the ESP32 `3V3` pin, not from 5 V.** The display module pulls SDA and SCL up to its own VCC; at 5 V that voltage would reach the ESP32 pins, which take at most 3.3 V.
- [ ] **Do not power anything from the B1205S-2W directly from the car.** It accepts only 10.8–13.2 V, and a running engine gives 13.8–14.8 V. It is not needed in this circuit.
- [ ] **Never plug USB into the ESP32 while the box is on car power.** The 5 V of the converter and of the computer would meet. Flash it with the GX16 plug disconnected.
- [ ] Ground of the ESP32 is the car's ground through the converter, like with any USB charger. Electrical isolation is needed only for the turn signals, see below.

**Turn signals: through optocouplers only**
- [ ] **2 optocouplers PC817.** The turn signal wire must never connect to the ESP32 directly.
- [ ] **2 resistors 10 kΩ** (brown, black, orange, gold) in series with the optocoupler LED. At 14.4 V that is about 1.3 mA: enough for the PC817 to pull the GPIO down against the internal pull-up, and the turn signal circuit does not notice it. The 820 Ω resistors (grey, red, brown, gold) are not needed here: at 14.4 V they would get hot.
- [ ] **2 diodes 1N4148** in reverse parallel with the optocoupler LED, against reverse voltage. Optional, but cheap.
- [ ] **Optocoupler input:** turn signal wire → 10 kΩ → LED anode, LED cathode → car ground (GX16 pin 2).
- [ ] **Optocoupler output:** collector to GPIO 32 or 33, emitter to the ESP32 GND. The internal pull-up is already enabled in the code.

**Connectors and wires**
- [ ] **GX16 6-pin socket and plug** on the box: 1 — +12 V, 2 — ground, 3 — left turn signal, 4 — right turn signal, 5 and 6 spare. GX connectors are not made for plugging under power: plug and unplug only with the ignition off.
- [ ] **2 USB-C socket boards, 16-pin** (with D+ and D−), one in the box and one in the display. The 6-pin ones carry power only.
- [ ] **USB-C to USB-C data cable**, at most 0.5 m. It carries 3.3 V and I2C, not USB: never plug its ends into a computer or a charger.
- [ ] **Remove the two 5.1 kΩ resistors on the CC pins of both USB-C boards** (or never solder them in), so that a charger or a computer plugged in by mistake does not switch its VBUS on.
- [ ] **I2C pull-ups 4.7 kΩ** (2.2–4.7 kΩ) from SDA and SCL to `3V3` on the box side, for the longer wire. The firmware runs the bus at 100 kHz.
- [ ] 0.5 mm² wire, heat shrink, cable ties.
- [ ] Taps that do not cut the wire, like Posi-Tap. No twisted joints and no "scotch lock" T-connectors that cut the strands.
- [ ] The printed [enclosure](enclosure/README.md) for the display and the box.

## 2. Before connecting to the car

- [ ] Everything works in Wokwi and on the bench over USB.
- [ ] The LM2596 gives 5.0 V with no load and with the ESP32 connected.
- [ ] The optocoupler circuit is tested from a 12–14.4 V bench supply: the arrow on the screen lights up when voltage is applied to the input.
- [ ] The turn signal wire is found with a multimeter: 0 V at rest and a blinking ~12 V with the turn signal on. In some modern cars the turn signals are controlled over CAN and there is no plain 12 V wire. In that case skip this part for now.
- [ ] `command_guard` is still in the firmware. Do not remove it and do not add commands that bypass it.

## 3. Installation

**Power through an add-a-fuse tap**

The tap goes into the cabin fuse box in place of one of the car's fuses and powers both the original circuit and the HUD wire, each through its own fuse.

- [ ] **Find the fuse box.** On a 2007 FX35 the cabin fuse box is under the dashboard on the driver's side, behind a lower cover. The exact location and layout are in the owner's manual, in the fuse section. It also shows the fuse type (mini or low-profile mini); buy the tap for that type.
- [ ] **Pick an ACC circuit:** powered only with the ignition on. Usually the cigarette lighter or power socket fuse (CIG / ACC / SOCKET) or the audio fuse works. Check with a multimeter: 0 V with the ignition off, 12 V in ACC or ON. In some cars the socket is always powered; then it does not fit.
- [ ] **Do not use** the fuses of the airbags, ABS, engine control unit, headlights or wipers.
- [ ] **Put it in the right way round.** Pull the fuse, switch to ACC and find the slot contact with 12 V with a multimeter: that is the supply side, the other contact goes to the load. Insert the tap so that the leg next to the wire goes into the load contact (the one with 0 V). Then the supply goes through both fuses and each protects its own circuit. The other way round, the HUD wire is protected only by the car's 10–20 A fuse instead of its own 2 A one.
- [ ] Lower slot of the tap: the original fuse; upper slot: 2 A for the HUD.
- [ ] **Ground:** under the nearest body or dashboard frame bolt, cleaned to bare metal. Not under an airbag bolt.
- [ ] **Check:** 0 V on the wire with the ignition off, 12 V with it on. The original circuit (e.g. the cigarette lighter) works as before.

**General**

- [ ] The fuse is as close to the tap point as possible, no more than 10–15 cm away.
- [ ] The 10 kΩ resistor sits at the tap point in heat shrink, not in the box. That way a short anywhere in the wire to the box does not touch the turn signal circuit.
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
