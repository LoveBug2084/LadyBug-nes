//---------------------------------------------------------
// png2bin by lovebug
// converts png images to nes chr bin format (2bpp)
//---------------------------------------------------------

// required
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"

// convert RGB to palette index (0-3) using luminance
int rgb_to_palette(unsigned char r, unsigned char g, unsigned char b)
{
	int lum = (114 * b + 300 * r + 586 * g) / 1000;
	if (lum < 43)       return 0;
	else if (lum < 128) return 1;
	else if (lum < 213) return 2;
	else                return 3;
}

#define CHUNK_HEIGHT 128

// process a single chunk and write to output file
void process_chunk(unsigned int *rawBuffer, int width, int chunk_y, int counter, char *binOutputName)
{
	char outputFilename[256];
	char *dot = strrchr(binOutputName, '.');
	if (dot) {
		size_t baseLen = dot - binOutputName;
		snprintf(outputFilename, sizeof(outputFilename), "%.*s%d%s", (int)baseLen, binOutputName, counter, dot);
	} else {
		snprintf(outputFilename, sizeof(outputFilename), "%s%d", binOutputName, counter);
	}

	FILE *binOutputFile = fopen(outputFilename, "wb");
	if (binOutputFile == NULL)
	{
		fprintf(stderr, "\n**** issue **** error creating %s\n", outputFilename);
		exit(EXIT_FAILURE);
	}

	int chr = 8;
	int rawStrips = width / chr;
	int tilesPerChunk = CHUNK_HEIGHT / chr;

	// process tiles in 2x2 block order within this chunk
	for (int tileRowPair = 0; tileRowPair < CHUNK_HEIGHT; tileRowPair += 16)
	{
		for (int colPair = 0; colPair < rawStrips; colPair += 2)
		{
			int tileCoords[4][2] = {
				{colPair * chr,         tileRowPair},
				{colPair * chr,         tileRowPair + chr},
				{(colPair + 1) * chr,   tileRowPair},
				{(colPair + 1) * chr,   tileRowPair + chr}
			};

			for (int t = 0; t < 4; t++)
			{
				int imgXOffset = tileCoords[t][0];
				int tileY = tileCoords[t][1];

				// bitplane 0 (low bit)
				for (int row = 0; row < chr; row++)
				{
					unsigned char byte = 0;
					for (int col = 0; col < chr; col++)
					{
						int x = imgXOffset + col;
						int y = chunk_y + tileY + row;
						unsigned int pixel = rawBuffer[y * width + x];
						if (pixel & 0x01)
							byte |= (0x80 >> col);
					}
					fputc(byte, binOutputFile);
				}

				// bitplane 1 (high bit)
				for (int row = 0; row < chr; row++)
				{
					unsigned char byte = 0;
					for (int col = 0; col < chr; col++)
					{
						int x = imgXOffset + col;
						int y = chunk_y + tileY + row;
						unsigned int pixel = rawBuffer[y * width + x];
						if (pixel & 0x02)
							byte |= (0x80 >> col);
					}
					fputc(byte, binOutputFile);
				}
			}
		}
	}

	fclose(binOutputFile);
	printf("%s ", outputFilename);
}

//--------------
// main program
//--------------

int main(int argc, char *argv[])
{

	// print instructions
	int arguments = argc;
	if (arguments < 3)
	{
		printf("----------------------------------------------------------\n");
		printf(" png2bin by LoveBug\n");
		printf(" converts png to nes chr format (2bpp)\n");
		printf("----------------------------------------------------------\n\n");
		printf("Usage: png2bin pngInput binOutput\n\n");
		exit(EXIT_FAILURE);
	}

	// check for duplicate file names
	if (strcmp(argv[1], argv[2]) == 0)
	{
		fprintf(stderr, "\n**** issue **** duplicate file names\n");
		exit(EXIT_FAILURE);
	}

	// get filenames
	char *pngInputName = argv[1];
	char *binOutputName = argv[2];

	// load PNG (force 3 channels = RGB)
	int width, height, channels;
	unsigned char *pngData = stbi_load(pngInputName, &width, &height, &channels, 3);
	if (!pngData) {
		fprintf(stderr, "\n**** issue **** PNG load failed: %s\n", stbi_failure_reason());
		exit(EXIT_FAILURE);
	}
	if (channels != 3 && channels != 4) {
		fprintf(stderr, "\n**** issue **** expected 3 channel RGB or 4 channel RGBA but received %d channels\n", channels);
		stbi_image_free(pngData);
		exit(EXIT_FAILURE);
	}

	// populate rawBuffer with palette indices (0-3)
	int rawInputSize = width * height;
	unsigned int rawBuffer[rawInputSize];
	for (int i = 0; i < rawInputSize; i++) {
		unsigned char r = pngData[i * 3 + 0];
		unsigned char g = pngData[i * 3 + 1];
		unsigned char b = pngData[i * 3 + 2];
		rawBuffer[i] = rgb_to_palette(r, g, b);
	}
	stbi_image_free(pngData);

	// verify width is exactly 128 pixels
	if (width != 128) {
		fprintf(stderr, "\n**** issue **** image width must be exactly 128 pixels (got %d)\n", width);
		exit(EXIT_FAILURE);
	}

	// verify height is a multiple of 128 pixels
	if (height % CHUNK_HEIGHT != 0) {
		fprintf(stderr, "\n**** issue **** image height must be a multiple of %d pixels (got %d)\n", CHUNK_HEIGHT, height);
		exit(EXIT_FAILURE);
	}

	int numChunks = height / CHUNK_HEIGHT;

	// Calculate total tiles per chunk
	int chr = 8;
	int rawStrips = width / chr;
	int tilesPerChunk = CHUNK_HEIGHT / chr;
	int tilesInChunk = rawStrips * tilesPerChunk;

	// display info
	printf("Input %d chunks (%d tiles each) %s -> ", numChunks, tilesInChunk, pngInputName);

	// process each 128-pixel chunk
	for (int chunk = 0; chunk < numChunks; chunk++) {
		int chunk_y = chunk * CHUNK_HEIGHT;
		process_chunk(rawBuffer, width, chunk_y, chunk, binOutputName);
	}

	printf("\n");

	// exit
	exit(EXIT_SUCCESS);
}
