#pragma once

#include <BluetoothSerial.h>

#include "transport/transport.h"

class BluetoothTransport : public Transport {
public:
    void begin() override;
    bool tryConnect() override;
    bool connected() override;
    Stream &stream() override { return bt_; }

private:
    static constexpr const char *DEVICE_NAME = "OBDII";
    static constexpr const char *PIN = "0000";
    static constexpr uint32_t SCAN_TIME_MS = 2500;

    BluetoothSerial bt_;
};
