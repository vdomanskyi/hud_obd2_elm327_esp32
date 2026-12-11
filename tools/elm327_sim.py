"""Імітує адаптер ELM327 на комп'ютері: плата бере дані з USB замість Bluetooth.

Запуск (pyserial є в Python від PlatformIO):
    ~/.platformio/penv/bin/python tools/elm327_sim.py /dev/cu.usbserial-10

Клавіші:  <- / ->  лівий / правий поворотник    h  аварійка
          пробіл  вимкнути поворотники           q  вихід
"""

import argparse
import os
import random
import select
import sys
import termios
import time
import tty

import serial

BAUD = 38400
MAX_SPEED = 200
IDLE_RPM = 800
GEAR_SPEEDS = [0, 20, 40, 65, 90, 120]   # нижня межа швидкості для передач 1..6
GEAR_RATIO = [0, 110, 65, 45, 35, 28, 23]  # об/хв на 1 км/год для передач 1..6


class Car:
    """Випадкова, але плавна їзда: прискорення змінюється потроху, швидкість інтегрується."""

    def __init__(self, seed=None):
        self.rng = random.Random(seed)
        self.speed = 0.0
        self.accel = 0.0
        self.target_accel = 2.0
        self.next_change = 0.0
        self.last = time.time()
        self.left = False
        self.right = False

    def update(self):
        now = time.time()
        dt = now - self.last
        self.last = now

        if now >= self.next_change:
            self.target_accel = self.rng.choice([-8, -4, -2, 0, 0, 2, 3, 5, 8])
            self.next_change = now + self.rng.uniform(1.5, 5)

        self.accel += (self.target_accel - self.accel) * min(1.0, dt * 1.5)
        self.speed = min(MAX_SPEED, max(0.0, self.speed + self.accel * dt))

    @property
    def gear(self):
        return max(i for i, s in enumerate(GEAR_SPEEDS, 1) if self.speed >= s)

    @property
    def rpm(self):
        if self.speed < 3:
            return IDLE_RPM + self.rng.randint(-20, 20)
        base = self.speed * GEAR_RATIO[self.gear]
        return int(max(IDLE_RPM, min(7000, base + self.rng.randint(-40, 40))))


class Elm327:
    def __init__(self, car):
        self.car = car
        self.echo = True
        self.spaces = True

    def answer(self, cmd):
        if cmd.startswith("AT"):
            if cmd == "ATZ":
                self.echo, self.spaces = True, True
                return "ELM327 v1.5"
            if cmd in ("ATE0", "ATE1"):
                self.echo = cmd == "ATE1"
            elif cmd in ("ATS0", "ATS1"):
                self.spaces = cmd == "ATS1"
            return "OK"

        if cmd == "TS":
            return f"TS{int(self.car.left)}{int(self.car.right)}"

        self.car.update()
        if cmd == "010D":
            data = [0x41, 0x0D, int(self.car.speed)]
        elif cmd == "010C":
            raw = self.car.rpm * 4
            data = [0x41, 0x0C, raw >> 8, raw & 0xFF]
        elif len(cmd) == 4 and cmd.startswith("01"):
            return "NO DATA"
        else:
            return "?"
        return (" " if self.spaces else "").join(f"{b:02X}" for b in data)


class Keyboard:
    def __init__(self):
        self.fd = sys.stdin.fileno() if sys.stdin.isatty() else None
        self.saved = None

    def __enter__(self):
        if self.fd is not None:
            self.saved = termios.tcgetattr(self.fd)
            tty.setcbreak(self.fd)
        return self

    def __exit__(self, *exc):
        if self.saved is not None:
            termios.tcsetattr(self.fd, termios.TCSADRAIN, self.saved)

    def keys(self):
        if self.fd is None or not select.select([self.fd], [], [], 0)[0]:
            return []
        data = os.read(self.fd, 32).decode("utf-8", "ignore")
        data = data.replace("\x1b[D", "\0L").replace("\x1b[C", "\0R")
        out, i = [], 0
        while i < len(data):
            if data[i] == "\0":
                out.append(data[i + 1])
                i += 2
            else:
                out.append(data[i].lower())
                i += 1
        return out


def apply_key(car, key):
    if key == "L":
        car.left, car.right = not car.left, False
    elif key == "R":
        car.left, car.right = False, not car.right
    elif key == "h":
        hazard = not (car.left and car.right)
        car.left = car.right = hazard
    elif key == " ":
        car.left = car.right = False
    return key == "q"


def status(car, requests, connected):
    arrows = ("<" if car.left else " ") + " " + (">" if car.right else " ")
    link = "board connected" if connected else "waiting for board..."
    return (f"\r{arrows}  {int(car.speed):3d} km/h  {car.rpm:4d} rpm  gear {car.gear}  "
            f"| {requests:3d} req/s | {link}   ")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("port")
    parser.add_argument("--seed", type=int, help="фіксований seed для відтворюваної поїздки")
    parser.add_argument("--turn", choices=["left", "right", "hazard"], help="поворотник на старті")
    parser.add_argument("--log", action="store_true", help="друкувати кожен запит")
    args = parser.parse_args()

    car = Car(args.seed)
    car.left = args.turn in ("left", "hazard")
    car.right = args.turn in ("right", "hazard")
    elm = Elm327(car)

    port = serial.Serial()
    port.port = args.port
    port.baudrate = BAUD
    port.timeout = 0.02
    port.dtr = False
    port.rts = False
    port.open()

    print(__doc__.split("\n\n", 2)[2].rstrip())
    print(f"Port {port.port} @ {BAUD}. Board reboots when the port opens.\n")

    buf = b""
    count, rate, window, last_req = 0, 0, time.time(), 0.0
    try:
        with Keyboard() as kb:
            while True:
                if any(apply_key(car, k) for k in kb.keys()):
                    break

                buf += port.read(256)
                while b"\r" in buf:
                    line, buf = buf.split(b"\r", 1)
                    cmd = line.decode("ascii", "ignore").strip().replace(" ", "").upper()
                    if not cmd or not cmd.isalnum():
                        continue
                    resp = elm.answer(cmd)
                    port.write(((cmd + "\r" if elm.echo else "") + resp + "\r\r>").encode("ascii"))
                    count += 1
                    last_req = time.time()
                    if args.log:
                        print(f"\r{time.strftime('%H:%M:%S')}  {cmd:<6} -> {resp:<20}")

                if time.time() - window >= 1:
                    rate, count, window = count, 0, time.time()
                car.update()
                sys.stdout.write(status(car, rate, time.time() - last_req < 2))
                sys.stdout.flush()
    except KeyboardInterrupt:
        pass
    finally:
        port.close()
        print()


if __name__ == "__main__":
    main()
