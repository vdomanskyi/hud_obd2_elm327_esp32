#include "u8g2_screen.h"
#include "logo.h"

#include <array>
#include <cstdio>

void U8g2Screen::begin() {
    display_.begin();
}

void U8g2Screen::drawSplash() {
    display_.clearBuffer();
    display_.drawXBMP((display_.getDisplayWidth() - LOGO_W) / 2,
                      (display_.getDisplayHeight() - LOGO_H) / 2,
                      LOGO_W, LOGO_H, logo_bits);
    display_.sendBuffer();
}

void U8g2Screen::draw(const DisplayData &data) {
    display_.clearBuffer();

    drawTurnSignals(data);
    drawRpm(data);
    drawSpeed(data);

    display_.sendBuffer();
}

void U8g2Screen::drawCentered(const char *text, int y) {
    display_.drawStr((display_.getDisplayWidth() - display_.getStrWidth(text)) / 2, y, text);
}

void U8g2Screen::drawTurnSignals(const DisplayData &data) {
    const int r = display_.getDisplayWidth() - 1;

    if (data.leftTurn) {
        drawArrow(3, +1);
    }

    if (data.rightTurn) {
        drawArrow(r - 3, -1);
    }
}

// Стрілка рядками пікселів, а не drawTriangle: U8g2 заповнює трикутник несиметрично,
// і віддзеркалена копія виходила на піксель тоншою. Так лівий і правий — точні дзеркала.
// tipX — вістря; dir = +1 стрілка вліво (тіло праворуч від вістря), -1 — вправо.
void U8g2Screen::drawArrow(int tipX, int dir) {
    constexpr int CENTER_Y = 7;
    constexpr int HEAD_HALF_H = 4;   // вістря: висота 9 px (y 3..11)
    constexpr int HEAD_LEN = 9;      // вістря: довжина від кінчика до основи
    constexpr int SHAFT_HALF_H = 1;  // древко: товщина 3 px (y 6..8)
    constexpr int SHAFT_END = 15;    // древко: до 15 px від кінчика

    for (int dy = -HEAD_HALF_H; dy <= HEAD_HALF_H; dy++) {
        const int a = dy < 0 ? -dy : dy;
        const int from = (a * HEAD_LEN + HEAD_HALF_H / 2) / HEAD_HALF_H;   // скіс вістря, з округленням
        const int to = a <= SHAFT_HALF_H ? SHAFT_END : HEAD_LEN;
        const int len = to - from + 1;
        const int x = dir > 0 ? tipX + from : tipX - to;
        display_.drawHLine(x, CENTER_Y + dy, len);
    }
}

void U8g2Screen::drawRpm(const DisplayData &data) {
    std::array<char, 12> buf{};
    const char *text = buf.data();

    if (!data.connected) {
        text = "no OBDII";
    } else if (data.rpm == NO_DATA) {
        text = " ";
    } else {
        snprintf(buf.data(), buf.size(), "%d", data.rpm);
    }

    display_.setFont(u8g2_font_6x12_tr);
    drawCentered(text, 10);
}

void U8g2Screen::drawSpeed(const DisplayData &data) {
    std::array<char, 12> buf{};
    const char *text = buf.data();

    if (data.speed == NO_DATA) {
        text = "0";
    } else {
        snprintf(buf.data(), buf.size(), "%d", data.speed);
    }

    display_.setFont(u8g2_font_logisoso42_tn);
    const int areaH = display_.getDisplayHeight() - TOP_BAR_H;
    drawCentered(text, TOP_BAR_H + (areaH + display_.getAscent()) / 2);
}
