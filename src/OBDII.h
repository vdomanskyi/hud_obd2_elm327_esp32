#pragma once

#include <Arduino.h>
#include <BluetoothSerial.h>

class OBDII {
public:
    static constexpr uint32_t POLL_PERIOD_MS = 200;

    void begin();
    void connect();
    void init();
    bool connected() const;

    bool readSpeed(int &kmh);
    bool readRpm(int &rpm);

private:
    static constexpr const char *DEVICE_NAME = "OBDII";
    static constexpr uint32_t SCAN_PERIOD_MS = 3000;
    static constexpr uint32_t SCAN_TIME_MS = 2500;

    String query(const char *cmd, uint32_t timeoutMs = 1000);
    bool readBytes(const char *pid, uint8_t *out, int count);

    BluetoothSerial bt_;
};
