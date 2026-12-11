#include "screen.h"

#include "u8g2_screen.h"

Screen &createScreen() {
    static U8G2_SSD1309_128X64_NONAME0_F_HW_I2C oled(U8G2_R0, U8X8_PIN_NONE);
    static U8g2Screen screen(oled);
    return screen;
}
