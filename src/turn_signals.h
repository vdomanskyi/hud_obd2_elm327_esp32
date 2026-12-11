#pragma once

#include <cstdint>

class TurnSignals {
public:
    TurnSignals(uint8_t leftPin, uint8_t rightPin, bool activeLow = true)
        : leftPin_(leftPin), rightPin_(rightPin), activeLow_(activeLow) {}

    void begin();

    bool left() const;
    bool right() const;

private:
    bool isOn(uint8_t pin) const;

    uint8_t leftPin_;
    uint8_t rightPin_;
    bool activeLow_;
};
