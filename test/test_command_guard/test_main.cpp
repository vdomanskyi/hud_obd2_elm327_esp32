#include <unity.h>

#include "elm327/command_guard.h"

using command_guard::isAllowed;

void setUp() {}
void tearDown() {}

void test_allows_adapter_setup() {
    TEST_ASSERT_TRUE(isAllowed("ATZ"));
    TEST_ASSERT_TRUE(isAllowed("ATE0"));
    TEST_ASSERT_TRUE(isAllowed("ATL0"));
    TEST_ASSERT_TRUE(isAllowed("ATS0"));
    TEST_ASSERT_TRUE(isAllowed("ATSP0"));
}

void test_allows_mode_01_reads() {
    TEST_ASSERT_TRUE(isAllowed("010D"));
    TEST_ASSERT_TRUE(isAllowed("010C"));
    TEST_ASSERT_TRUE(isAllowed("0100"));
    TEST_ASSERT_TRUE(isAllowed("01FF"));
}

void test_blocks_writes_and_control() {
    TEST_ASSERT_FALSE(isAllowed("04"));          // стерти помилки
    TEST_ASSERT_FALSE(isAllowed("0400"));
    TEST_ASSERT_FALSE(isAllowed("0801"));        // керування системами
    TEST_ASSERT_FALSE(isAllowed("2EF190AA"));    // UDS запис даних
    TEST_ASSERT_FALSE(isAllowed("2F0101"));      // UDS керування входами/виходами
    TEST_ASSERT_FALSE(isAllowed("3101FF00"));    // UDS запуск процедур
    TEST_ASSERT_FALSE(isAllowed("1001"));        // зміна діагностичної сесії
    TEST_ASSERT_FALSE(isAllowed("1101"));        // перезавантаження ЕБУ
    TEST_ASSERT_FALSE(isAllowed("3E00"));
}

void test_blocks_raw_can_and_risky_at() {
    TEST_ASSERT_FALSE(isAllowed("ATSH7E0"));     // заголовок для довільних кадрів
    TEST_ASSERT_FALSE(isAllowed("ATCRA7E8"));
    TEST_ASSERT_FALSE(isAllowed("ATMA"));
    TEST_ASSERT_FALSE(isAllowed("ATPP0CSV00"));  // програмовані параметри адаптера
    TEST_ASSERT_FALSE(isAllowed("ATWS"));
    TEST_ASSERT_FALSE(isAllowed("ATI"));
    TEST_ASSERT_FALSE(isAllowed("TS"));
    TEST_ASSERT_FALSE(isAllowed("STPX H:7E0, D:2E"));
}

void test_blocks_malformed() {
    TEST_ASSERT_FALSE(isAllowed(nullptr));
    TEST_ASSERT_FALSE(isAllowed(""));
    TEST_ASSERT_FALSE(isAllowed("01"));
    TEST_ASSERT_FALSE(isAllowed("010D1"));       // зайвий байт після PID
    TEST_ASSERT_FALSE(isAllowed("010D\r04"));    // друга команда в тому ж рядку
    TEST_ASSERT_FALSE(isAllowed("010d"));
    TEST_ASSERT_FALSE(isAllowed("01G0"));
    TEST_ASSERT_FALSE(isAllowed("ATZ "));
    TEST_ASSERT_FALSE(isAllowed("atz"));
}

void test_sniffer_allows_listen_only() {
    using command_guard::isAllowedForSniffing;
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATZ"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("0100"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATS1"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATH1"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATCSM1"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATMA"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATAR"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATDPN"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATCRA35A"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATCF500"));
    TEST_ASSERT_TRUE(isAllowedForSniffing("ATCM700"));
}

void test_sniffer_blocks_writes() {
    using command_guard::isAllowedForSniffing;
    TEST_ASSERT_FALSE(isAllowedForSniffing(nullptr));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATSH7E0"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATCSM0"));   // вимкнути тихий режим
    TEST_ASSERT_FALSE(isAllowedForSniffing("0400"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("2EF190AA"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATMA\r04"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATCRA7E"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATCRA7E80"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATCRA7e8"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATCF1FFFFFFF"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("ATPP0CSV00"));
    TEST_ASSERT_FALSE(isAllowedForSniffing("STPX H:7E0, D:2E"));
}

int main() {
    UNITY_BEGIN();
    RUN_TEST(test_sniffer_allows_listen_only);
    RUN_TEST(test_sniffer_blocks_writes);
    RUN_TEST(test_allows_adapter_setup);
    RUN_TEST(test_allows_mode_01_reads);
    RUN_TEST(test_blocks_writes_and_control);
    RUN_TEST(test_blocks_raw_can_and_risky_at);
    RUN_TEST(test_blocks_malformed);
    return UNITY_END();
}
