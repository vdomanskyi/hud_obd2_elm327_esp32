#pragma once

constexpr int NO_DATA = -999;

struct DisplayData {
    bool connected;
    int speed;
    int rpm;
    bool leftTurn;
    bool rightTurn;
};

class Screen {
public:
    virtual ~Screen() = default;

    virtual void begin() = 0;
    virtual void drawSplash() = 0;
    virtual void draw(const DisplayData &data) = 0;
};

Screen &createScreen();
