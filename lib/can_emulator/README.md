# Емулятор CAN

```cpp
#include <cstdio>
#include "can_emulator.h"

static CanEmulator can;   // обов'язково static або глобальна

extern "C" void app_main(void)
{
    can.start();
    CanFrame frame;
    while (true) {
        if (can.receive(frame, 1000)) {
            printf("ID 0x%03X, байтів: %u\n", (unsigned)frame.id, frame.dlc);
        }
    }
}
```

Формат кадрів описано в `can_emulator.h`.
