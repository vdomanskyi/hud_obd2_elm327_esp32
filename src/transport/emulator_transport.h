#pragma once

#include "can_emulator.h"
#include "transport/transport.h"

// Прикидається адаптером ELM327: текстові команди перетворює на кадри CAN для CanEmulator
class EmulatorTransport : public Transport, public Stream {
public:
    void begin() override { can_.start(); }
    bool tryConnect() override { return true; }
    bool connected() override { return true; }
    Stream &stream() override { return *this; }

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
