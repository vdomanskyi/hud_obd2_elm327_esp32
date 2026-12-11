#include "can_emulator.h"
#include "freertos/task.h"

namespace {
constexpr uint32_t PERIOD_MS = 50;
constexpr UBaseType_t QUEUE_LEN = 32;
}

bool CanEmulator::start()
{
    if (toApp_) return false;

    toApp_ = xQueueCreate(QUEUE_LEN, sizeof(CanFrame));
    toCar_ = xQueueCreate(QUEUE_LEN, sizeof(CanFrame));
    if (toApp_ && toCar_ &&
        xTaskCreate(taskEntry, "can_emulator", 4096, this, 5, nullptr) == pdPASS) {
        return true;
    }

    if (toApp_) vQueueDelete(toApp_);
    if (toCar_) vQueueDelete(toCar_);
    toApp_ = toCar_ = nullptr;
    return false;
}

bool CanEmulator::send(const CanFrame& frame, uint32_t timeoutMs)
{
    if (!toCar_ || frame.dlc > 8 || frame.id > 0x7FF) return false;
    return xQueueSend(toCar_, &frame, pdMS_TO_TICKS(timeoutMs)) == pdTRUE;
}

bool CanEmulator::receive(CanFrame& frame, uint32_t timeoutMs)
{
    if (!toApp_) return false;
    return xQueueReceive(toApp_, &frame, pdMS_TO_TICKS(timeoutMs)) == pdTRUE;
}

void CanEmulator::taskEntry(void* self)
{
    static_cast<CanEmulator*>(self)->run();
}

void CanEmulator::run()
{
    const TickType_t period = pdMS_TO_TICKS(PERIOD_MS);
    TickType_t next = xTaskGetTickCount();
    uint32_t timeMs = 0;

    while (true) {
        step(timeMs);
        broadcast();
        timeMs += PERIOD_MS;
        next += period;

        // До наступного кадру відповідаємо на запити.
        while (true) {
            const int32_t left = static_cast<int32_t>(next - xTaskGetTickCount());
            CanFrame request;
            if (left <= 0 || xQueueReceive(toCar_, &request, left) != pdTRUE) break;
            answer(request);
        }
    }
}

// Цикл 30 с: розгін 15 с, рівно 5 с, гальмування 10 с.
void CanEmulator::step(uint32_t timeMs)
{
    const uint32_t t = timeMs % 30000;
    if (t < 15000) {
        speed_ = t * 120 / 15000;
        throttle_ = 60;
    } else if (t < 20000) {
        speed_ = 120;
        throttle_ = 20;
    } else {
        speed_ = (30000 - t) * 120 / 10000;
        throttle_ = 0;
    }

    // Передача перемикається кожні 30 км/год.
    const uint32_t inGear = speed_ < 120 ? speed_ % 30 : 29;
    rpm_ = (speed_ < 30 ? 800 : 1500) + inGear * 75;

    coolant_ = timeMs < 140000 ? 20 + static_cast<int>(timeMs / 2000) : 90;
    if (timeMs > 0 && timeMs % 60000 == 0 && fuel_ > 0) --fuel_;
}

void CanEmulator::broadcast()
{
    const uint16_t raw = rpm_ * 4;
    CanFrame f;
    f.id = 0x100;
    f.dlc = 8;
    f.data[0] = raw >> 8;
    f.data[1] = raw & 0xFF;
    f.data[2] = speed_;
    f.data[3] = throttle_;
    f.data[4] = coolant_ + 40;
    f.data[5] = fuel_;
    f.data[7] = counter_++;
    deliver(f);
}

void CanEmulator::answer(const CanFrame& q)
{
    if ((q.id != 0x7DF && q.id != 0x7E0) || q.dlc < 3) return;
    if (q.data[0] != 2 || q.data[1] != 0x01) return;

    CanFrame f;
    f.id = 0x7E8;
    f.dlc = 8;
    f.data[1] = 0x41;
    f.data[2] = q.data[2];
    uint8_t* d = &f.data[3];
    uint8_t n = 1;
    const uint16_t raw = rpm_ * 4;

    switch (q.data[2]) {
    case 0x00: d[0] = 0x08; d[1] = 0x18; d[2] = 0x80; d[3] = 0x01; n = 4; break;
    case 0x20: d[0] = 0x00; d[1] = 0x02; d[2] = 0x00; d[3] = 0x00; n = 4; break;
    case 0x05: d[0] = coolant_ + 40; break;
    case 0x0C: d[0] = raw >> 8; d[1] = raw & 0xFF; n = 2; break;
    case 0x0D: d[0] = speed_; break;
    case 0x11: d[0] = throttle_ * 255 / 100; break;
    case 0x2F: d[0] = fuel_ * 255 / 100; break;
    default: return;
    }
    f.data[0] = 2 + n;
    deliver(f);
}

void CanEmulator::deliver(const CanFrame& frame)
{
    if (xQueueSend(toApp_, &frame, 0) != pdTRUE) ++dropped_;
}
