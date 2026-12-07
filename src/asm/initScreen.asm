


;-------------------------------------------------------------------------------------------------------------------------------
; initScreen					setup initial palette
;						hide all spries (y=255)
;						fill name table with blank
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

	equb &3f, &13, &24, &2a			; background 0 black,dark-purple,purple,green
	equb &3f, &2c, &24, &2a			; background 1 black,hearts/letters (cyan/red/light-yellow),purple, green
	equb &3f, &30, &24, &2a			; background 2 black,skull (flashing),purple,green
	equb &3f, &26, &39, &2c			; background 3 black,red,light-yellow,cyan
	
	equb &3f, &26, &2a, &39			; sprite 0 ladybug black,red,light-yellow,green
	equb &3f, &04, &14, &24			; sprite 1 enemy
	equb &3f, &0a, &1a, &2a			; sprite 2 center/lower bonus fruit / diamond
	equb &3f, &08, &18, &39			; sprite 3 object points

;-------------------------------------------------------------------------------------------------------------------------------

.initScreen

	jsr waitPpuVblank			; wait 2 ppu vblanks before accessing registers
	jsr waitPpuVblank

;-------------------------------------------------------------------------------------------------------------------------------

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

	lda initScreenPalette, x
	sta ppuData
	
	inx
	cpx #32
	bne initScreenCopyPalette

;-------------------------------------------------------------------------------------------------------------------------------

	lda #255				; initialize sprite table (set all sprites y = 255)
	ldx #0

.initScreenSprites

	sta spriteTable, x
	
	inx
	inx
	inx
	inx
	
	bne initScreenSprites

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
