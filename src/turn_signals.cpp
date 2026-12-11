#include "turn_signals.h"

#include <Arduino.h>

void TurnSignals::begin() {
    pinMode(left_.pin, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
    pinMode(right_.pin, activeLow_ ? INPUT_PULLUP : INPUT_PULLDOWN);
}

bool TurnSignals::left() {
    return lit(left_);
}

bool TurnSignals::right() {
    return lit(right_);
}

bool TurnSignals::isOn(uint8_t pin) const {
    const bool high = digitalRead(pin) == HIGH;
    return activeLow_ ? !high : high;
}

bool TurnSignals::lit(Channel &ch) {
    const bool on = isOn(ch.pin);
    const uint32_t now = millis();

    if (on && !ch.wasOn) {
        ch.onSince = now;   // фаза мигання починається з моменту ввімкнення
    }
    ch.wasOn = on;

    return on && (now - ch.onSince) % (2 * BLINK_MS) < BLINK_MS;
}
