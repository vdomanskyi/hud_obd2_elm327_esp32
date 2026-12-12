#pragma once

#include <Arduino.h>

#ifdef WOKWI
#include "input/emulator.h"
using OBD2Input = EmulatorInput;
#else
#include "input/bluetooth.h"
using OBD2Input = BluetoothInput;
#endif

class ELM327 {
public:
    static constexpr uint32_t POLL_PERIOD_MS = 200;

    explicit ELM327(OBD2Input &input) : input_(input) {}

    void begin();
    void connect();
    bool init();
    bool connected();

    bool readSpeed(int &kmh);
    bool readRpm(int &rpm);

private:
    static constexpr uint32_t RETRY_MS = 500;

    String query(const char *cmd, uint32_t timeoutMs = 1000);
    bool readBytes(const char *pid, uint8_t *out, int count);

    OBD2Input &input_;
};
