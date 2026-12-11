#include "transport/auto_transport.h"

void AutoTransport::begin() {
    usb_.begin();
    bt_.begin();
}

bool AutoTransport::tryConnect() {
    if (usb_.tryConnect()) {
        active_ = &usb_;
        return true;
    }

    if (bt_.tryConnect()) {
        active_ = &bt_;
        return true;
    }

    return false;
}

bool AutoTransport::connected() {
    return active_->connected();
}

Stream &AutoTransport::stream() {
    return active_->stream();
}
