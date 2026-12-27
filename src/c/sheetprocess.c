//---------------------------------------------------------
// sheetprocess by lovebug
// rearranges 16x16 sprite blocks with rotation
//---------------------------------------------------------

// required
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#define BLOCK_SIZE 16
#define INPUT_WIDTH 256
#define OUTPUT_WIDTH 128
#define OUTPUT_HEIGHT 384
#define BLOCKS_PER_INPUT_ROW 16
#define BLOCKS_PER_OUTPUT_ROW 8
#define OUTPUT_ROWS_PER_PASS 8
#define MAX_INPUT_BLOCKS 96
#define CHANNELS 4

typedef struct {
    unsigned char pixels[BLOCK_SIZE * BLOCK_SIZE * CHANNELS];
} Block;

void extract_block(const unsigned char *input, int input_width, int block_row, int block_col, Block *out_block) {
    int start_x = block_col * BLOCK_SIZE;
    int start_y = block_row * BLOCK_SIZE;
    
    for (int y = 0; y < BLOCK_SIZE; y++) {
        for (int x = 0; x < BLOCK_SIZE; x++) {
            int src_idx = ((start_y + y) * input_width + (start_x + x)) * CHANNELS;
            int dst_idx = (y * BLOCK_SIZE + x) * CHANNELS;
            for (int c = 0; c < CHANNELS; c++) {
                out_block->pixels[dst_idx + c] = input[src_idx + c];
            }
        }
    }
}

void rotate180(const Block *src, Block *dst) {
    for (int y = 0; y < BLOCK_SIZE; y++) {
        for (int x = 0; x < BLOCK_SIZE; x++) {
            int src_idx = (y * BLOCK_SIZE + x) * CHANNELS;
            int dst_idx = ((BLOCK_SIZE - 1 - y) * BLOCK_SIZE + (BLOCK_SIZE - 1 - x)) * CHANNELS;
            for (int c = 0; c < CHANNELS; c++) {
                dst->pixels[dst_idx + c] = src->pixels[src_idx + c];
            }
        }
    }
}

void copy_block(const Block *src, Block *dst) {
    memcpy(dst->pixels, src->pixels, BLOCK_SIZE * BLOCK_SIZE * CHANNELS);
}

void place_block(unsigned char *output, int output_width, int out_row, int out_col, const Block *block) {
    int start_x = out_col * BLOCK_SIZE;
    int start_y = out_row * BLOCK_SIZE;
    
    for (int y = 0; y < BLOCK_SIZE; y++) {
        for (int x = 0; x < BLOCK_SIZE; x++) {
            int src_idx = (y * BLOCK_SIZE + x) * CHANNELS;
            int dst_idx = ((start_y + y) * output_width + (start_x + x)) * CHANNELS;
            for (int c = 0; c < CHANNELS; c++) {
                output[dst_idx + c] = block->pixels[src_idx + c];
            }
        }
    }
}

void process_pass(const Block *blocks, int total_blocks, int start_offset, int pass_index, unsigned char *output) {
    int out_row = pass_index * OUTPUT_ROWS_PER_PASS;
    int out_col = 0;
    Block temp;
    
    // Pattern part: 9 starts per pass (step 6, up to 51/52/53)
    int max_pattern_start = start_offset + 48;
    
    for (int start = start_offset; start <= max_pattern_start && start < total_blocks; start += 6) {
        int pair = start - 3;
        if (pair < 0 || pair >= total_blocks) continue;
        
        int indices[4] = {start, start, pair, pair};
        int rotations[4] = {0, 180, 180, 0};
        
        for (int i = 0; i < 4; i++) {
            if (rotations[i] == 180) rotate180(&blocks[indices[i]], &temp);
            else copy_block(&blocks[indices[i]], &temp);
            
            place_block(output, OUTPUT_WIDTH, out_row, out_col, &temp);
            
            out_col++;
            if (out_col == BLOCKS_PER_OUTPUT_ROW) {
                out_col = 0;
                out_row++;
            }
        }
    }
    
    // Place block 54, 55, or 56 in the next position of the top, middle, or bottom pass.
    int first_seq_block = 54 + pass_index;
    if (first_seq_block < total_blocks) {
        if (out_col == BLOCKS_PER_OUTPUT_ROW) {
            out_col = 0;
            out_row++;
        }
        // Don't exceed this pass's 8-row section
        if (out_row < (pass_index + 1) * OUTPUT_ROWS_PER_PASS) {
            copy_block(&blocks[first_seq_block], &temp);
            place_block(output, OUTPUT_WIDTH, out_row, out_col, &temp);
            out_col++;
        }
    }

    // Copy blocks 57-83 directly, no rotation.
    for (int seq_block = 57; seq_block <= 83 && seq_block < total_blocks; seq_block++) {
        if (out_col == BLOCKS_PER_OUTPUT_ROW) {
            out_col = 0;
            out_row++;
        }
        // Don't exceed this pass's 8-row section
        if (out_row >= (pass_index + 1) * OUTPUT_ROWS_PER_PASS) break;

        copy_block(&blocks[seq_block], &temp);
        place_block(output, OUTPUT_WIDTH, out_row, out_col, &temp);
        out_col++;
    }
}

int main(int argc, char *argv[]) {
    if (argc < 3) {
        printf("----------------------------------------------------------\n");
        printf(" sheetprocess by LoveBug\n");
        printf(" rearranges 16x16 sprite blocks with rotation\n");
        printf("----------------------------------------------------------\n\n");
        printf("Usage: sheetprocess pngInput pngOutput\n\n");
        exit(EXIT_FAILURE);
    }
    
    if (strcmp(argv[1], argv[2]) == 0) {
        fprintf(stderr, "\n**** issue **** duplicate file names\n");
        exit(EXIT_FAILURE);
    }
    
    char *input_file = argv[1];
    char *output_file = argv[2];
    
    int width, height, channels;
    unsigned char *pngData = stbi_load(input_file, &width, &height, &channels, CHANNELS);
    if (!pngData) {
        fprintf(stderr, "\n**** issue **** PNG load failed: %s\n", stbi_failure_reason());
        exit(EXIT_FAILURE);
    }
    if (channels != 3 && channels != 4) {
        fprintf(stderr, "\n**** issue **** expected 3 channel RGB or 4 channel RGBA but received %d channels\n", channels);
        stbi_image_free(pngData);
        exit(EXIT_FAILURE);
    }
    
    if (width != INPUT_WIDTH) {
        fprintf(stderr, "\n**** issue **** image width must be exactly %d pixels (got %d)\n", INPUT_WIDTH, width);
        stbi_image_free(pngData);
        exit(EXIT_FAILURE);
    }
    
    if (height % BLOCK_SIZE != 0) {
        fprintf(stderr, "\n**** issue **** image height must be a multiple of %d pixels (got %d)\n", BLOCK_SIZE, height);
        stbi_image_free(pngData);
        exit(EXIT_FAILURE);
    }
    
    int block_rows = height / BLOCK_SIZE;
    int total_blocks = block_rows * BLOCKS_PER_INPUT_ROW;
    
    if (total_blocks > MAX_INPUT_BLOCKS) {
        fprintf(stderr, "\n**** issue **** too many input blocks (%d), maximum is %d\n", total_blocks, MAX_INPUT_BLOCKS);
        stbi_image_free(pngData);
        exit(EXIT_FAILURE);
    }
    
    Block *blocks = malloc(total_blocks * sizeof(Block));
    if (!blocks) {
        fprintf(stderr, "\n**** issue **** memory allocation failed\n");
        stbi_image_free(pngData);
        exit(EXIT_FAILURE);
    }
    
    for (int br = 0; br < block_rows; br++) {
        for (int bc = 0; bc < BLOCKS_PER_INPUT_ROW; bc++) {
            extract_block(pngData, INPUT_WIDTH, br, bc, &blocks[br * BLOCKS_PER_INPUT_ROW + bc]);
        }
    }
    
    stbi_image_free(pngData);
    
    int output_size = OUTPUT_WIDTH * OUTPUT_HEIGHT * CHANNELS;
    unsigned char *output = malloc(output_size);
    if (!output) {
        fprintf(stderr, "\n**** issue **** memory allocation failed\n");
        free(blocks);
        exit(EXIT_FAILURE);
    }
    
    memset(output, 0, output_size);
    
    process_pass(blocks, total_blocks, 3, 0, output);
    process_pass(blocks, total_blocks, 4, 1, output);
    process_pass(blocks, total_blocks, 5, 2, output);
    
    if (!stbi_write_png(output_file, OUTPUT_WIDTH, OUTPUT_HEIGHT, CHANNELS, output, OUTPUT_WIDTH * CHANNELS)) {
        fprintf(stderr, "\n**** issue **** PNG write failed\n");
        free(output);
        free(blocks);
        exit(EXIT_FAILURE);
    }
    
    free(output);
    free(blocks);
    
    printf("Processed %d blocks -> %dx%d output\n", total_blocks, OUTPUT_WIDTH, OUTPUT_HEIGHT);
    exit(EXIT_SUCCESS);
}
