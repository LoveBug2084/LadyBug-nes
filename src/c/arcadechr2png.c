#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#define TILE_W 8
#define TILE_H 8
#define BYTES_PER_TILE 8
#define TILES_PER_ROW 16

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

static void transpose_bitplanes(uint8_t *data, size_t len) {
    size_t tiles = len / BYTES_PER_TILE;
    uint8_t *out = malloc(len);
    for (size_t t = 0; t < tiles; t++) {
        size_t src = t * BYTES_PER_TILE;
        size_t dst = t * BYTES_PER_TILE;
        for (int x = 0; x < 8; x++) {
            uint8_t byte = 0;
            for (int y = 0; y < 8; y++) {
                byte = (byte << 1) | ((data[src + y] >> (7 - x)) & 1);
            }
            out[dst + x] = byte;
        }
    }
    memcpy(data, out, len);
    free(out);
}

int main(void) {
    size_t rom1_size, rom2_size;
    uint8_t *rom1 = read_file("img/arcade/l0.h7", &rom1_size);
    uint8_t *rom2 = read_file("img/arcade/l9.f7", &rom2_size);

    if (!rom1 || !rom2) {
        free(rom1);
        free(rom2);
        return 1;
    }

    transpose_bitplanes(rom1, rom1_size);
    transpose_bitplanes(rom2, rom2_size);

    size_t tile_count = (rom1_size > rom2_size ? rom1_size : rom2_size) / BYTES_PER_TILE;
    size_t rows = (tile_count + TILES_PER_ROW - 1) / TILES_PER_ROW;

    int canvas_w = TILES_PER_ROW * TILE_W;
    int canvas_h = rows * TILE_H;

    uint8_t *pixels = malloc(canvas_w * canvas_h * 4);
    if (!pixels) {
        fprintf(stderr, "OOM\n");
        free(rom1);
        free(rom2);
        return 1;
    }

    static const uint32_t palette[4] = {
        0xFF000000, 0xFF555555, 0xFFaaaaaa, 0xFFFFFFFF
    };

    for (size_t t = 0; t < tile_count; t++) {
        int tx = (t % TILES_PER_ROW) * TILE_W;
        int ty = (t / TILES_PER_ROW) * TILE_H;
        size_t offset = t * BYTES_PER_TILE;

        for (int y = 0; y < TILE_H; y++) {
            uint8_t b1 = (offset + y < rom1_size) ? rom1[offset + y] : 0;
            uint8_t b2 = (offset + y < rom2_size) ? rom2[offset + y] : 0;
            for (int x = 0; x < TILE_W; x++) {
                int bit0 = (b1 >> (7 - x)) & 1;
                int bit1 = (b2 >> (7 - x)) & 1;
                int index = (bit1 << 1) | bit0;
                uint32_t color = palette[index];
                int px = tx + x;
                int py = ty + y;
                pixels[(py * canvas_w + px) * 4 + 0] = (color >> 16) & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 1] = (color >> 8) & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 2] = color & 0xFF;
                pixels[(py * canvas_w + px) * 4 + 3] = (color >> 24) & 0xFF;
            }
        }
    }

    if (!stbi_write_png("img/l0l9.png", canvas_w, canvas_h, 4, pixels, canvas_w * 4)) {
        fprintf(stderr, "Failed to write PNG\n");
    } else {
        printf("Wrote img/l0l9.png (%dx%d)\n", canvas_w, canvas_h);
    }

    free(rom1);
    free(rom2);
    free(pixels);
    return 0;
}
