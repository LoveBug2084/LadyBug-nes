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

#define MAX_TILES 256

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

	// Calculate number of tiles
	int chr = 8;
	int rawStrips = width / chr;
	int tilesPerStrip = height / chr;
	int rawImages = rawStrips * tilesPerStrip;

	// verify width is exactly 128 pixels
	if (width != 128) {
		fprintf(stderr, "\n**** issue **** image width must be exactly 128 pixels (got %d)\n", width);
		exit(EXIT_FAILURE);
	}

	// verify height is a multiple of 16 pixels
	if (height % 16 != 0) {
		fprintf(stderr, "\n**** issue **** image height must be a multiple of 16 pixels (got %d)\n", height);
		exit(EXIT_FAILURE);
	}



	if (rawImages > MAX_TILES) {
		fprintf(stderr, "\n**** issue **** input contains %d tiles, maximum is %d\n", rawImages, MAX_TILES);
		exit(EXIT_FAILURE);
	}

	// display info
	printf("Input %d images %s -> ", rawImages, pngInputName);

	// open binOutputName for writing
	FILE *binOutputFile = fopen(binOutputName, "wb");
	if (binOutputFile == NULL)
	{
		fprintf(stderr, "\n**** issue **** error creating %s\n", binOutputName);
		exit(EXIT_FAILURE);
	}

	// process tiles in 2x2 block order: (r,c) (r,c+1) (r+1,c) (r+1,c+1) swept across column pairs, then down row pairs
	for (int tileRowPair = 0; tileRowPair < height; tileRowPair += 16)
	{
		for (int colPair = 0; colPair < rawStrips; colPair += 2)
		{
			int tileCoords[4][2] = {
				{colPair * chr,         tileRowPair},
				{(colPair + 1) * chr,   tileRowPair},
				{colPair * chr,         tileRowPair + chr},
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
						int y = tileY + row;
						unsigned int pixel = rawBuffer[y * width + x];
						// bit 7 = leftmost pixel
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
						int y = tileY + row;
						unsigned int pixel = rawBuffer[y * width + x];
						if (pixel & 0x02)
							byte |= (0x80 >> col);
					}
					fputc(byte, binOutputFile);
				}
			}
		}
	}

	for (int i = rawImages; i < MAX_TILES; i++) {
		for (int b = 0; b < 16; b++) {
			fputc(0x00, binOutputFile);
		}
	}

	// close binOutput
	fclose(binOutputFile);

	// were done
	printf("%s\n", binOutputName);

	// exit
	exit(EXIT_SUCCESS);
}
