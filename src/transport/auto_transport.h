#pragma once

#include "transport/bluetooth_transport.h"
#include "transport/usb_transport.h"

class AutoTransport : public Transport {
public:
    void begin() override;
    bool tryConnect() override;
    bool connected() override;
    Stream &stream() override;

private:
    UsbTransport usb_;
    BluetoothTransport bt_;
    Transport *active_ = &usb_;
};
