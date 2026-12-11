#pragma once

#include <Arduino.h>

class Transport {
public:
    virtual ~Transport() = default;

    virtual void begin() = 0;
    virtual bool tryConnect() = 0;
    virtual bool connected() = 0;
    virtual Stream &stream() = 0;
};

Transport &createTransport();
