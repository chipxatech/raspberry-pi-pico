/**
 * @file main.c
 * @brief Raspberry Pi Pico / RP2040 LED Blink Firmware
 * @company CONG TY TNHH CONG NGHE CHIPXA
 * @tax_code 0111399950
 * @author Hoang Tien Son
 * @phone 0971399950
 * @address Dong Lu - Hung Dao - Ha Noi - Viet Nam
 * @date 2026-08-25
 * 
 * Hardware:
 *  - Microcontroller: RP2040 (Raspberry Pi Pico / Type-C clones)
 *  - Default Builtin LED: GPIO 25
 *  - Flash Interface: USB Type-C (BOOTSEL -> UF2)
 *  - Serial Debug: USB CDC (115200 baud) & UART0 (GP0 TX / GP1 RX)
 */

#include <stdio.h>
#include <stdbool.h>
#include "pico/stdlib.h"
#include "hardware/clocks.h"

// Define LED Pin: Raspberry Pi Pico onboard LED is connected to GPIO 25
#ifndef LED_PIN
#ifdef PICO_DEFAULT_LED_PIN
#define LED_PIN PICO_DEFAULT_LED_PIN
#else
#define LED_PIN 25
#endif
#endif

// Blink interval in milliseconds (500 ms ON, 500 ms OFF)
#define BLINK_INTERVAL_MS 500

/**
 * @brief Initialize all board peripherals and GPIOs
 */
static void board_init(void) {
    // Initialize standard I/O (USB CDC Serial + UART)
    stdio_init_all();

    // Initialize Builtin LED GPIO
    gpio_init(LED_PIN);
    gpio_set_dir(LED_PIN, GPIO_OUT);
    gpio_put(LED_PIN, 0); // Start with LED OFF
}

/**
 * @brief Print system startup information via Serial
 */
static void print_banner(void) {
    printf("\r\n=======================================================\r\n");
    printf("   CONG TY TNHH CONG NGHE CHIPXA - CHIPXA CO., LTD\r\n");
    printf("   MST: 0111399950 | Hotline: 0971399950\r\n");
    printf("   Dia chi: Dong Lu - Hung Dao - Ha Noi - Viet Nam\r\n");
    printf("   Tac gia: Hoang Tien Son\r\n");
    printf("   Project: Raspberry Pi Pico (RP2040) LED Blink\r\n");
    printf("=======================================================\r\n");
    printf(" [INFO] System Clock    : %lu MHz\r\n", clock_get_hz(clk_sys) / 1000000);
    printf(" [INFO] Builtin LED Pin : GPIO %d\r\n", LED_PIN);
    printf(" [INFO] Blink Interval  : %d ms\r\n", BLINK_INTERVAL_MS);
    printf(" [INFO] Flash Interface : USB Type-C BOOTSEL (UF2)\r\n");
    printf(" [INFO] Status          : Running firmware loop...\r\n");
    printf("-------------------------------------------------------\r\n\r\n");
}

/**
 * @brief Main entry point
 */
int main(void) {
    // 1. Hardware & Peripheral Initialization
    board_init();

    // Small delay to allow USB CDC enumeration if monitor is connected
    sleep_ms(1000);
    print_banner();

    bool led_state = false;
    uint32_t toggle_count = 0;

    // 2. Superloop: 500 ms LED Toggle
    while (true) {
        // Toggle LED state
        led_state = !led_state;
        gpio_put(LED_PIN, led_state);
        toggle_count++;

        // Log heartbeat status periodically
        if (toggle_count % 2 == 0) {
            uint32_t uptime_sec = (toggle_count * BLINK_INTERVAL_MS) / 1000;
            printf("[HEARTBEAT] Uptime: %lu s | LED: %s | Toggles: %lu\r\n",
                   uptime_sec, led_state ? "ON " : "OFF", toggle_count);
        }

        // Wait for next interval
        sleep_ms(BLINK_INTERVAL_MS);
    }

    return 0;
}
