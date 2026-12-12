#include "input/bluetooth.h"

#include <algorithm>

void BluetoothInput::begin() {
    bt_.begin("ESP32-SPP", true);
}

bool BluetoothInput::tryConnect() {
    if (bt_.connected()) {
        return true;
    }

    auto devices = bt_.discover(SCAN_TIME_MS);
    auto it = std::find_if(devices.begin(), devices.end(),
        [](const BluetoothSerial::DiscoveryResult &d) {
            return d.name.indexOf(DEVICE_NAME) >= 0;
        });

    if (it != devices.end()) {
        bt_.setPin(PIN);
        bt_.connect(it->address);
    }

    return bt_.connected();
}

bool BluetoothInput::connected() {
    return bt_.connected();
}
