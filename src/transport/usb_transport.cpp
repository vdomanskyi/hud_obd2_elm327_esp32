#include "transport/usb_transport.h"

bool UsbTransport::tryConnect() {
    while (Serial.available()) {
        Serial.read();
    }

    Serial.print("ATI\r");

    const uint32_t start = millis();
    while (millis() - start < PROBE_TIMEOUT_MS) {
        while (Serial.available()) {
            if (Serial.read() == '>') {
                linked_ = true;
                return true;
            }
        }
        vTaskDelay(pdMS_TO_TICKS(5));
    }

    linked_ = false;
    return false;
}
