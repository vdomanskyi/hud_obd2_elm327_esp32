"""Імітує адаптер ELM327 на комп'ютері для перевірки прошивки з середовищем esp32dev (USB підхоплюється автоматично).

Запуск (pyserial є в Python від PlatformIO):
    ~/.platformio/penv/bin/python tools/elm327_sim.py /dev/cu.usbserial-10

Авто їде по колу 30 с: розгін 0 -> 120 км/год, 5 с рівно, гальмування.
"""

import sys
import time

import serial

BAUD = 38400


def car_state(t):
    t = (t * 1000) % 30000
    if t < 15000:
        speed = int(t * 120 / 15000)
    elif t < 20000:
        speed = 120
    else:
        speed = int((30000 - t) * 120 / 10000)
    in_gear = speed % 30 if speed < 120 else 29
    rpm = (800 if speed < 30 else 1500) + in_gear * 75
    return speed, rpm


class Elm327:
    def __init__(self):
        self.echo = True
        self.spaces = True
        self.start = time.time()

    def answer(self, cmd):
        if cmd.startswith("AT"):
            if cmd == "ATZ":
                self.echo, self.spaces = True, True
                return "ELM327 v1.5"
            if cmd == "ATE0":
                self.echo = False
            elif cmd == "ATE1":
                self.echo = True
            elif cmd == "ATS0":
                self.spaces = False
            elif cmd == "ATS1":
                self.spaces = True
            return "OK"

        speed, rpm = car_state(time.time() - self.start)
        if cmd == "010D":
            data = [0x41, 0x0D, speed]
        elif cmd == "010C":
            raw = rpm * 4
            data = [0x41, 0x0C, raw >> 8, raw & 0xFF]
        elif len(cmd) == 4 and cmd.startswith("01"):
            return "NO DATA"
        else:
            return "?"
        return (" " if self.spaces else "").join(f"{b:02X}" for b in data)


def main():
    if len(sys.argv) != 2:
        sys.exit("usage: elm327_sim.py <serial port>")

    port = serial.Serial()
    port.port = sys.argv[1]
    port.baudrate = BAUD
    port.timeout = 0.1
    port.dtr = False
    port.rts = False
    port.open()

    elm = Elm327()
    buf = b""
    print(f"ELM327 simulator on {port.port} @ {BAUD}. Ctrl+C to stop.")

    try:
        while True:
            buf += port.read(256)
            while b"\r" in buf:
                line, buf = buf.split(b"\r", 1)
                cmd = line.decode("ascii", "ignore").strip().replace(" ", "").upper()
                if not cmd or not cmd.isalnum():
                    continue
                resp = elm.answer(cmd)
                out = (cmd + "\r" if elm.echo else "") + resp + "\r\r>"
                port.write(out.encode("ascii"))
                print(f"{time.strftime('%H:%M:%S')}  {cmd:<6} -> {resp}")
    except KeyboardInterrupt:
        pass
    finally:
        port.close()


if __name__ == "__main__":
    main()
