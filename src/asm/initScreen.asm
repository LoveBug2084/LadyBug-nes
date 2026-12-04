


;-------------------------------------------------------------------------------------------------------------------------------
; initScreen - setup initial palette, hide all spries (y=255), fill name table with blank chr and attribute table with 0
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

	equb &3f, &12, &24, &2a			; background 0 black,blue,purple,green
	equb &3f, &21, &24, &2a			; background 1 black,hearts/letters (light-blue/red/light-yellow),purple, green
	equb &3f, &30, &24, &2a			; background 2 black,skull (flashing),purple,green
	equb &3f, &26, &39, &21			; background 3 black,red,light-yellow,light-blue
	
	equb &3f, &0c, &1c, &2c			; sprite 0 ladybug
	equb &3f, &04, &14, &24			; sprite 1 enemy
	equb &3f, &0a, &1a, &2a			; sprite 2 center/lower bonus fruit / diamond
	equb &3f, &08, &18, &39			; sprite 3 object points

;-------------------------------------------------------------------------------------------------------------------------------

.initScreen

	jsr waitPpuVblank			; wait 2 ppu vblanks before accessing registers
	jsr waitPpuVblank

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

;-------------------------------------------------------------------------------------------------------------------------------

	lda #>screenAddr			; set ppu address to screen address
	sta ppuAddr
	lda #<screenAddr
	sta ppuAddr

	lda #chrSpace				; fill screen with spaces

	ldy #30					; 30 rows

.initScreenRow

	ldx #32					; of 32 columns
	
.initScreenColumn

	sta ppuData
	
	dex
	bne initScreenColumn
	
	dey
	bne initScreenRow

	ldy #7					; fill the attribute table

.drawInitAttributesRow

	ldx #7

	lda drawInitAttributesTable, y

.drawInitAttributesColumn

	sta ppuData
	
	dex
	bpl drawInitAttributesColumn

	dey
	bne drawInitAttributesRow
	
	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

.drawInitAttributesTable			; top 2 rows color 3, next 24 rows color 0, next 2 rows color 3, last 4 rows color 0

	equb %00000000, %11110000, %00000000, %00000000, %00000000, %00000000, %00000000, %00001111



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
