#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#define SPRITE_W 16
#define SPRITE_H 16
#define BYTES_PER_SPRITE 64
#define SPRITES_PER_ROW 16
#define TOTAL_SPRITES 128
#define TOTAL_ROM_SIZE 8192
#define HALF_ROM_SIZE 4096

static const int XOFFSET_16[16] = {
    0, 2, 4, 6, 8, 10, 12, 14,
    128, 130, 132, 134, 136, 138, 140, 142
};

static const int YOFFSET_16[16] = {
    368, 352, 336, 320, 304, 288, 272, 256,
    112, 96, 80, 64, 48, 32, 16, 0
};

static const uint32_t PALETTE[4] = {
    0xFF000000, 0xFF555555, 0xFFaaaaaa, 0xFFFFFFFF
};

static uint8_t *read_file(const char *path, size_t *out_size) {
    FILE *f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "Failed to open %s\n", path);
        return NULL;
    }
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    uint8_t *data = malloc(size);
    if (!data || fread(data, 1, size, f) != (size_t)size) {
        fprintf(stderr, "Failed to read %s\n", path);
        free(data);
        fclose(f);
        return NULL;
    }
    fclose(f);
    *out_size = size;
    return data;
}

static inline int get_bit(const uint8_t *data, int bit_pos) {
    int byte_idx = bit_pos >> 3;
    int bit = 7 - (bit_pos & 7);
    return (data[byte_idx] >> bit) & 1;
}

static void decode_sprite(const uint8_t *rom, int sprite_index, uint8_t *pixels) {
    int sprite_bit_offset = sprite_index * BYTES_PER_SPRITE * 8;
    
    for (int y = 0; y < SPRITE_H; y++) {
        int row_bit_offset = YOFFSET_16[y];
        for (int x = 0; x < SPRITE_W; x++) {
            int bit_offset = row_bit_offset + XOFFSET_16[x];
            int lo = get_bit(rom, sprite_bit_offset + bit_offset);
            int hi = get_bit(rom, sprite_bit_offset + bit_offset + 1);
            pixels[y * SPRITE_W + x] = (hi << 1) | lo;
        }
    }
}

static int get_rotated_index(int x, int y, int w, int h, int rot) {
    switch (rot) {
        case 0: return y * w + x;
        case 90: return (w - 1 - x) * h + y;
        case 180: return (h - 1 - y) * w + (w - 1 - x);
        case 270: return x * h + (h - 1 - y);
        default: return y * w + x;
    }
}

int main(void) {
    size_t rom1_size, rom2_size;
    uint8_t *rom1 = read_file("img/arcade/l8.l7", &rom1_size);
    uint8_t *rom2 = read_file("img/arcade/l7.m7", &rom2_size);

    if (!rom1 || !rom2) {
        free(rom1);
        free(rom2);
        return 1;
    }

    if (rom1_size != HALF_ROM_SIZE || rom2_size != HALF_ROM_SIZE) {
        fprintf(stderr, "Expected 4096 bytes each, got %zu and %zu\n", rom1_size, rom2_size);
        free(rom1);
        free(rom2);
        return 1;
    }

    uint8_t *rom = malloc(TOTAL_ROM_SIZE);
    if (!rom) {
        fprintf(stderr, "OOM\n");
        free(rom1);
        free(rom2);
        return 1;
    }
    memcpy(rom, rom1, HALF_ROM_SIZE);
    memcpy(rom + HALF_ROM_SIZE, rom2, HALF_ROM_SIZE);

    int canvas_w = SPRITES_PER_ROW * SPRITE_W;
    int canvas_h = (TOTAL_SPRITES / SPRITES_PER_ROW) * SPRITE_H;

    uint8_t *pixels = malloc(canvas_w * canvas_h * 4);
    if (!pixels) {
        fprintf(stderr, "OOM\n");
        free(rom1);
        free(rom2);
        free(rom);
        return 1;
    }

    uint8_t sprite_pixels[SPRITE_W * SPRITE_H];
    const int ROTATION = 270;

    for (int s = 0; s < TOTAL_SPRITES; s++) {
        int sx = (s % SPRITES_PER_ROW) * SPRITE_W;
        int sy = (s / SPRITES_PER_ROW) * SPRITE_H;
        
        decode_sprite(rom, s, sprite_pixels);

        for (int y = 0; y < SPRITE_H; y++) {
            for (int x = 0; x < SPRITE_W; x++) {
                int idx = sprite_pixels[get_rotated_index(x, y, SPRITE_W, SPRITE_H, ROTATION)];
                uint32_t color = PALETTE[idx];
                int px = sx + x;
                int py = sy + y;
                pixels[(py * canvas_w + px) * 4 + 0] = (color >> 16) & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 1] = (color >> 8) & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 2] = color & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 3] = (color >> 24) & 0xFF;
            }
        }
    }

    if (!stbi_write_png("img/l8l7.png", canvas_w, canvas_h, 4, pixels, canvas_w * 4)) {
        fprintf(stderr, "Failed to write PNG\n");
        free(rom1);
        free(rom2);
        free(rom);
        free(pixels);
        return 1;
    }

    printf("Wrote img/l8l7.png (%dx%d)\n", canvas_w, canvas_h);

    free(rom1);
    free(rom2);
    free(rom);
    free(pixels);
    return 0;
}
