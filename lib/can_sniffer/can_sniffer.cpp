#include "can_sniffer.h"

String CanSniffer::send(const char *cmd, uint32_t timeoutMs) {
    if (allowed_ == nullptr || !allowed_(cmd)) {
        out_.printf("# blocked: %s\n", cmd);
        return "";
    }

    while (adapter_.available()) {
        adapter_.read();
    }

    adapter_.print(cmd);
    adapter_.print('\r');

    String resp;
    uint32_t start = millis();
    while (millis() - start < timeoutMs) {
        while (adapter_.available()) {
            char c = adapter_.read();
            if (c == '>') {
                resp.trim();
                return resp;
            }
            if (c == '\r' || c == '\n') {
                if (!resp.isEmpty() && !resp.endsWith(" | ")) {
                    resp += " | ";
                }
            } else {
                resp += c;
            }
        }
        delay(2);
    }
    return "";
}

bool CanSniffer::init() {
    reset();

    if (send("ATZ", 2000).isEmpty()) {
        return false;
    }

    for (const char *cmd : {"ATE0", "ATL0", "ATS1", "ATH1", "ATCSM1", "ATSP0"}) {
        out_.printf("# %s -> %s\n", cmd, send(cmd).c_str());
    }

    out_.printf("# 0100 -> %s\n", send("0100", 8000).c_str());

    String proto = send("ATDPN");
    out_.printf("# protocol %s\n", proto.c_str());

    char p = proto.isEmpty() ? '0' : proto[proto.length() - 1];
    if (p < '6' || p > '9') {
        out_.println("# WARNING: not a CAN protocol, monitoring may show nothing");
    }
    return true;
}

void CanSniffer::reset() {
    monitoring_ = false;
    scanning_ = false;
    readingFilter_ = false;
    line_ = "";
}

void CanSniffer::stopMonitor() {
    if (!monitoring_) {
        return;
    }

    adapter_.print(' ');

    uint32_t start = millis();
    while (millis() - start < STOP_TIMEOUT_MS) {
        if (adapter_.available() && adapter_.read() == '>') {
            break;
        }
        delay(1);
    }

    monitoring_ = false;
    line_ = "";
}

void CanSniffer::startMonitor() {
    if (allowed_ == nullptr || !allowed_("ATMA")) {
        return;
    }

    while (adapter_.available()) {
        adapter_.read();
    }

    adapter_.print("ATMA\r");
    monitoring_ = true;
}

void CanSniffer::configure(std::initializer_list<const char *> cmds) {
    stopMonitor();
    for (const char *cmd : cmds) {
        out_.printf("# %s -> %s\n", cmd, send(cmd).c_str());
    }
    startMonitor();
}

void CanSniffer::startChunk() {
    char cf[8];
    snprintf(cf, sizeof(cf), "ATCF%X00", scanChunk_);
    out_.printf("# CHUNK %X00-%XFF %lu\n", scanChunk_, scanChunk_, millis());
    configure({cf, "ATCM700"});
    chunkStart_ = millis();
}

void CanSniffer::handleLine(const String &l) {
    if (l.isEmpty()) {
        return;
    }

    if (l.indexOf("BUFFER FULL") >= 0 || l.indexOf("STOPPED") >= 0 || l.indexOf("ERROR") >= 0 ||
        l.indexOf("SEARCHING") >= 0 || l.indexOf("NO DATA") >= 0 || l.indexOf('?') >= 0) {
        out_.printf("# %lu %s\n", millis(), l.c_str());
        return;
    }

    out_.printf("%lu %s\n", millis(), l.c_str());
}

void CanSniffer::pumpMonitor() {
    while (adapter_.available()) {
        char c = adapter_.read();

        if (c == '>') {
            handleLine(line_);
            line_ = "";
            monitoring_ = false;
            startMonitor();
            return;
        }

        if (c == '\r' || c == '\n') {
            handleLine(line_);
            line_ = "";
        } else {
            line_ += c;
        }
    }
}

void CanSniffer::printHelp() {
    out_.println("# keys: n/l/r/h = mark nothing/left/right/hazard");
    out_.println("#       a = monitor all IDs, s = scan 000-7FF in 8 chunks of 20 s");
    out_.println("#       f123 = only ID 0x123, p = pause, ? = help");
}

void CanSniffer::handleKey(char c) {
    if (readingFilter_) {
        if (isxdigit(c)) {
            filterId_ += static_cast<char>(toupper(c));
        }
        if (filterId_.length() == 3) {
            readingFilter_ = false;
            scanning_ = false;
            String cmd = "ATCRA" + filterId_;
            configure({"ATAR", cmd.c_str()});
        }
        return;
    }

    switch (c) {
    case 'n':
    case 'l':
    case 'r':
    case 'h':
        out_.printf("# MARK %c %lu\n", toupper(c), millis());
        break;
    case 'a':
        scanning_ = false;
        configure({"ATAR", "ATCF000", "ATCM000"});
        break;
    case 's':
        scanning_ = true;
        scanChunk_ = 0;
        startChunk();
        break;
    case 'f':
        readingFilter_ = true;
        filterId_ = "";
        break;
    case 'p':
        scanning_ = false;
        stopMonitor();
        out_.printf("# PAUSED %lu\n", millis());
        break;
    case '?':
        printHelp();
        break;
    default:
        break;
    }
}

void CanSniffer::poll() {
    if (monitoring_) {
        pumpMonitor();
    }

    if (scanning_ && millis() - chunkStart_ > SCAN_CHUNK_MS) {
        scanChunk_++;
        if (scanChunk_ >= SCAN_CHUNKS) {
            scanning_ = false;
            stopMonitor();
            out_.printf("# SCAN DONE %lu\n", millis());
        } else {
            startChunk();
        }
    }
}
