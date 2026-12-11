#pragma once

#include <atomic>
#include <cstdint>

class TurnSignals {
public:
    static constexpr uint32_t BLINK_MS = 400;

    TurnSignals(uint8_t leftPin, uint8_t rightPin, bool activeLow = true)
        : left_{leftPin}, right_{rightPin}, activeLow_(activeLow) {}

    void begin();
    void setExternal(bool left, bool right);

    bool left();
    bool right();

private:
    struct Channel {
        uint8_t pin;
        bool wasOn = false;
        uint32_t onSince = 0;
    };

    bool isOn(uint8_t pin) const;
    bool lit(Channel &ch, bool external);

    Channel left_;
    Channel right_;
    bool activeLow_;
    std::atomic<bool> externalLeft_{false};
    std::atomic<bool> externalRight_{false};
};
