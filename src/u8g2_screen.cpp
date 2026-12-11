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
        display_.drawTriangle(3, 7, 12, 3, 12, 11);
    }

    if (data.rightTurn) {
        display_.drawTriangle(r - 3, 7, r - 12, 3, r - 12, 11);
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
