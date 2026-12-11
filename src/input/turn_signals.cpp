#include "input/turn_signals.h"

#include <Arduino.h>

void TurnSignals::begin() {
    pinMode(left_.pin, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
    pinMode(right_.pin, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
}

void TurnSignals::setExternal(bool left, bool right) {
    externalLeft_ = left;
    externalRight_ = right;
}

bool TurnSignals::left() {
    return lit(left_, externalLeft_);
}

bool TurnSignals::right() {
    return lit(right_, externalRight_);
}

bool TurnSignals::isOn(uint8_t pin) const {
    const bool high = digitalRead(pin) == HIGH;
    return activeLow_ ? !high : high;
}

bool TurnSignals::lit(Channel &ch, bool external) {
    const bool on = isOn(ch.pin) || external;
    const uint32_t now = millis();

    if (on && !ch.wasOn) {
        ch.onSince = now;
    }

    ch.wasOn = on;

    return on && (now - ch.onSince) % (2 * BLINK_MS) < BLINK_MS;
}
