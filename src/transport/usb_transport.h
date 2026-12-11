#pragma once

#include "transport/transport.h"

class UsbTransport : public Transport {
public:
    static constexpr uint32_t BAUD = 38400;

    void begin() override { Serial.begin(BAUD); }
    bool tryConnect() override;
    bool connected() override { return linked_; }
    Stream &stream() override { return Serial; }

private:
    static constexpr uint32_t PROBE_TIMEOUT_MS = 500;

    bool linked_ = false;
};
