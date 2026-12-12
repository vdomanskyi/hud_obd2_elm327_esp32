#include "input/turn_signals.h"

#include <Arduino.h>

void TurnSignalsInput::begin() {
    pinMode(leftPin_, INPUT_PULLUP);
    pinMode(rightPin_, INPUT_PULLUP);
}

bool TurnSignalsInput::left() const {
    return isOn(leftPin_);
}

bool TurnSignalsInput::right() const {
    return isOn(rightPin_);
}

bool TurnSignalsInput::isOn(uint8_t pin) {
    return digitalRead(pin) == LOW;
}
