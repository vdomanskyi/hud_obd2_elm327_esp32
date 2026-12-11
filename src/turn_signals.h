#pragma once

#include <cstdint>

class TurnSignals {
public:
    static constexpr uint32_t BLINK_MS = 400;

    TurnSignals(uint8_t leftPin, uint8_t rightPin, bool activeLow = true)
        : left_{leftPin}, right_{rightPin}, activeLow_(activeLow) {}

    void begin();

    bool left();
    bool right();

private:
    struct Channel {
        uint8_t pin;
        bool wasOn = false;
        uint32_t onSince = 0;
    };

    bool isOn(uint8_t pin) const;
    bool shouldShow(Channel &ch);

    Channel left_;
    Channel right_;
    bool activeLow_;
};
