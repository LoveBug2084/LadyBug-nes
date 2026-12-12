//---------------------------------------------------------
// png2unique by lovebug
// converts 16x16 sprites png to unique 8x8 tiles png
//---------------------------------------------------------

#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define TILE_SIZE 8
#define SPRITE_SIZE 16
#define MAX_TILES 256
#define PALETTE_SIZE 4
#define FLIP_THRESHOLD 54

static const int PALETTE_VALUES[PALETTE_SIZE] = {0, 85, 170, 255};
static const uint32_t OUTPUT_PALETTE[PALETTE_SIZE] = {
	0x000000, 0x555555, 0xaaaaaa, 0xffffff
};

typedef struct {
	uint8_t pixels[TILE_SIZE * TILE_SIZE];
} Tile;

static int rgba_to_palette_idx(uint8_t r, uint8_t g, uint8_t b, uint8_t a) {
	(void)a;
	int lum = (r * 30 + g * 59 + b * 11) / 100;
	int best = 0;
	int best_dist = 255;
	for (int p = 0; p < PALETTE_SIZE; p++) {
		int d = abs(lum - PALETTE_VALUES[p]);
		if (d < best_dist) {
			best_dist = d;
			best = p;
		}
	}
	return best;
}

static void flip_horizontal(const uint8_t *src, uint8_t *dst, int w, int h) {
	for (int y = 0; y < h; y++) {
		for (int x = 0; x < w; x++) {
			dst[y * w + x] = src[y * w + (w - 1 - x)];
		}
	}
}

static void flip_vertical(const uint8_t *src, uint8_t *dst, int w, int h) {
	for (int y = 0; y < h; y++) {
		for (int x = 0; x < w; x++) {
			dst[y * w + x] = src[(h - 1 - y) * w + x];
		}
	}
}

static void flip_both(const uint8_t *src, uint8_t *dst, int w, int h) {
	for (int y = 0; y < h; y++) {
		for (int x = 0; x < w; x++) {
			dst[y * w + x] = src[(h - 1 - y) * w + (w - 1 - x)];
		}
	}
}

static int tile_equal(const uint8_t *a, const uint8_t *b, int len) {
	return memcmp(a, b, len) == 0;
}

static int tile_is_all_black(const uint8_t *tile, int len) {
	for (int i = 0; i < len; i++) {
		if (tile[i] != 0) return 0;
	}
	return 1;
}

static int tile_matches_any_flip(const uint8_t *tile, const uint8_t *ref) {
	uint8_t flipped[TILE_SIZE * TILE_SIZE];
	if (tile_equal(tile, ref, TILE_SIZE * TILE_SIZE)) return 0;
	flip_horizontal(ref, flipped, TILE_SIZE, TILE_SIZE);
	if (tile_equal(tile, flipped, TILE_SIZE * TILE_SIZE)) return 1;
	flip_vertical(ref, flipped, TILE_SIZE, TILE_SIZE);
	if (tile_equal(tile, flipped, TILE_SIZE * TILE_SIZE)) return 2;
	flip_both(ref, flipped, TILE_SIZE, TILE_SIZE);
	if (tile_equal(tile, flipped, TILE_SIZE * TILE_SIZE)) return 3;
	return -1;
}

static void extract_subtile(const uint8_t *sprite, int sprite_w,
							int sub_x, int sub_y, uint8_t *out_tile) {
	for (int y = 0; y < TILE_SIZE; y++) {
		for (int x = 0; x < TILE_SIZE; x++) {
			int src_idx = (sub_y + y) * sprite_w + (sub_x + x);
			out_tile[y * TILE_SIZE + x] = sprite[src_idx];
		}
	}
}

int main(int argc, char **argv) {
	if (argc != 4) {
		fprintf(stderr, "----------------------------------------------------------\n");
		fprintf(stderr, " png2unique by LoveBug\n");
		fprintf(stderr, " converts 16x16 sprites png to unique 8x8 tiles png\n");
		fprintf(stderr, "----------------------------------------------------------\n\n");
		fprintf(stderr, "Usage: %s input.png output.png output.asm\n", argv[0]);
		return 1;
	}

	const char *input_path = argv[1];
	const char *output_path = argv[2];
	const char *asm_path = argv[3];

	int w, h, channels;
	uint8_t *img = stbi_load(input_path, &w, &h, &channels, 4);
	if (!img) {
		fprintf(stderr, "Error: Failed to load '%s': %s\n", input_path, stbi_failure_reason());
		return 2;
	}

	int crop_w = w & ~15;
	int crop_h = h & ~15;

	if (crop_w < SPRITE_SIZE || crop_h < SPRITE_SIZE) {
		fprintf(stderr, "Error: Image too small after crop (%dx%d), minimum 16x16\n", crop_w, crop_h);
		stbi_image_free(img);
		return 3;
	}

	int sprite_cols = crop_w / SPRITE_SIZE;
	int sprite_rows = crop_h / SPRITE_SIZE;
	int total_sprites = sprite_cols * sprite_rows;

	Tile unique_tiles[MAX_TILES];
	int unique_count = 0;

	uint8_t (*sprite_tile_map)[2] = malloc(total_sprites * 4 * sizeof(uint8_t[2]));
	if (!sprite_tile_map) {
		fprintf(stderr, "Error: Out of memory for tile map\n");
		stbi_image_free(img);
		return 5;
	}

	uint8_t sprite_pixels[SPRITE_SIZE * SPRITE_SIZE];
	uint8_t subtile_pixels[TILE_SIZE * TILE_SIZE];

	for (int sy = 0; sy < sprite_rows; sy++) {
		for (int sx = 0; sx < sprite_cols; sx++) {
			int sprite_idx = sy * sprite_cols + sx;

			for (int y = 0; y < SPRITE_SIZE; y++) {
				for (int x = 0; x < SPRITE_SIZE; x++) {
					int src_x = sx * SPRITE_SIZE + x;
					int src_y = sy * SPRITE_SIZE + y;
					int src_idx = (src_y * crop_w + src_x) * 4;
					int pal_idx = rgba_to_palette_idx(
						img[src_idx], img[src_idx + 1], img[src_idx + 2], img[src_idx + 3]
					);
					sprite_pixels[y * SPRITE_SIZE + x] = pal_idx;
				}
			}

		const int subtiles[4][2] = {{0, 0}, {8, 0}, {0, 8}, {8, 8}};
		for (int ti = 0; ti < 4; ti++) {
			int map_idx = sprite_idx * 4 + ti;
			extract_subtile(sprite_pixels, SPRITE_SIZE,
							subtiles[ti][0], subtiles[ti][1], subtile_pixels);

			if (tile_is_all_black(subtile_pixels, TILE_SIZE * TILE_SIZE)) {
				sprite_tile_map[map_idx][0] = 0xFF;
				sprite_tile_map[map_idx][1] = 0x00;
				continue;
			}

			if (sprite_idx < FLIP_THRESHOLD) {
				int found = -1;
				int flip = -1;
				for (int u = 0; u < unique_count; u++) {
					int f = tile_matches_any_flip(subtile_pixels, unique_tiles[u].pixels);
					if (f >= 0) {
						found = u;
						flip = f;
						break;
					}
				}
				if (found >= 0) {
					if (found < 256) {
						sprite_tile_map[map_idx][0] = found;
						sprite_tile_map[map_idx][1] = flip << 6;
					} else {
						sprite_tile_map[map_idx][0] = 0xFF;
						sprite_tile_map[map_idx][1] = 0x00;
					}
				} else if (unique_count < MAX_TILES) {
					sprite_tile_map[map_idx][0] = unique_count;
					sprite_tile_map[map_idx][1] = 0x00;
					memcpy(unique_tiles[unique_count].pixels, subtile_pixels, TILE_SIZE * TILE_SIZE);
					unique_count++;
				} else {
					fprintf(stderr, "Error: Exceeded 256 unique tiles\n");
					free(sprite_tile_map);
					return 7;
				}
			} else {
				int found = -1;
				for (int u = 0; u < unique_count; u++) {
					if (tile_equal(subtile_pixels, unique_tiles[u].pixels, TILE_SIZE * TILE_SIZE)) {
						found = u;
						break;
					}
				}
				if (found >= 0) {
					if (found < 256) {
						sprite_tile_map[map_idx][0] = found;
					} else {
						sprite_tile_map[map_idx][0] = 0xFF;
					}
				} else if (unique_count < MAX_TILES) {
					sprite_tile_map[map_idx][0] = unique_count;
					memcpy(unique_tiles[unique_count].pixels, subtile_pixels, TILE_SIZE * TILE_SIZE);
					unique_count++;
				} else {
					fprintf(stderr, "Error: Exceeded 256 unique tiles\n");
					free(sprite_tile_map);
					return 7;
				}
			}
		}
	}
}

	stbi_image_free(img);

	if (unique_count == 0) {
		fprintf(stderr, "Error: No tiles found\n");
		return 4;
	}

	int out_cols = 16;
	int out_rows = (unique_count + out_cols - 1) / out_cols;
	int out_w = out_cols * TILE_SIZE;
	int out_h = out_rows * TILE_SIZE;

	uint8_t *out_img = malloc(out_w * out_h * 3);
	if (!out_img) {
		fprintf(stderr, "Error: Out of memory\n");
		return 5;
	}

	for (int i = 0; i < out_w * out_h; i++) {
		out_img[i * 3]     = 0x00;
		out_img[i * 3 + 1] = 0x00;
		out_img[i * 3 + 2] = 0x00;
	}

	for (int i = 0; i < unique_count; i++) {
		int tx = (i % out_cols) * TILE_SIZE;
		int ty = (i / out_cols) * TILE_SIZE;
		for (int y = 0; y < TILE_SIZE; y++) {
			for (int x = 0; x < TILE_SIZE; x++) {
				int pal_idx = unique_tiles[i].pixels[y * TILE_SIZE + x];
				uint32_t color = OUTPUT_PALETTE[pal_idx];
				int dst_idx = ((ty + y) * out_w + (tx + x)) * 3;
				out_img[dst_idx]     = (color >> 16) & 0xFF;
				out_img[dst_idx + 1] = (color >> 8) & 0xFF;
				out_img[dst_idx + 2] = color & 0xFF;
			}
		}
	}

	if (!stbi_write_png(output_path, out_w, out_h, 3, out_img, out_w * 3)) {
		fprintf(stderr, "Error: Failed to write '%s'\n", output_path);
		free(out_img);
		return 6;
	}

	free(out_img);
	printf("Input %dx%d -> %d sprites %s\n", w, h, total_sprites, input_path);
	printf("Output %d unique tiles -> %dx%d (%dx%d tiles) %s\n", unique_count, out_w, out_h, out_cols, out_rows, output_path);
	printf("Map %s\n", asm_path);

	FILE *f = fopen(asm_path, "w");
	if (f) {
		for (int s = 0; s < total_sprites; s++) {
			int empty = 1;
			for (int ti = 0; ti < 4; ti++) {
				if (sprite_tile_map[s * 4 + ti][0] != 0xFF) {
					empty = 0;
					break;
				}
			}
			if (empty) continue;
			for (int ti = 0; ti < 4; ti++) {
				int idx = s * 4 + ti;
				if (s < FLIP_THRESHOLD) {
					fprintf(f, "\tequb &%02X, &%02X\n", sprite_tile_map[idx][0], sprite_tile_map[idx][1]);
				} else {
					fprintf(f, "\tequb &%02X\n", sprite_tile_map[idx][0]);
				}
			}
			fprintf(f, "\n");
		}
		fclose(f);
	}

	free(sprite_tile_map);
	return 0;
}
