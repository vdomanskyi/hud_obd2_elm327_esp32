#pragma once

#include <BluetoothSerial.h>

class BluetoothInput {
public:
    void begin();
    bool tryConnect();
    bool connected();
    Stream &stream() { return bt_; }

private:
    static constexpr const char *DEVICE_NAME = "OBD2";
    static constexpr const char *PIN = "0000";
    static constexpr uint32_t SCAN_TIME_MS = 2500;

    BluetoothSerial bt_;
};
