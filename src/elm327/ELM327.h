#pragma once

#include <Arduino.h>

#include "transport/transport.h"

// Протокол ELM327 поверх будь-якого транспорту (Bluetooth, USB, емулятор)
class ELM327 {
public:
    static constexpr uint32_t POLL_PERIOD_MS = 200;

    explicit ELM327(Transport &transport) : transport_(transport) {}

    void begin();
    void connect();
    bool init();
    bool connected();

    bool readSpeed(int &kmh);
    bool readRpm(int &rpm);
    bool readTurnSignals(bool &left, bool &right);

private:
    static constexpr int MAX_TIMEOUTS = 3;
    static constexpr uint32_t RETRY_MS = 500;

    String query(const char *cmd, uint32_t timeoutMs = 1000);
    bool readBytes(const char *pid, uint8_t *out, int count);

    Transport &transport_;
    int timeouts_ = 0;
    bool turnSignalsSupported_ = true;
};
