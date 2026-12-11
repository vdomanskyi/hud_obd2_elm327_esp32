#pragma once

#include <atomic>
#include <cstdint>
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"

// Один кадр класичного CAN (11-бітний ID).
struct CanFrame {
    uint32_t id = 0;
    uint8_t dlc = 0;        // кількість байтів, 0..8
    uint8_t data[8] = {};
};

// Програмна CAN-шина з віртуальним авто. Дроти й трансивер не потрібні.
//
// Авто саме надсилає кожні 50 мс кадр 0x100 (формат вигаданий):
//   [0..1] оберти * 4, старший байт перший
//   [2]    швидкість, км/год
//   [3]    дросель, %
//   [4]    температура двигуна + 40, °C
//   [5]    пальне, %
//   [6]    0
//   [7]    лічильник кадрів
//
// І відповідає на запити OBD-II (режим 01):
//   запит    0x7DF або 0x7E0: 02 01 PID 00 00 00 00 00
//   відповідь 0x7E8:          LEN 41 PID дані...
//   PID: 00, 05, 0C, 0D, 11, 20, 2F. На інші відповіді немає.
class CanEmulator {
public:
    bool start();                                             // викликати один раз
    bool send(const CanFrame& frame, uint32_t timeoutMs = 100);
    bool receive(CanFrame& frame, uint32_t timeoutMs);        // false = нічого не прийшло
    uint32_t dropped() const { return dropped_; }             // втрачені: черга повна

private:
    static void taskEntry(void* self);
    void run();
    void step(uint32_t timeMs);
    void broadcast();
    void answer(const CanFrame& request);
    void deliver(const CanFrame& frame);

    QueueHandle_t toApp_ = nullptr;
    QueueHandle_t toCar_ = nullptr;
    std::atomic<uint32_t> dropped_{0};

    uint16_t rpm_ = 800;
    uint8_t speed_ = 0;
    uint8_t throttle_ = 0;
    int coolant_ = 20;
    uint8_t fuel_ = 75;
    uint8_t counter_ = 0;
};
