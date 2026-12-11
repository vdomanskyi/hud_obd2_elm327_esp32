#include "screen.h"

#include "u8g2_screen.h"

// Картинку видно як відображення в лобовому склі (HUD), тому її треба віддзеркалити.
// Яке саме дзеркало — залежить від того, як лежить дисплей:
//   U8G2_MIRROR          — ліво/право (верхній край дисплея до водія)
//   U8G2_MIRROR_VERTICAL — верх/низ   (верхній край дисплея до скла)
//   U8G2_R0              — без дзеркала (дивитися на дисплей напряму)
// Малювання пишеться як для звичайного екрана, U8g2 віддзеркалює сама,
// тож ліва стрілка у відображенні лишиться зліва.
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
