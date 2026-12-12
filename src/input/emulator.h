#pragma once

#include <Arduino.h>

#include "can_emulator.h"

class EmulatorInput : public Stream {
public:
    void begin() { can_.start(); }
    bool tryConnect() { return true; }
    bool connected() { return true; }
    Stream &stream() { return *this; }

    int available() override;
    int read() override;
    int peek() override;
    size_t write(uint8_t c) override;

private:
    void handle(const String &cmd);
    String requestPid(uint8_t pid);
    void reply(const String &text);

    CanEmulator can_;
    String cmd_;
    String out_;
    unsigned pos_ = 0;
};
