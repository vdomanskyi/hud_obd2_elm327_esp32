#include <Arduino.h>
#include "BluetoothSerial.h"

BluetoothSerial SerialBT;

constexpr const char* OBD_DEVICE_NAME = "OBDII";
constexpr const uint32_t SCAN_PERIOD_MS = 3000;
constexpr const uint32_t SCAN_TIME_MS = 2500;

void connectToOBD2() {
    bool tryConnecting = true;
    uint32_t lastScan = 0;

    while (tryConnecting) {
        if (lastScan == 0 || millis() - lastScan >= SCAN_PERIOD_MS) {
            lastScan = millis();

            auto devices = SerialBT.discover(SCAN_TIME_MS);

            auto it = std::find(devices.begin(), devices.end(), [](const BluetoothSerial::DiscoveryResult device_name) {
                return device_name.name.indexOf(OBD_DEVICE_NAME) >= 0;
            });

            if (it != devices.end()) {
                SerialBT.setPin("0000");
                SerialBT.connect(it->address);
                tryConnecting = false;
            }
        }
    }
}


void setup()
{
    SerialBT.begin("ESP32-SPP");
    SerialBT.onDisconnect(connectToOBD2);

}

void loop()
{
    static uint32_t lastScan = 0;

    if (lastScan == 0 || millis() - lastScan >= SCAN_PERIOD_MS) {
        lastScan = millis();
        // scanDevices();   // блокує ~2.5 с
    }

    // while (SerialBT.available()) {
    //     const int c = SerialBT.read();

    //     Serial.write(c);
    //     SerialBT.write(c);
    // }
}
