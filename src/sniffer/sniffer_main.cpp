#ifdef CAN_SNIFFER

#include <Arduino.h>

#include "can_sniffer.h"
#include "elm327/command_guard.h"
#include "input/bluetooth.h"

BluetoothInput bt;
CanSniffer sniffer(bt.stream(), Serial, command_guard::isAllowedForSniffing);

void setup() {
    Serial.begin(115200);
    bt.begin();
    Serial.println("# CAN sniffer: listen only, after one read-only 0100 request at start");
}

void loop() {
    if (!bt.connected()) {
        sniffer.reset();
        Serial.println("# connecting to ELM327...");
        while (!bt.tryConnect()) {
            delay(500);
        }
        if (!sniffer.init()) {
            Serial.println("# adapter did not answer, retrying");
            delay(1000);
            return;
        }
        sniffer.printHelp();
    }

    while (Serial.available()) {
        sniffer.handleKey(static_cast<char>(Serial.read()));
    }

    sniffer.poll();
    delay(1);
}

#endif
