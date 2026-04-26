#include <stdint.h>

void kernel_main() {
    volatile uint16_t* vga = (uint16_t*)0xB8000;

    const char* msg = "NeonForgeOS 64-bit active";

    for (int i = 0; msg[i]; i++) {
        vga[i] = (0x0F << 8) | msg[i];
    }

    while (1);
}