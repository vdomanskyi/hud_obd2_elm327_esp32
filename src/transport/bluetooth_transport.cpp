#include "transport/bluetooth_transport.h"

#include <algorithm>

void BluetoothTransport::begin() {
    bt_.begin("ESP32-SPP", true);
}

bool BluetoothTransport::tryConnect() {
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

bool BluetoothTransport::connected() {
    return bt_.connected();
}
