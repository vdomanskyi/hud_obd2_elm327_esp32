#include "transport/emulator_transport.h"

namespace {
constexpr uint32_t OBD_REQUEST_ID = 0x7DF;
constexpr uint32_t OBD_RESPONSE_ID = 0x7E8;
constexpr uint32_t RESPONSE_TIMEOUT_MS = 200;
}

int EmulatorTransport::available() {
    return static_cast<int>(out_.length() - pos_);
}

int EmulatorTransport::read() {
    if (pos_ >= out_.length()) {
        return -1;
    }
    return static_cast<uint8_t>(out_[pos_++]);
}

int EmulatorTransport::peek() {
    if (pos_ >= out_.length()) {
        return -1;
    }
    return static_cast<uint8_t>(out_[pos_]);
}

size_t EmulatorTransport::write(uint8_t c) {
    if (c == '\r') {
        handle(cmd_);
        cmd_ = "";
    } else if (c != '\n' && c != ' ') {
        cmd_ += static_cast<char>(toupper(c));
    }
    return 1;
}

void EmulatorTransport::handle(const String &cmd) {
    if (cmd.startsWith("AT")) {
        reply(cmd == "ATZ" ? "ELM327 v1.5" : "OK");
    } else if (cmd.length() == 4 && cmd.startsWith("01")) {
        reply(requestPid(static_cast<uint8_t>(strtol(cmd.substring(2).c_str(), nullptr, 16))));
    } else {
        reply("?");
    }
}

String EmulatorTransport::requestPid(uint8_t pid) {
    CanFrame frame;
    while (can_.receive(frame, 0)) {
    }

    CanFrame request;
    request.id = OBD_REQUEST_ID;
    request.dlc = 8;
    request.data[0] = 2;
    request.data[1] = 0x01;
    request.data[2] = pid;
    if (!can_.send(request)) {
        return "CAN ERROR";
    }

    const uint32_t start = millis();
    while (millis() - start < RESPONSE_TIMEOUT_MS) {
        if (!can_.receive(frame, 20) || frame.id != OBD_RESPONSE_ID || frame.data[2] != pid) {
            continue;
        }

        String hex;
        char byte[3];
        for (int i = 1; i <= frame.data[0] && i < 8; i++) {
            snprintf(byte, sizeof(byte), "%02X", frame.data[i]);
            hex += byte;
        }
        return hex;
    }
    return "NO DATA";
}

void EmulatorTransport::reply(const String &text) {
    out_ = out_.substring(pos_) + text + "\r\r>";
    pos_ = 0;
}
