
;-------------------------------------------------------------------------------------------------------------------------------
; initScreen functions
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " initScreen.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; initScreen					fill palette with initial colors
;						hide all sprites
;						fill name table with blank chr (space)
;						fill attribute table with 0 (first background palette)
;-------------------------------------------------------------------------------------------------------------------------------

.initScreenPalette

	equb &3f, &00, &10, &20			; background 0	dots		walls	turnstiles
	equb &3f, &00, &10, &20			; background 1	hearts/letters	walls	turnstiles
	equb &3f, &00, &10, &20			; background 2	skulls		walls	turnstiles

	equb &3f, &16, &39, &21			; background 3	black, red, light-yellow, cyan-blue (upper an and lower info panels)

	equb &3f, &16, &2a, &39			; sprite 0 ladybug black,red,green,light-yellow
	equb &3f, &00, &10, &20			; sprite 1 enemy (defined elsewhere per level)
	equb &3f, &00, &10, &20			; sprite 2 enemy (defined elsewhere per level)
	equb &3f, &00, &10, &20			; sprite 3 center and lower info panel bonus fruit/diamond

;-------------------------------------------------------------------------------------------------------------------------------

.initScreen

	lda #>screenAddr			; set ppu address to screen address
	sta ppuAddr
	lda #<screenAddr
	sta ppuAddr

	lda #chrSpace				; fill screen with spaces

	ldy #128				; 128 rows (fill the complete 4K space including mirrors)

.initScreenRow

	ldx #32					; of 32 columns

.initScreenColumn

	sta ppuData				; write space character

	dex					; write all columns
	bne initScreenColumn

	dey					; write all rows
	bne initScreenRow

;-------------------------------------------------------------------------------------------------------------------------------

	lda #>paletteAddr			; set PPU address to palette
	sta ppuAddr
	lda #<paletteAddr
	sta ppuAddr

	ldx #0					; copy palette entries

.initScreenCopyPalette

	jsr random				; lets also mix up the prng a little while we are here

	lda initScreenPalette, x
	sta ppuData

	inx
	cpx #32
	bne initScreenCopyPalette

;-------------------------------------------------------------------------------------------------------------------------------

	lda #255				; initialize sprite table (set all sprites y = 255)
	ldx #0

.initScreenSprites

	sta oamSprites, x

	inx
	bne initScreenSprites

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
