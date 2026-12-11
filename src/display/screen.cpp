#include "display/screen.h"

#include "display/u8g2_screen.h"

#define SCREEN_ROTATION U8G2_MIRROR

Screen &createScreen() {
#ifdef WOKWI
    // У Wokwi немає SSD1309; SSD1306 128x64 по I2C — найближчий аналог
    static U8G2_SSD1306_128X64_NONAME_F_HW_I2C oled(SCREEN_ROTATION, U8X8_PIN_NONE);
#else
    static U8G2_SSD1309_128X64_NONAME0_F_HW_I2C oled(SCREEN_ROTATION, U8X8_PIN_NONE);
#endif
    static U8g2Screen screen(oled);
    return screen;
}
