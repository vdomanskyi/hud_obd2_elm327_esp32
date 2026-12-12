#pragma once

#include <cstdint>

class TurnSignalsInput {
public:
    TurnSignalsInput(uint8_t leftPin, uint8_t rightPin)
        : leftPin_(leftPin), rightPin_(rightPin) {}

    void begin();

    bool left() const;
    bool right() const;

private:
    static bool isOn(uint8_t pin);

    uint8_t leftPin_;
    uint8_t rightPin_;
};
