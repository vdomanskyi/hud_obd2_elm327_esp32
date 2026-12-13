#pragma once

#include <cstring>

namespace command_guard {

inline bool isHexDigit(char c) {
    return (c >= '0' && c <= '9') || (c >= 'A' && c <= 'F');
}

inline bool isAllowed(const char *cmd) {
    if (cmd == nullptr) {
        return false;
    }

    static const char *const ALLOWED[] = {"ATZ", "ATE0", "ATL0", "ATS0", "ATSP0"};
    for (const char *allowed : ALLOWED) {
        if (std::strcmp(cmd, allowed) == 0) {
            return true;
        }
    }

    return std::strlen(cmd) == 4 && cmd[0] == '0' && cmd[1] == '1' && isHexDigit(cmd[2]) && isHexDigit(cmd[3]);
}

inline bool isPrefixWithHexId(const char *cmd, const char *prefix) {
    const size_t n = std::strlen(prefix);
    if (std::strncmp(cmd, prefix, n) != 0 || std::strlen(cmd) != n + 3) {
        return false;
    }
    return isHexDigit(cmd[n]) && isHexDigit(cmd[n + 1]) && isHexDigit(cmd[n + 2]);
}

inline bool isAllowedForSniffing(const char *cmd) {
    if (isAllowed(cmd)) {
        return true;
    }
    if (cmd == nullptr) {
        return false;
    }

    static const char *const LISTEN_ONLY[] = {"ATS1", "ATH1", "ATCSM1", "ATMA", "ATAR", "ATDPN"};
    for (const char *allowed : LISTEN_ONLY) {
        if (std::strcmp(cmd, allowed) == 0) {
            return true;
        }
    }

    return isPrefixWithHexId(cmd, "ATCRA") || isPrefixWithHexId(cmd, "ATCF") || isPrefixWithHexId(cmd, "ATCM");
}

}  // namespace command_guard
