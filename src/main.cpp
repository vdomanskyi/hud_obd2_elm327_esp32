#ifndef CAN_SNIFFER

#include <Arduino.h>

#include "display/screen.h"
#include "elm327/ELM327.h"
#include "input/turn_signals.h"

constexpr uint32_t SPLASH_MS = 2000;
constexpr uint32_t FRAME_MS = 50;

constexpr uint8_t LEFT_TURN_PIN = 32;
constexpr uint8_t RIGHT_TURN_PIN = 33;

OBD2Input obd2Input;
TurnSignalsInput turnSignals(LEFT_TURN_PIN, RIGHT_TURN_PIN);

ELM327 elm327(obd2Input);
QueueHandle_t displayDataQueue{};

void OBD2Task(void *) {
    while (true) {
        DisplayData data{false, NO_DATA, NO_DATA, false, false};
        xQueueOverwrite(displayDataQueue, &data);

        elm327.connect();

        if (!elm327.init()) {
            vTaskDelay(pdMS_TO_TICKS(1000));
            continue;
        }

        while (elm327.connected()) {
            int value = 0;

            data.connected = true;
            data.speed = elm327.readSpeed(value) ? value : NO_DATA;
            data.rpm = elm327.readRpm(value) ? value : NO_DATA;
            xQueueOverwrite(displayDataQueue, &data);

            vTaskDelay(pdMS_TO_TICKS(ELM327::POLL_PERIOD_MS));
        }
    }
}

void displayTask(void *param) {
    Screen &scrn = *static_cast<Screen *>(param);

    scrn.begin();
    scrn.drawSplash();

    vTaskDelay(pdMS_TO_TICKS(SPLASH_MS));

    DisplayData data{false, NO_DATA, NO_DATA, false, false};

    while (true) {
        xQueueReceive(displayDataQueue, &data, pdMS_TO_TICKS(FRAME_MS));

        data.leftTurn = turnSignals.left();
        data.rightTurn = turnSignals.right();

        scrn.draw(data);
    }
}

void setup() {
    displayDataQueue = xQueueCreate(1, sizeof(DisplayData));

    elm327.begin();
    turnSignals.begin();

    xTaskCreatePinnedToCore(OBD2Task, "OBD2Task", 8192, nullptr, 1, nullptr, 1);
    xTaskCreatePinnedToCore(displayTask, "displayTask", 4096, &createScreen(), 1, nullptr, 1);
}

void loop() {
    vTaskDelay(pdMS_TO_TICKS(1000));
}

#endif
