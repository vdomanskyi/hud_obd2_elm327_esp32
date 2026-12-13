#ifdef CAN_SNIFFER

#include <Arduino.h>

#include <initializer_list>

#include "elm327/command_guard.h"
#include "input/bluetooth.h"

namespace {

constexpr uint32_t SCAN_CHUNK_MS = 20000;
constexpr int SCAN_CHUNKS = 8;
constexpr uint32_t STOP_TIMEOUT_MS = 1000;

BluetoothInput bt;

String line;
bool monitoring = false;
bool scanning = false;
int scanChunk = 0;
uint32_t chunkStart = 0;
String filterId;
bool readingFilter = false;

String send(const char *cmd, uint32_t timeoutMs = 1000) {
    if (!command_guard::isAllowedForSniffing(cmd)) {
        Serial.printf("# blocked: %s\n", cmd);
        return "";
    }

    Stream &io = bt.stream();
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

void stopMonitor() {
    if (!monitoring) {
        return;
    }

    Stream &io = bt.stream();
    io.print(' ');

    uint32_t start = millis();
    while (millis() - start < STOP_TIMEOUT_MS) {
        if (io.available() && io.read() == '>') {
            break;
        }
        delay(1);
    }

    monitoring = false;
    line = "";
}

void startMonitor() {
    if (!command_guard::isAllowedForSniffing("ATMA")) {
        return;
    }

    Stream &io = bt.stream();
    while (io.available()) {
        io.read();
    }

    io.print("ATMA\r");
    monitoring = true;
}

void configure(std::initializer_list<const char *> cmds) {
    stopMonitor();
    for (const char *cmd : cmds) {
        Serial.printf("# %s -> %s\n", cmd, send(cmd).c_str());
    }
    startMonitor();
}

void startChunk() {
    char cf[8];
    snprintf(cf, sizeof(cf), "ATCF%X00", scanChunk);
    Serial.printf("# CHUNK %X00-%XFF %lu\n", scanChunk, scanChunk, millis());
    configure({cf, "ATCM700"});
    chunkStart = millis();
}

void handleFrameLine(const String &l) {
    if (l.isEmpty()) {
        return;
    }

    if (l.indexOf("BUFFER FULL") >= 0 || l.indexOf("STOPPED") >= 0 || l.indexOf("ERROR") >= 0 ||
        l.indexOf("SEARCHING") >= 0 || l.indexOf("NO DATA") >= 0 || l.indexOf('?') >= 0) {
        Serial.printf("# %lu %s\n", millis(), l.c_str());
        return;
    }

    Serial.printf("%lu %s\n", millis(), l.c_str());
}

void pumpMonitor() {
    Stream &io = bt.stream();

    while (io.available()) {
        char c = io.read();

        if (c == '>') {
            handleFrameLine(line);
            line = "";
            monitoring = false;
            startMonitor();
            return;
        }

        if (c == '\r' || c == '\n') {
            handleFrameLine(line);
            line = "";
        } else {
            line += c;
        }
    }
}

void printHelp() {
    Serial.println("# keys: n/l/r/h = mark nothing/left/right/hazard");
    Serial.println("#       a = monitor all IDs, s = scan 000-7FF in 8 chunks of 20 s");
    Serial.println("#       f123 = only ID 0x123, p = pause, ? = help");
}

void handleKey(char c) {
    if (readingFilter) {
        if (isxdigit(c)) {
            filterId += static_cast<char>(toupper(c));
        }
        if (filterId.length() == 3) {
            readingFilter = false;
            scanning = false;
            String cmd = "ATCRA" + filterId;
            configure({"ATAR", cmd.c_str()});
        }
        return;
    }

    switch (c) {
    case 'n': case 'l': case 'r': case 'h':
        Serial.printf("# MARK %c %lu\n", toupper(c), millis());
        break;
    case 'a':
        scanning = false;
        configure({"ATAR", "ATCF000", "ATCM000"});
        break;
    case 's':
        scanning = true;
        scanChunk = 0;
        startChunk();
        break;
    case 'f':
        readingFilter = true;
        filterId = "";
        break;
    case 'p':
        scanning = false;
        stopMonitor();
        Serial.printf("# PAUSED %lu\n", millis());
        break;
    case '?':
        printHelp();
        break;
    default:
        break;
    }
}

bool initAdapter() {
    if (send("ATZ", 2000).isEmpty()) {
        return false;
    }

    const char *setup[] = {"ATE0", "ATL0", "ATS1", "ATH1", "ATCSM1", "ATSP0"};
    for (const char *cmd : setup) {
        Serial.printf("# %s -> %s\n", cmd, send(cmd).c_str());
    }

    Serial.printf("# 0100 -> %s\n", send("0100", 8000).c_str());

    String proto = send("ATDPN");
    Serial.printf("# protocol %s\n", proto.c_str());

    char p = proto.isEmpty() ? '0' : proto[proto.length() - 1];
    if (p < '6' || p > '9') {
        Serial.println("# WARNING: not a CAN protocol, monitoring may show nothing");
    }

    return bt.connected();
}

}  // namespace

void setup() {
    Serial.begin(115200);
    bt.begin();
    Serial.println("# CAN sniffer: listen only, nothing is sent to the car");
}

void loop() {
    if (!bt.connected()) {
        monitoring = false;
        scanning = false;
        Serial.println("# connecting to ELM327...");
        while (!bt.tryConnect()) {
            delay(500);
        }
        if (!initAdapter()) {
            Serial.println("# adapter did not answer, retrying");
            delay(1000);
            return;
        }
        printHelp();
    }

    while (Serial.available()) {
        handleKey(static_cast<char>(Serial.read()));
    }

    if (monitoring) {
        pumpMonitor();
    }

    if (scanning && millis() - chunkStart > SCAN_CHUNK_MS) {
        scanChunk++;
        if (scanChunk >= SCAN_CHUNKS) {
            scanning = false;
            stopMonitor();
            Serial.printf("# SCAN DONE %lu\n", millis());
        } else {
            startChunk();
        }
    }

    delay(1);
}

#endif
