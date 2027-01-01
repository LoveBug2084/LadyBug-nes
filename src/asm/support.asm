
;-------------------------------------------------------------------------------------------------------------------------------
; supporting code
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " support.asm"
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; bw - big endian word
;-------------------------------------------------------------------------------------------------------------------------------

macro	bw value16

	equb >value16
	equb <value16

endmacro



;-------------------------------------------------------------------------------------------------------------------------------
; vegData - string length and position
;-------------------------------------------------------------------------------------------------------------------------------

macro	vegData vegNameAddr, vegNameAddrNext

	vegScreenAddr = screenAddr + 10 * chrRow + ((24 - (vegNameAddrNext - vegNameAddr)) /2)

	equw vegScreenAddr
	equw vegNameAddr

endmacro



;-------------------------------------------------------------------------------------------------------------------------------
; enableRendering - setup everything needed to hopefully enable glitch free rendering
;-------------------------------------------------------------------------------------------------------------------------------

.enableRendering

	lda #>paletteAddr			; prevent palette corruption
	sta ppuAddr
	lda #<paletteAddr
	sta ppuAddr

	lda #_ppuCtrlNmiEnabledH		; setup ppu ctrl with nmi enabled and horizontal address mode
	sta ppuCtrl

	lda #<(xscroll)				; set x,y scroll offsets to center the screen
	sta ppuScroll
	lda #<(yscroll)
	sta ppuScroll

	lda #_ppuMaskEnable			; enable rendering
	sta ppuMask

	jsr spritesUpdate			; copy sprite data to oam memory

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawHex
;-------------------------------------------------------------------------------------------------------------------------------

.drawHex

	pha
	lsr a
	lsr a
	lsr a
	lsr a
	clc
	adc #chr0
	sta ppuData
	pla
	and #15
	clc
	adc #chr0
	sta ppuData
	rts



;-------------------------------------------------------------------------------------------------------------------------------
; spritesUpdate					copy sprites to oamSprites
;-------------------------------------------------------------------------------------------------------------------------------
; exit;			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.spritesUpdate

	lda pauseEnemy				; if pauseEnemy != 0 then copy sprites in forward order so that ladybug is above
	beq spritesUpdateReverse

;-------------------------------------------------------------------------------------------------------------------------------
; when enemies are paused copy sprites forward so that ladybug is above the enemies
; used for center bonus item, enemies freeze and ladybug can walk over them, also used in the death animation for the floating angel
;-------------------------------------------------------------------------------------------------------------------------------

.spritesUpdateForward

	ldy #spritesTotal - 1			; sprites index
	ldx #(spritesTotal - 1) * 8		; oam index

.spritesUpdateForwardLoop

	lda spritesDir, y			; if sprite is blanked
	and #spriteBlanking
	beq spritesUpdateForwardSprite

	lda #255				; then place it off screen
	sta oamSprites + 0, x
	sta oamSprites + 4, x
	jmp spritesUpdateForwardNext

.spritesUpdateForwardSprite

	lda spritesDir, y			; sprite tile = ((spritesDir and &3) + spritesImg) * 4
	and #%11
	clc
	adc spritesImg, y
	asl a
	asl a

	sta oamSprites + 1, x			; store tile, tile+2
	clc
	adc #2
	sta oamSprites + 5, x

	lda spritesAttr, y			; get sprite palette
	sta oamSprites + 2, x
	sta oamSprites + 6, x

	lda spritesX, y				; copy sprite x to oam
	sec
	sbc #<(xscroll + 4)
	sta oamSprites + 3, x
	clc
	adc #8
	sta oamSprites + 7, x

	lda spritesY, y				; copy sprite y to oam
	clc
	adc #<(yscroll + 12 - 1)
	sta oamSprites + 0, x
	sta oamSprites + 4, x

.spritesUpdateForwardNext

	txa					; point to next oam
	sec
	sbc #8
	tax

	dey					; next sprite
	bpl spritesUpdateForwardLoop

	rts

;-------------------------------------------------------------------------------------------------------------------------------
; when enemies are not paused copy sprites reversed so that ladybug is below the enemies
;-------------------------------------------------------------------------------------------------------------------------------

.spritesUpdateReverse

	ldy #spritesTotal - 1			; sprites index
	ldx #0					; oam index

.spritesUpdateReverseLoop

	lda spritesDir, y			; if sprite is blanked
	and #spriteBlanking
	beq spritesUpdateReverseSprite

	lda #255				; then place it off screen
	sta oamSprites + 0, x
	sta oamSprites + 4, x
	jmp spritesUpdateReverseNext

.spritesUpdateReverseSprite

	lda spritesDir, y			; sprite tile = ((spritesDir and &3) + spritesImg) * 4
	and #%11
	clc
	adc spritesImg, y
	asl a
	asl a

	sta oamSprites + 1, x			; store tile, tile+2
	clc
	adc #2
	sta oamSprites + 5, x

	lda spritesAttr, y			; get sprite palette
	sta oamSprites + 2, x
	sta oamSprites + 6, x

	lda spritesX, y				; copy sprite x to oam
	sec
	sbc #<(xscroll + 4)
	sta oamSprites + 3, x
	clc
	adc #8
	sta oamSprites + 7, x

	lda spritesY, y				; copy sprite y to oam
	clc
	adc #<(yscroll + 12 - 1)
	sta oamSprites + 0, x
	sta oamSprites + 4, x

.spritesUpdateReverseNext

	txa					; point to next oam
	clc
	adc #8
	tax

	dey					; next sprite
	bpl spritesUpdateReverseLoop

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; objectTimerUpdate				update object timer (25Hz)
;						handle change object mode and palette color when needed
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.objectTimerUpdatePalette			; palette colors for letters and hearts

	equb &21				; cyan-blue
	equb &16				; red
	equb &39				; light-yellow

.objectTimerUpdateDuration			; duration of the colors for letters and hearts

	equb objectModeBlueTime
	equb objectModeRedTime
	equb objectModeYellowTime

;-------------------------------------------------------------------------------------------------------------------------------
; decrement timer and if = 0 then change object mode/object color and reset timer for new mode
;-------------------------------------------------------------------------------------------------------------------------------

.objectTimerUpdate

	lda vsyncCounter			; if vsync counter and 1 = 0 (25Hz)
	and #1
	bne objectTimerUpdateExit

	dec objectModeTimer			; then objectModeTimer -= 1
	bne objectTimerUpdateExit		; if objectModeTimer = 0

	stx objectTimerUpdateSaveX		; save register

	ldx objectMode				; get current objectMode

	inx					; add 1
	cpx #objectModeYellow + 1		; if objectMode > objectModeYellow then objectMode = objectModeblue
	bne objectTimerUpdateColor
	ldx #objectModeBlue

.objectTimerUpdateColor

	stx objectMode				; update new objectMode

	stx vblankObjectPalette			; update object palette

	lda objectTimerUpdateDuration, x	; set objectModeTimer for new mode duration
	sta objectModeTimer

	ldx objectTimerUpdateSaveX		; restore register

.objectTimerUpdateExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; objectTimerUpdatePalette			set object palette to mode and clear flag
;-------------------------------------------------------------------------------------------------------------------------------

.objectPalette

	ldx vblankObjectPalette			; check if palette needs to be updated
	bpl objectPaletteUpdate

	rts

.objectPaletteUpdate

	lda #>(paletteAddr + 5)			; set palette address for the object color
	sta ppuAddr
	lda #<(paletteAddr + 5)
	sta ppuAddr

	lda objectTimerUpdatePalette, x		; update new object color palette
	sta ppuData

	lda #&ff				; clear the update flag
	sta vblankObjectPalette

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; chooseLetters					choose 3 random letters, make sure there are no duplicates
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			levelLetters + 0	random letter tile id
;			levelLetters + 1	random letter tile id
;			levelLetters + 2	random letter tile id
;-------------------------------------------------------------------------------------------------------------------------------

.chooseLetters

	jsr chooseLetterRandom			; pick 1st random letter
	sta levelLetters + 0			; and store it in 1st

.chooseLetters2nd

	jsr chooseLetterRandom			; pick 2nd random letter

	cmp levelLetters + 0			; if its the same as 1st then try again
	beq chooseLetters2nd

	sta levelLetters + 1			; else store it in 2nd

.chooseLetters3rd

	jsr chooseLetterRandom			; pick 3rd random letter

	cmp levelLetters + 0			; if its the same as 1st then try again
	beq chooseLetters3rd

	cmp levelLetters + 1			; if its the same as 2nd then try again
	beq chooseLetters3rd

	sta levelLetters + 2			; else store it in 3rd

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; chooseLetterRandom				pick a random number (0-9) and return with one of the 10 letter tile id's in A
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			random letter tile id
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.chooseLetterRandom

	jsr random				; pick a random number 0-15
	and #15
	cmp #10					; if its >= 10 then pick another
	bcs chooseLetterRandom
			 			; (carry is clear here so no need for clc)
	adc #objectTileIndex			; add object tile index for letters

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; enemyTimerUpdate				update the enemy timer, draw timer tile when needed
;						handle setting of the enemy release and zero crossing flags
;						also the enemy release warning sound
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed (call to drawTimerTile)
;			Y			destroyed (call to drawTimerTile)
;-------------------------------------------------------------------------------------------------------------------------------

.enemyTimerUpdate

	lda pauseEnemy				; if enemy movement is paused then return
	bne enemyTimerUpdateExit

	dec enemyTimerSpeedCounter		; bump enemy timer speed counter
	bne enemyTimerUpdateExit		; exit if not zero

	lda enemyTimerSpeed			; reset the enemy timer speed counter
	sta enemyTimerSpeedCounter

	lda enemyTimer				; enable a tile redraw next vblank
	sta vblankDrawTimer

	inc enemyTimer				; bump enemy timer position

	lda enemyTimer				; if enemyTimer >= enemyTimerMax + 1
	cmp #enemyTimerMax + 1
	bcc enemyTimerUpdateSound

	lda #0					; then reset enemy timer back to 0
	sta enemyTimer

	lda enemyReleaseEnable			; if enemy release is enabled
	beq enemyTimerUpdateSound
	sta enemyTimerZero			; then set enemyTimerZero flag

.enemyTimerUpdateSound

	jsr playSoundTimer			; play timer sound at selected volume

	lda enemyTimer				; if enemyTimer = top left
	cmp #enemyTimerTopLeft
	bne enemyTimerUpdateExit

	lda enemiesActive			; if all enemies are not yet active
	cmp #spritesTotal - 1
	beq enemyTimerUpdateExit

	lda #sfxEnemyWarning			; then play enemy release warning and set enemy release flag
	jsr playSound

	lda #&ff
	sta enemyReleaseEnable

.enemyTimerUpdateExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; initTileMap					copy map maze tiles to tileMap, count the number of dots and store in levelEdibles
;						place hearts in the map replacing dots
;						place letters in the map replacing dots
;						place skulls in map replacing dots
;						skulls are not edible so decrease levelEdibles by the number of skulls (in placeTileMapSkulls)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.initTileMapMazeTable

	equw map1, map2, map3			; address locations of the three maze maps

;-------------------------------------------------------------------------------------------------------------------------------

.initTileMap

	lda #0					; initialize edibles to 0
	sta levelEdibles

	lda mazeMap				; get maze map number (0 to 5)
	and #%0110				; remove bit 0 so that 0,1,2,3,4,5 becomes 0,0,2,2,4,4 (index into the 3 word maze list above)

	tay					; set start address of maze data using masked map number as index
	lda initTileMapMazeTable + 0, y
	sta initTileMapRead + 0
	lda initTileMapMazeTable + 1, y
	sta initTileMapRead + 1

	lda #<(tileMap + 24)			; set start address of tile map to row 1 column 1 (inside the timer tiles)
	sta initTileMapWrite + 0
	lda #>(tileMap + 24)
	sta initTileMapWrite + 1

	ldx #21 - 1				; 21 rows to copy

.initTileMapRow

	ldy #21 - 1				; 21 columns to copy

.initTileMapColumn

	lda (initTileMapRead), y		; copy tile from map data to tileMap
	sta (initTileMapWrite), y

	cmp #mapTileDot				; if its a dot
	bne initTileMapContinue

	inc levelEdibles			; then increment levelEdibles (count the dots)

.initTileMapContinue

	dey					; until all columns done
	bpl initTileMapColumn

	lda #21					; add 21 to map data address
	clc
	adc initTileMapRead + 0
	sta initTileMapRead + 0
	lda #0
	adc initTileMapRead + 1
	sta initTileMapRead + 1

	lda #23					; add 23 to tileMap address
	clc
	adc initTileMapWrite + 0
	sta initTileMapWrite + 0
	lda #0
	adc initTileMapWrite + 1
	sta initTileMapWrite + 1

	dex					; until all rows done
	bpl initTileMapRow

	ldx #attrMainGame			; choose attributes for game
	jsr initAttributes

	jsr placeTileMapHearts			; place 3 hearts at random positions in the tileMap (replacing dots)

	jsr placeTileMapLetters			; place 3 random letters at random positions in the tileMap (replacing dots)

	jmp placeTileMapSkulls			; place the correct number of skulls at random positions in the tileMap (replacing dots) and exit



;-------------------------------------------------------------------------------------------------------------------------------
; levelPalette				setup the palette for the current mazeMap
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------


mazePaletteTotal = 6				; maze palette total = 4 (this really should be a multiple of 3 so it stays in sync with the maps
mpt = mazePaletteTotal

.mazePaletteTable				; palette 0	palette 1	palette 2	palette 3	palette 4	palette 5

	equb &13, &00, &12, &13, &1b, &17	; dark-purple	grey		blue		dark-purple	dark-green	orange
	equb &25, &11, &15, &1b, &13, &0c	; pink		cyan-blue	red		green		purple		dark-cyan
	equb &20, &27, &28, &21, &28, &1a	; white		orange		orange		cyan-blue	orange		green

;-------------------------------------------------------------------------------------------------------------------------------

.bonusItemPaletteTable

	equb &00, &29, &39			; cucumber
	equb &14, &29, &30			; eggplant
	equb &17, &27, &29			; carrot
	equb &15, &29, &20			; radish
	equb &0a, &1a, &20			; parsley
	equb &16, &29, &20			; tomato
	equb &17, &28, &20			; pumpkin
	equb &17, &28, &38			; bamboo shoot
	equb &1a, &2a, &20			; japanese radish
	equb &17, &38, &20			; mushroom
	equb &18, &28, &20			; potato
	equb &2a, &19, &3a			; onion
	equb &3b, &19, &2a			; chinese cabbage
	equb &29, &24, &20			; turnip
	equb &19, &09, &20			; green chilli
	equb &1a, &2a, &3a			; celery
	equb &14, &04, &20			; sweet potato
	equb &1a, &2b, &20			; horseradish

;-------------------------------------------------------------------------------------------------------------------------------

.enemyPaletteTable

	equb &14, &2a, &20			; enemy 1
	equb &11, &2c, &20			; enemy 2
	equb &16, &3a, &20			; enemy 3
	equb &19, &2b, &20			; enemy 4
	equb &27, &39, &20			; enemy 5
	equb &16, &14, &39			; enemy 6
	equb &1c, &2c, &20			; enemy 7
	equb &12, &24, &20			; enemy 8

;-------------------------------------------------------------------------------------------------------------------------------
; set palete for the level
;-------------------------------------------------------------------------------------------------------------------------------

.levelPalette

	lda #>(paletteAddr + 1)			; set PPU address to start with background palette 0:1
	sta ppuAddr
	lda #<(paletteAddr + 1)
	sta ppuAddr

 	ldx mazePalette				; x = mazeMapPalette

	lda mazePaletteTable + 0, x		; 0:1 = dot color
	sta ppuData

	lda mazePaletteTable + mpt, x		; 0:2 = wall color
	sta ppuData

	lda mazePaletteTable + 2 * mpt, x	; 0:3 = turnstile color
	sta ppuData

	lda ppuData				; 1:0 skip
	lda ppuData				; 1:1 skip

	lda mazePaletteTable + mpt, x		; 1:2 = wall color
	sta ppuData

	lda mazePaletteTable + 2 * mpt, x	; 1:3 = turnstile color
	sta ppuData

	lda ppuData				; 2:0 skip
	lda ppuData				; 2:1 skip

	lda mazePaletteTable + mpt, x		; 2:2 = wall color
	sta ppuData

	lda mazePaletteTable + 2 * mpt, x	; 2:3 = turnstile color
	sta ppuData

	lda centerImage				; x = bonus item img * 3
	asl a
	adc centerImage
	tax

;-------------------------------------------------------------------------------------------------------------------------------
; set palette for the bonus item
;-------------------------------------------------------------------------------------------------------------------------------

	lda #>(paletteAddr + 29)		; set PPU address to sprite palette 3:1
	sta ppuAddr
	lda #<(paletteAddr + 29)
	sta ppuAddr

	lda bonusItemPaletteTable + 0, x	; set the fruit palette
	sta ppuData
	lda bonusItemPaletteTable + 1, x
	sta ppuData
	lda bonusItemPaletteTable + 2, x
	sta ppuData

;-------------------------------------------------------------------------------------------------------------------------------
; set palette for the enemy
;-------------------------------------------------------------------------------------------------------------------------------

.enemyPalette

	jsr random				; pick a random number 0-7
	and #7
	sta levelPalette0			; save it
	
.enemyPalette1

	jsr random				; pick a random number 0-7
	and #7

	cmp levelPalette0			; if its the same as the first then pick another
	beq enemyPalette1

	sta levelPalette1			; save it

	ldx level				; if level > 8
	cpx #9
	bcs enemyPaletteSet			; then use a random enemy palette
	
	dex					; use level -1 for palette selection
	txa
	sta levelPalette0
	sta levelPalette1

.enemyPaletteSet

	lda #>(paletteAddr + 21)		; set PPU address to sprite palette 1:1
	sta ppuAddr
	lda #<(paletteAddr + 21)
	sta ppuAddr

	lda levelPalette0
	jsr enemyPaletteWrite
	
	lda levelPalette1
	sta levelPalette0

	; continue down to enemyPaletteWrite

.enemyPaletteWrite

	asl a					; multiply by 3
	clc
	adc levelPalette0
	
	tax					; set the sprite palette index

	lda enemyPaletteTable + 0, x		; set the enemy palette
	sta ppuData
	lda enemyPaletteTable + 1, x
	sta ppuData
	lda enemyPaletteTable + 2, x
	sta ppuData

	lda ppuData				; skip background

.levelPaletteExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; initAttributes				fill the attribute table with selected color set
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	X			index to attribute table
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.initAttributesTable

; todo	fill these tables with the correct attributes once the actual game functions are written !
;	currently attrMainGame is correct

	attrMainGame = 0 * 8
	equb %11110000, %00000000, %00000000, %00000000, %00000000, %00000000, %00000000, %00001111

	attrMainMenu = 1 * 8
	equb %11110000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %00001111

	attrHighScoreTable = 2 * 8
	equb %11110000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %00001111

	attrIntro = 3 * 8
	equb %11110000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %00001111

	attrBonus = 4 * 8
	equb %11110000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %00001111

	attrGameOver = 5 * 8
	equb %11110000, %11111111, %11111111, %11111111, %11111111, %11111111, %11111111, %00001111

;-------------------------------------------------------------------------------------------------------------------------------

.initAttributes

	lda #>attributeAddr			; set ppu address to attribute
	sta ppuAddr
	lda #<attributeAddr
	sta ppuAddr

	ldy #8					; 8 rows to fill

.initAttributesRow

	lda initAttributesTable, x		; fill 8 columns
	sta ppuData
	sta ppuData
	sta ppuData
	sta ppuData
	sta ppuData
	sta ppuData
	sta ppuData
	sta ppuData

	inx					; advance to next attribute in table

	dey					; bump row count and loop back until all 8 rows complete
	bne initAttributesRow

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; initTimerTiles				fill the outer edges of tileMap with timer tiles and initialize enemyTimer to 0
;						clear enemy release flag and timer crossed zero flag
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		tileMapAddr		destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.initTimerTiles

	lda #mapTileTimerTopLeft + wallSolid	; store top left timer tile in tileMap
	sta tileMap

	lda #mapTileTimerTopRight + wallSolid	; store top right timer tile in tileMap
	sta tileMap + 22

	lda #mapTileTimerBottomLeft + wallSolid	; bottom left timer tile in tileMap
	sta tileMap + 22 * 23

	lda #mapTileTimerBottomRight + wallSolid; bottom right timer tile in tilemap
	sta tileMap + 22 * 23 + 22

	ldx #21					; 21 columns

.initTimerTilesHorizontal			; repeat

	lda #mapTileTimerTop + wallSolid	; store top timer tile in top row of tileMap
	sta tileMap, x

	lda #mapTileTimerBottom + wallSolid	; store bottom timer tile in bottom row of timeMap
	sta tileMap + 22 * 23, x

	dex					; next column
	bne initTimerTilesHorizontal		; until all columns 21-1 are done

	lda #lo(tileMap + 1 * 23)		; start at column 1 row 1 in tileMap
	sta tileMapAddr
	lda #hi(tileMap + 1 * 23)
	sta tileMapAddr + 1

	ldx #21					; 21 rows

.initTimerTilesVertical				; repeat

	lda #mapTileTimerLeft + wallSolid	; store left timer tile in column 0 of tileMap
	ldy #0
	sta (tileMapAddr), y

	lda #mapTileTimerRight + wallSolid	; store right timer tile in column 22 of tileMap
	ldy #22
	sta (tileMapAddr), y

	clc					; move to next row
	lda #23
	adc tileMapAddr
	sta tileMapAddr
	bcc initTimerTilesNextRow
	inc tileMapAddr + 1

.initTimerTilesNextRow

	dex					; until rows 1-21 done
	bne initTimerTilesVertical

	lda #0
	sta enemyTimer				; set enemy timer position to 0
	sta enemyReleaseEnable			; clear enemy release enable
	sta enemyTimerZero			; clear enemy timer crossed zero flag

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; tileMapfindDot				find a random tileMap location that contains a dot and isnt near a turnstile
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exits			A			destroyed
;			X			preserved
;			Y			destroyed
;			tileMapAddr		contains the tileMap address of the dot location
;			tileMapAttr		contains the attribute address of the dot location
;-------------------------------------------------------------------------------------------------------------------------------

.tileMapFindDotLo				; tileMap row low byte addresses

	for y,0,5
	equb <(tileMap + y * 4 * 23)
	next

.tileMapFindDotHi				; tileMap row high byte address

	for y,0,5
	equb >(tileMap + y * 4 * 23)
	next

;-------------------------------------------------------------------------------------------------------------------------------

.tileMapFindDot

	jsr random				; get random value 0-7 for the vertical position
	and #7

	cmp #6					; if its >= 6 then try again
	bcs tileMapFindDot

	tay

	lda tileMapFindDotLo, y			; convert to tileMap row address
	sta tileMapAddr
	lda tileMapFindDotHi, y
	sta tileMapAddr + 1

	tya					; convert to attribute row address

	asl a
	asl a
	asl a

	clc
	adc #<(attributeAddr + 8)
	sta tileMapAttr + 0
	lda #>(attributeAddr + 8)
	sta tileMapAttr + 1

.tileMapFindDotX

	jsr random				; get random value 0-7 for the horozintal position
	and #%00000111

	cmp #6					; if its >= 6 then try again
	bcs tileMapFindDotX

	tay					; save value

	asl a					; multiply by 4
	asl a

	adc tileMapAddr				; add to tileMapAddr so that it points to the top left of the 3x3 tile square to investigate
	sta tileMapAddr
	bcc tileMapFindDotCheck
	inc tileMapAddr + 1

.tileMapFindDotCheck

	tya					; add horizontal offset to tileMapAttr address
	clc
	adc tileMapAttr
	sta tileMapAttr
	lda #0
	adc tileMapAttr + 1
	sta tileMapAttr + 1

	ldy #24					; if center tile does not contain a dot then pick another location
	lda (tileMapAddr), y
	cmp #mapTileDot
	bne tileMapFindDot

	ldy #1					; if above center tile contains turnstile then pick another location
	lda (tileMapAddr), y
	and #wallSolid
	eor #wallTurnstile
	beq tileMapFindDot

	ldy #47					; if below center tile contains turnstile then pick another location
	lda (tileMapAddr), y
	and #wallSolid
	eor #wallTurnstile
	beq tileMapFindDot

	ldy #23					; if left of center tile contains turnstile then pick another location
	lda (tileMapAddr), y
	and #wallSolid
	eor #wallTurnstile
	beq tileMapFindDot

	ldy #25					; if right of center tile contains turnstile then pick another location
	lda (tileMapAddr), y
	and #wallSolid
	eor #wallTurnstile
	beq tileMapFindDot

;-------------------------------------------------------------------------------------------------------------------------------

	clc					; location found so adjust address to center tile that contained the dot
	lda #24
	adc tileMapAddr
	sta tileMapAddr
	bcc tileMapFindDotExit
	inc tileMapAddr + 1

;-------------------------------------------------------------------------------------------------------------------------------

.tileMapFindDotExit

	rts					; return




;-------------------------------------------------------------------------------------------------------------------------------
; placeAttribute				write the color attribute for the heart/letter/skull
;-------------------------------------------------------------------------------------------------------------------------------

.placeAttribute

	pha					; save the new attribute

	lda tileMapAttr + 1			; set the attribute address
	sta ppuAddr
	lda tileMapAttr
	sta ppuAddr

	lda ppuData				; dummy read stale ppuData

	lda ppuData				; get the current old attribute and save it
	sta placeAttributeSave

	lda tileMapAttr + 1			; set the attribute address
	sta ppuAddr
	lda tileMapAttr
	sta ppuAddr

	pla					; get the saved new attribute
	ora placeAttributeSave			; combine with the saved old attribute
	sta ppuData				; store the updated attribute

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; placeTileMapHearts				place 3 hearts at random locations in the map
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.placeTileMapHearts

	ldx #3					; 3 hearts

.placeTileMapHeartsLoop				; repeat

	jsr tileMapFindDot			; pick a random tileMap location containing a dot that isnt near a turnstile

	lda #mapTileHeart			; replace the dot with a heart
	ldy #0
	sta (tileMapAddr), y

	lda #heartAttr				; set the attribute color for the heart
	jsr placeAttribute

	dex					; until all hearts placed
	bne placeTileMapHeartsLoop

.placeTileMapHeartsExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; placeTileMapLetters				place 3 letters at random locations in the map
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.placeTileMapLetters

	ldx #3					; 3 letters

.placeTileMapLettersLoop			; repeat

	jsr tileMapFindDot			; pick a random tileMap location containing a dot that isnt near a turnstile

	lda levelLetters - 1, x			; replace dot with a letter from the levelLetters table
	ldy #0					; use levelLetters - 1 address because x index is 3,2,1 not 2,1,0
	sta (tileMapAddr), y

	lda #letterAttr				; set the attribute color for the letter
	jsr placeAttribute

	dex					; until all letters placed
	bne placeTileMapLettersLoop

.placeTileMapLettersExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; placeTileMapSkulls				place the correct number of skulls for the current level
;						at random locations in the map
;						also for each skull placed decrement the edible objects count because we are
;						replacing an edible dot with an inedible skull
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.placeTileMapSkulls

	ldx levelSkulls				; get number of skulls for level

.placeTileMapSkullsLoop				; repeat

	jsr tileMapFindDot			; pick a random tileMap location containing a dot that isnt near a turnstile

	lda #mapTileSkull			; replace dot with a skull
	ldy #0
	sta (tileMapAddr), y

	lda #skullAttr				; set the attribute color for the skull
	jsr placeAttribute

	dec levelEdibles			; decrement number of edible objects

	dex					; until all skulls placed
	bne placeTileMapSkullsLoop

.placeTileMapSkullsExit

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; initSprites					set all sprites as blanked and not moving
;						set all sprites as erased
;						set no active enemies
;						disable ladybug movement animation
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.initSprites

	ldx #spritesTotal - 1			; total number of sprites to initialize

.initSpritesLoop				; repeat

	lda #spriteBlanking + moveStop		; sprite blanked and not moving
	sta spritesDir, x

	dex
	bpl initSpritesLoop			; until all sprites initialized

	lda #0					; no active enemies yet
	sta enemiesActive

	sta animateLadybugActive		; disable ladybug movement animation

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; selectBank					select character rom bank and prevent bus conflict
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	X			bank number 0-3
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.selectBankTable

	equb 0,1,2,3

;-------------------------------------------------------------------------------------------------------------------------------

.selectBank

	txa
	sta selectBankTable, x			; select chr bank and prevent bus conflict

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; random					generate an 8 bit random number
;						random sequence length = 29462
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			8 bit random number from randomSeed + 1
;			X			preserved
;			Y			preserved
;			randomSeed		updated 16 bit seed value
;-------------------------------------------------------------------------------------------------------------------------------

.random

	lda randomSeed + 1
	asl a
	rol randomSeed
	sbc randomSeed
	sta randomSeed + 1
	rts



;-------------------------------------------------------------------------------------------------------------------------------
; wait for ppu vblank				check ppu status and wait for the vblank
;-------------------------------------------------------------------------------------------------------------------------------

.waitPpuVblank

	lda ppuStatus
	bpl waitPpuVblank

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; waitNmi					wait for nmi interrupt
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.waitNmi					; repeat

	lda vsyncCounter

.waitNmiLoop

	cmp vsyncCounter
	beq waitNmiLoop

	rts


;-------------------------------------------------------------------------------------------------------------------------------
; readJoypad					read joypad1 and store in playerInput
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			preserved
;			playerInput		bits 7 a, 6 b, 5 select, 4 start, 3 up, 2 down, 1 left, 0 right
;-------------------------------------------------------------------------------------------------------------------------------

.readJoypad

	ldx #9					; strobe high
	stx joypad1

	dex					; strobe low
	stx joypad1

.readJoypadLoop

	lda joypad1				; shift bit in from joypad

	lsr a					; and shift it out to playerInput
	rol playerInput

	dex					; repeat this until all 8 bits are shifted in
	bne readJoypadLoop

	rts



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
