#pragma once

#include <Arduino.h>

#include <initializer_list>

class CanSniffer {
public:
    using Guard = bool (*)(const char *);

    CanSniffer(Stream &adapter, Print &out, Guard allowed)
        : adapter_(adapter), out_(out), allowed_(allowed) {}

    bool init();
    void handleKey(char c);
    void poll();
    void reset();
    void printHelp();

private:
    static constexpr uint32_t SCAN_CHUNK_MS = 20000;
    static constexpr int SCAN_CHUNKS = 8;
    static constexpr uint32_t STOP_TIMEOUT_MS = 1000;

    String send(const char *cmd, uint32_t timeoutMs = 1000);
    void stopMonitor();
    void startMonitor();
    void configure(std::initializer_list<const char *> cmds);
    void startChunk();
    void handleLine(const String &l);
    void pumpMonitor();

    Stream &adapter_;
    Print &out_;
    Guard allowed_;

    String line_;
    bool monitoring_ = false;
    bool scanning_ = false;
    int scanChunk_ = 0;
    uint32_t chunkStart_ = 0;
    String filterId_;
    bool readingFilter_ = false;
};
