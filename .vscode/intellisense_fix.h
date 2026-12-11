// Лише для IntelliSense (C_Cpp.default.forcedInclude у settings.json), у збірку не потрапляє.
// На macOS IntelliSense визначає __APPLE__/__MACH__ від хоста, через що esp_attr.h
// підключає <mach-o/getsect.h>. Для ESP32 (xtensa) цих макросів бути не повинно.
#pragma once
#undef __APPLE__
#undef __MACH__
#undef __APPLE_CC__
