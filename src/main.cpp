#include <Arduino.h>
#include "obd/ELM327.h"
#include "display/screen.h"
#include "transport/transport.h"
#include "input/turn_signals.h"

constexpr uint32_t SPLASH_MS = 2000;
constexpr uint32_t FRAME_MS = 50;

constexpr uint8_t LEFT_TURN_PIN = 32;
constexpr uint8_t RIGHT_TURN_PIN = 33;

ELM327 obd2(createTransport());
QueueHandle_t displayQueue;
TurnSignals turnSignals(LEFT_TURN_PIN, RIGHT_TURN_PIN);

void OBDIITask(void * /*unused*/) {
    while (true) {
        DisplayData data{false, NO_DATA, NO_DATA, false, false};
        xQueueOverwrite(displayQueue, &data);

        obd2.connect();
        if (!obd2.init()) {
            vTaskDelay(pdMS_TO_TICKS(1000));
            continue;
        }

        while (obd2.connected()) {
            int value = 0;

            data.connected = true;
            data.speed = obd2.readSpeed(value) ? value : NO_DATA;
            data.rpm = obd2.readRpm(value) ? value : NO_DATA;
            xQueueOverwrite(displayQueue, &data);

            vTaskDelay(pdMS_TO_TICKS(ELM327::POLL_PERIOD_MS));
        }
    }
}

void displayTask(void *param) {
    Screen &scr = *static_cast<Screen *>(param);

    scr.begin();
    scr.drawSplash();

    vTaskDelay(pdMS_TO_TICKS(SPLASH_MS));

    DisplayData data{false, NO_DATA, NO_DATA, false, false};

    while (true) {
        xQueueReceive(displayQueue, &data, pdMS_TO_TICKS(FRAME_MS));
        data.leftTurn = turnSignals.left();
        data.rightTurn = turnSignals.right();

        scr.draw(data);
    }
}

void setup() {
    displayQueue = xQueueCreate(1, sizeof(DisplayData));

    obd2.begin();
    turnSignals.begin();

    xTaskCreatePinnedToCore(OBDIITask, "OBDIITask", 8192, nullptr, 1, nullptr, 1);
    xTaskCreatePinnedToCore(displayTask, "displayTask", 4096, &createScreen(), 1, nullptr, 1);
}

void loop() {
    vTaskDelay(pdMS_TO_TICKS(1000));
}
