#include "OBDII.h"

#include <algorithm>
#include <array>

void OBDII::begin() {
    bt_.begin("ESP32-SPP", true);
}

void OBDII::connect() {
    while (!bt_.connected()) {
        auto devices = bt_.discover(SCAN_TIME_MS);
        auto it = std::find_if(devices.begin(), devices.end(),
            [](const BluetoothSerial::DiscoveryResult &d) {
                return d.name.indexOf(DEVICE_NAME) >= 0;
            });

        if (it != devices.end()) {
            bt_.setPin("0000");
            bt_.connect(it->address);
        } else {
            vTaskDelay(pdMS_TO_TICKS(SCAN_PERIOD_MS - SCAN_TIME_MS));
        }
    }
}

void OBDII::init() {
    query("ATZ", 2000);      // скидання адаптера (~1 с)
    query("ATE0");           // вимкнути луну команд
    query("ATL0");           // без переносів рядків
    query("ATS0");           // без пробілів у відповідях
    query("ATSP0", 5000);    // автовибір протоколу авто
}

bool OBDII::connected() const {
    return bt_.connected();
}

bool OBDII::readSpeed(int &kmh) {
    std::array<uint8_t, 1> b{};

    if (!readBytes("0D", b.data(), b.size())) {
        return false;
    }

    kmh = b[0];

    return true;
}

bool OBDII::readRpm(int &rpm) {
    std::array<uint8_t, 2> b{};

    if (!readBytes("0C", b.data(), b.size())) {
        return false;
    }

    rpm = (b[0] * 256 + b[1]) / 4;

    return true;
}

String OBDII::query(const char *cmd, uint32_t timeoutMs) {
    while (bt_.available()) {
        bt_.read();
    }

    bt_.print(cmd);
    bt_.print('\r');

    String resp;
    uint32_t start = millis();

    while (millis() - start < timeoutMs) {
        while (bt_.available()) {
            char c = bt_.read();
            if (c == '>') {
                return resp;
            }
            if (c != '\r' && c != '\n' && c != ' ') {
                resp += c;
            }
        }
        vTaskDelay(pdMS_TO_TICKS(5));
    }

    return "";
}

bool OBDII::readBytes(const char *pid, uint8_t *out, int count) {
    String resp = query((String("01") + pid).c_str());
    int i = resp.indexOf(String("41") + pid);
    if (i < 0 || resp.length() < (unsigned)(i + 4 + count * 2)) {
        return false;
    }
    for (int k = 0; k < count; k++) {
        int pos = i + 4 + k * 2;
        out[k] = strtol(resp.substring(pos, pos + 2).c_str(), nullptr, 16);
    }
    return true;
}
