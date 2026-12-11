#pragma once

#include <U8g2lib.h>

#include "display/screen.h"

class U8g2Screen : public Screen {
public:
    explicit U8g2Screen(U8G2 &display) : display_(display) {}

    void begin() override;
    void drawSplash() override;
    void draw(const DisplayData &data) override;

private:
    static constexpr int TOP_BAR_H = 14;

    void drawCentered(const char *text, int y);
    void drawTurnSignals(const DisplayData &data);
    void drawArrow(int tipX, int dir);
    void drawRpm(const DisplayData &data);
    void drawSpeed(const DisplayData &data);

    U8G2 &display_;
};
