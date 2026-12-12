#include "elm327/ELM327.h"
#include "elm327/command_guard.h"

#include <array>

void ELM327::begin() {
    input_.begin();
}

void ELM327::connect() {
    while (!input_.tryConnect()) {
        vTaskDelay(pdMS_TO_TICKS(RETRY_MS));
    }
}

bool ELM327::init() {

    if (query("ATZ", 2000).isEmpty()) {
        return false;
    }

    query("ATE0");
    query("ATL0");
    query("ATS0");
    query("ATSP0", 5000);

    return connected();
}

bool ELM327::connected() {
    return input_.connected();
}

bool ELM327::readSpeed(int &kmh) {
    std::array<uint8_t, 1> b{};

    if (!readBytes("0D", b.data(), b.size())) {
        return false;
    }

    kmh = b[0];

    return true;
}

bool ELM327::readRpm(int &rpm) {
    std::array<uint8_t, 2> b{};

    if (!readBytes("0C", b.data(), b.size())) {
        return false;
    }

    rpm = (b[0] * 256 + b[1]) / 4;

    return true;
}


String ELM327::query(const char *cmd, uint32_t timeoutMs) {
    if (!command_guard::isAllowed(cmd)) {
        log_e("blocked command: %s", cmd);
        return "";
    }

    Stream &io = input_.stream();

    while (io.available()) {
        io.read();
    }

    io.print(cmd);
    io.print('\r');

    String resp;
    uint32_t start = millis();

    while (millis() - start < timeoutMs) {
        while (io.available()) {
            char c = io.read();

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

bool ELM327::readBytes(const char *pid, uint8_t *out, int count) {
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
