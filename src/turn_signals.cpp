#include "turn_signals.h"

#include <Arduino.h>

void TurnSignals::begin() {
    pinMode(leftPin_, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
    pinMode(rightPin_, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
}

bool TurnSignals::left() const {
    return isOn(leftPin_);
}

bool TurnSignals::right() const {
    return isOn(rightPin_);
}

bool TurnSignals::isOn(uint8_t pin) const {
    const bool high = digitalRead(pin) == HIGH;
    return activeLow_ ? !high : high;
}
