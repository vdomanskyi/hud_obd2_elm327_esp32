#pragma once

#include <cstdint>

class TurnSignals {
public:
    static constexpr uint32_t BLINK_MS = 400;   // половина періоду мигання: 400 мс горить, 400 мс ні

    TurnSignals(uint8_t leftPin, uint8_t rightPin, bool activeLow = true)
        : left_{leftPin}, right_{rightPin}, activeLow_(activeLow) {}

    void begin();

    // Чи світити стрілку зараз. Вхід увімкнений постійно (кнопка/перемикач) — стрілка мигає сама;
    // вхід уже мигає (лампа через оптрон) — кожен спалах перезапускає фазу, тож стрілка йде синхронно з лампою.
    // Викликати з однієї задачі (зберігає стан).
    bool left();
    bool right();

private:
    struct Channel {
        uint8_t pin;
        bool wasOn = false;
        uint32_t onSince = 0;
    };

    bool isOn(uint8_t pin) const;
    bool lit(Channel &ch);

    Channel left_;
    Channel right_;
    bool activeLow_;
};
