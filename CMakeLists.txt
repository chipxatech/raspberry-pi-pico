cmake_minimum_required(VERSION 3.13)

# Import Raspberry Pi Pico SDK
include(pico_sdk_import.cmake)

project(Raspberry-Pi-Pico-Blink C CXX ASM)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)

# Initialize the Pico SDK
pico_sdk_init()

# Define the executable target
add_executable(Raspberry-Pi-Pico-Blink
    src/main.c
)

# Link standard libraries (GPIO, Time, Stdio, etc.)
target_link_libraries(Raspberry-Pi-Pico-Blink
    pico_stdlib
)

# Enable USB CDC Serial output and UART output for debugging
pico_enable_stdio_usb(Raspberry-Pi-Pico-Blink 1)
pico_enable_stdio_uart(Raspberry-Pi-Pico-Blink 1)

# Automatic post-build generation of .bin, .hex, and .uf2
find_package(Python3 REQUIRED COMPONENTS Interpreter)

add_custom_command(TARGET Raspberry-Pi-Pico-Blink POST_BUILD
    COMMAND ${Python3_EXECUTABLE} ${CMAKE_CURRENT_SOURCE_DIR}/scripts/elf2uf2.py
            $<TARGET_FILE:Raspberry-Pi-Pico-Blink>
            ${CMAKE_CURRENT_BINARY_DIR}/Raspberry-Pi-Pico-Blink.uf2
    COMMENT "Generating Raspberry-Pi-Pico-Blink.bin, .hex, and .uf2"
    VERBATIM
)
