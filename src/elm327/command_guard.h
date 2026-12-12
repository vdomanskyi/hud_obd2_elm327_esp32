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

}  // namespace command_guard
