


;-------------------------------------------------------------------------------------------------------------------------------
; initialize					initialize variables to sensible values
;						initialize high score table to defaults
;-------------------------------------------------------------------------------------------------------------------------------

;-------------------------------------------------------------------------------------------------------------------------------
; initial variable values
;-------------------------------------------------------------------------------------------------------------------------------

.initVar

	equw 0					; randomSeed = 0
	equw 0					; bonusBits = 0 (all active for the first title screen)
	equb defaultLives			; lives = default
	equb 1					; level = 1
	equb centerCucumber			; centerImage = centerCucumber
	equb &10				; centerScore = 1000
	equb 0					; leading zero blanking = 0
	equb 1					; spritesImgFrameCounter = 1
	equb 0					; spritesImgFrame = 0
	equb 0					; demoMode = 0 (normal game mode)
	equb 0					; demoScoreTable = 0

.initVarEnd

;-------------------------------------------------------------------------------------------------------------------------------
; initial high score table
;-------------------------------------------------------------------------------------------------------------------------------

.initHighScoreTable

	equb &00,&45,&00			; 45000
	equs "GALAXIAN",end

	equb &00,&40,&00			; 40000
	equs "ROBOTRON",end

	equb &00,&35,&00			; 35000
	equs "DEFENDER",end

	equb &00,&30,&00			; 30000
	equs "SCRAMBLE",end

	equb &00,&25,&00			; 25000
	equs "ARKANOID",end

	equb &00,&20,&00			; 20000
	equs "PAPERBOY",end

	equb &00,&15,&00			; 15000
	equs "SINISTAR",end

	equb &00,&10,&00			; 10000
	equs "COMMANDO",end

.initHighScoreTableEnd

;-------------------------------------------------------------------------------------------------------------------------------
; default settings
;-------------------------------------------------------------------------------------------------------------------------------

defaultLives		= 3			; these values are also used for a demo game instead of the player configured values
defaultDifficulty	= 1

;-------------------------------------------------------------------------------------------------------------------------------

	;~ equb defaultLives			; lady bug lives	1-9
	;~ equb defaultDifficulty			; enemy speed		0-3 (0=easy, 1=normal, 2=hard, 3=max)
	;~ equb defaultDifficulty			; enemy skill		0-3 (0=easy, 1=normal, 2=hard, 3=max)
	;~ equb 1					; timer volume		0-3 (0=off, 1=low, 2=medium, 3=high)
	;~ equb 1					; sound enable		0-2 (0=off, 1=game sound on, 2=game and demo sound on)
						;~ ; it is calculated in game and by menu.bas, reset.bas
;~ .initialConfigDataEnd



;-------------------------------------------------------------------------------------------------------------------------------
; initialize
;-------------------------------------------------------------------------------------------------------------------------------

.initialize

	ldx #initVarEnd - initVar - 1		; copy the initial values to page zero veriables
	
.initializeVariables

	lda initVar, x
	sta pageZero, x

	dex
	bne initializeVariables

						; copy initil high score table to memory

	ldx #initHighScoreTableEnd - initHighScoreTable - 1

.initializeHighScoreTable

	lda initHighScoreTable, x
	sta highScoreTable, x
	
	dex
	bne initializeHighScoreTable
	
	rts



;-------------------------------------------------------------------------------------------------------------------------------
; initTest					display some data
;-------------------------------------------------------------------------------------------------------------------------------

.initTest

	lda #0
	sta mazeMap

	lda #>screenAddr			; display the first 32 bytes of data
	sta ppuAddr
	lda #<screenAddr
	sta ppuAddr
	
	ldx #0
	
.initTestLoop

	lda 0, x
	jsr drawHex
	
	inx

	cpx #32
	bne initTestLoop
	
;-------------------------------------------------------------------------------------------------------------------------------


	lda #&20				; display a random block of 23 x 23 tiles
	sta ppuAddr
	lda #&64
	sta ppuAddr
	
.initTestRow

	ldy #23

.initTestColumn

	ldx #23
	
.initTestRandom

	jsr random
	and #63
	sta ppuData

	dex
	bne initTestRandom
	
	ldx #9

.initTestSkip

	lda ppuData

	dex
	bne initTestSkip
	
	dey
	bne initTestColumn

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; screenFullErase				fill palette with initial colors
;						hide all sprites
;						fill name table with blank chr (space)
;						fill attribute table with 0 (first background palette)
;-------------------------------------------------------------------------------------------------------------------------------

.screenFullErasePaletteTable

	equb &3f, &12, &24, &2a			; background 0 black,blue,purple,green
	equb &3f, &21, &14, &1a			; background 1 black,hearts/letters (light-blue/red/light-yellow),purple, green
	equb &3f, &30, &14, &1a			; background 2 black,skull (flashing),purple,green
	equb &3f, &26, &39, &21			; background 3 black,red,light-yellow,light-blue
	
	equb &3f, &0c, &1c, &2c			; sprite 0 ladybug
	equb &3f, &04, &14, &24			; sprite 1 enemy
	equb &3f, &0a, &1a, &2a			; sprite 2 center/lower bonus fruit / diamond
	equb &3f, &08, &18, &39			; sprite 3 object points

;-------------------------------------------------------------------------------------------------------------------------------

.screenFullErase

	jsr waitPpuVblank			; wait 2 ppu vblanks before accessing registers
	jsr waitPpuVblank

;-------------------------------------------------------------------------------------------------------------------------------

	lda #>paletteAddr			; set PPU address to palette
	sta ppuAddr
	lda #<paletteAddr
	sta ppuAddr

	ldx #0					; copy palette entries

.screenFullErasePalette

	lda screenFullErasePaletteTable, x
	sta ppuData
	
	inx
	cpx #32
	bne screenFullErasePalette

;-------------------------------------------------------------------------------------------------------------------------------

	lda #255				; initialize sprite table (set all sprites y = 255)
	ldx #0

.screenFullEraseSprites

	sta spriteTable, x
	
	inx
	inx
	inx
	inx
	
	bne screenFullEraseSprites

;-------------------------------------------------------------------------------------------------------------------------------

.screenFullEraseName

	lda #>screenAddr			; set ppu address to screen address
	sta ppuAddr
	lda #<screenAddr
	sta ppuAddr

	lda #chrSpace				; fill screen with spaces

	ldy #30					; 30 rows

.screenFullEraseNameRow

	ldx #32					; of 32 columns
	
.screenFullEraseNameColumn

	sta ppuData
	
	dex
	bne screenFullEraseNameColumn
	
	dey
	bne screenFullEraseNameRow

;-------------------------------------------------------------------------------------------------------------------------------

;	lda #%11111111				; fill the attribute table
	lda #%00000000				; fill the attribute table
	ldy #64
	
.screenFullEraseAttribute

	sta ppuData

	dey
	bne screenFullEraseAttribute

	rts					; return



;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; randomColor
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .randomColor

	;~ jsr random
	;~ and #&3f
	;~ pha
	;~ cmp #&2d
	;~ beq randomColorExit
	;~ cmp #&3d
	;~ beq randomColorExit

	;~ and #&0f
	;~ cmp #&0d
	;~ bcc randomColorExit

	;~ pla
	;~ bcs randomColor

;~ .randomColorExit

	;~ pla
	;~ rts
