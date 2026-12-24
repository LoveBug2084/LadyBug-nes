


;-------------------------------------------------------------------------------------------------------------------------------
; draw - drawing fuctions
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " draw.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; temporary code to be removed
;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawChrAddr
;~ .drawChr
;~ rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawTimerTile					change timer tile in tileMap (invert bit 0) and redraw tile on screen
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawTimerTile

	lda enemyTimer				; get current timer position * 2
	asl a
	tay

	ldx timerXYTable + 1, y			; x = timer tile y

	lda timerXYTable + 0, y			; a = timer tile x

	clc					; add timer tile x to screenRow(timer tile y + 4)
	adc screenRowLo + 4, x
	sta drawTimerTileAddr + 0
	lda #0
	adc screenRowHi + 4, x
	sta drawTimerTileAddr + 1

	sta ppuAddr				; set ppuAddr to screen address for timer tile
	lda drawTimerTileAddr
	sta ppuAddr
	lda ppuData				; dummy read ignore stale data

	lda ppuData				; get current tile from screen and save it
	pha

	lda drawTimerTileAddr + 1		; set ppuAdde to screen address for time tile
	sta ppuAddr
	lda drawTimerTileAddr
	sta ppuAddr

	pla					; flip bit 0 of the tile value to flip the tile color
	eor #%00000001

	sta ppuData				; write the tile back to the screen

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawCenterScore				draws vegetable score in the center box (if enabled)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawCenterScore

; todo

	rts

;~ lda centerScoreActive		; if centerScoreActive != 0 (active)
;~ beq drawCenterScoreExit

						;~ ; set draw position to the center box

;~ lda #lo(screenAddr + centerScoreX * chrColumn + centerScoreY * chrRow)
;~ sta drawChrMiniAddr
;~ lda #hi(screenAddr + centerScoreX * chrColumn + centerScoreY * chrRow)
;~ sta drawChrMiniAddr + 1

;~ lda centerScore			; draw the top 2 digits of vegetable bonus
;~ ;todo	jsr drawDecMini

;~ ;todo	lda #&00				; draw "00" and return
;~ ;todo	jmp drawDecMini

;~ .drawCenterScoreExit

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawLowerInfoDiamond				draw a diamond image (if enabled) or a blank image
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------

.drawLowerInfoDiamond

; todo

	rts

;~ stx drawSpriteSaveX			; save registers
;~ sty drawSpriteSaveY

;~ lda #0					; draw column from 0
;~ sta drawSpriteColumnVinit + 1

;~ lda #diamondTileHeight			; set height to diamondTileHeight
;~ sta drawSpriteColumnTileHeight + 1
;~ sta drawSpriteColumnVtest + 1

;~ lda #opcodeINX				; drawing normal so use INX instruction
;~ sta drawSpriteNextLineInstruction

;~ lda #diamondTileBytes			; store number of bytes for diamond tile in counter
;~ sta drawByteCount

;~ lda #lowerDiamondX			; set position for the lower diamond available
;~ sta drawSpriteX
;~ lda #lowerDiamondY
;~ sta drawSpriteY

;~ lda #spriteLowerDiamond			; set sprite to diamond image
;~ sta drawSpriteImg

;~ lda bonusDiamondEnable			; if diamond bonus not enabled
;~ bne drawLowerInfoDiamondExit

;~ inc drawSpriteImg			; then set sprite image to blank

;~ .drawLowerInfoDiamondExit

;~ ;	jmp drawSpriteGetAddr			; draw the diamond/blank image and return



;-------------------------------------------------------------------------------------------------------------------------------
; drawObjectScore				draws objectScoreImg at objectScoreX, objectScoreY (if enabled)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawObjectScore

; todo

	rts

;~ lda objectScoreX			; set position of object score
;~ sta drawSpriteX
;~ lda objectScoreY
;~ sta drawSpriteY

;~ lda objectScoreImg			; if objectScoreImg != 0
;~ beq drawObjectScoreExit

;~ ; todo	jmp drawSprite10x10			; then draw object score image

;~ .drawObjectScoreExit

;~ rts					; else return



;-------------------------------------------------------------------------------------------------------------------------------
; .drawMapTileSpace				draw map tile and advance screen address 8 bytes creating a 2 pixel extra space
;-------------------------------------------------------------------------------------------------------------------------------

.drawMapTileSpace

; todo

	rts

;~ jsr drawMapTile				; draw the tile

;~ lda #chrColumn				; leave space
;~ jmp drawMapTileAddrAdvance



;-------------------------------------------------------------------------------------------------------------------------------
; drawDec					draw A (binary base 100) as 2 digit decimal with leading zero blanking
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			value to display
;-------------------------------------------------------------------------------------------------------------------------------
; exit			ppuAddr			points to next chr position on screen
;			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		stack			1 byte stack space
;			drawDecTens		counter for tens digit
;-------------------------------------------------------------------------------------------------------------------------------

.drawDec

	pha					; save value

	lda #<(-1)				; set tens to -1
	sta drawDecTens

	sec					; set carry (-borrow) ready for subtraction

	pla					; get value

.drawDecLoop

	inc drawDecTens				; incremement tens

	sbc #10					; subtract 10
	bcs drawDecLoop

	adc #10

	pha					; save units

	lda drawDecTens				; draw tens
	jsr drawDigit

	pla					; get units

						; continue down to draw digit



;-------------------------------------------------------------------------------------------------------------------------------
; drawDigit					draw A digit, if blanking = 0 and digit = 0 draw a space
;						else set the blanking flag and draw the digit
;-------------------------------------------------------------------------------------------------------------------------------

.drawDigit

	beq drawDigitCheckBlanking		; if digit != 0 then disable leading zero blanking
	dec drawDigitBlanking

.drawDigitCheckBlanking

	bit drawDigitBlanking			; if leading zero blanking enabled
	bmi drawDigitNext

	lda #chrSpace				; then print a blank tile instead of digit 0
	beq drawDigitPrint			; !! beq used as bra, works because chrSpace = 0 !!

.drawDigitNext

	ora #chr0

.drawDigitPrint

	sta ppuData				; print digit or blank tile

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawScore					draw player score on screen
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawScore

	lda #score				; set address to score location
	sta drawScoreAddr

	lda #>(screenAddr + 16 + 27 * chrRow)	; set screen address to lower panel for score
	sta ppuAddr
	lda #<(screenAddr + 16 + 27 * chrRow)
	sta ppuAddr

.drawScoreDigits

	lda #0					; enable leading zero blanking
	sta drawDigitBlanking

	ldy #2					; draw top digits
	lda (drawScoreAddr), y
	jsr drawDec

	dey					; draw middle digits
	lda (drawScoreAddr), y
	jsr drawDec

	dey					; draw lower digits
	lda (drawScoreAddr), y
	jsr drawDec

	lda #chr0				; draw the final 0 digit
	sta ppuData

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawHighScore					draw highScore on screen
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawHighScore

	lda #highScore				; set address to highScore location
	sta drawScoreAddr

	lda #>(screenAddr + 16 + 28 * chrRow)	; set screen address to lower panel for high score
	sta ppuAddr
	lda #<(screenAddr + 16 + 28 * chrRow)
	sta ppuAddr

	jmp drawScoreDigits



;-------------------------------------------------------------------------------------------------------------------------------
; drawExtraTile					draw tile to screen, move to next tile position
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			tile img to be drawn
;			drawMapTileAddr		current screen location for tile
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			preserved
;			X			preserved
;			Y			preserved
;			drawMapTileAddr		points to next tile position on screen
;-------------------------------------------------------------------------------------------------------------------------------

.drawExtraTile

; todo

	rts

;~ sta drawMapTileSaveA			; preserve registers
;~ sty drawMapTileSaveY

;~ tay					; convert tile img number to extra tile address
;~ lda extraTileAddrLo, y
;~ sta drawMapTileRead + 1
;~ lda extraTileAddrHi, y
;~ sta drawMapTileRead + 2

;~ lda #mapTileBytes - 1			; regular 6 pixel map tile
;~ sta drawMapTileTransfer + 1

;~ bne drawMapTileTransfer			; draw the extra tile



;-------------------------------------------------------------------------------------------------------------------------------
; drawMapTile4Pixel				draw only 4 pixels wide tile skipping the last 2 pixel columns to screen, move to next tile position
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			tile img to be drawn
;			drawMapTileAddr		current screen location for tile
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			drawMapTileAddr		points to next tile position on screen
;-------------------------------------------------------------------------------------------------------------------------------

.drawMapTile4Pixel

; todo

	rts

;~ sta drawMapTileSaveA			; preserve registers
;~ sty drawMapTileSaveY

;~ and #%00111111				; remove wall flags bits 7,6

;~ .drawMapTileCalcAddr4pixel

;~ tay					; convert to mapTile index to address
;~ lda mapTileAddrLo, y
;~ sta drawMapTileRead + 1
;~ lda mapTileAddrHi, y
;~ sta drawMapTileRead + 2

;~ lda #(mapTileBytes - 1) - 8		; 4 pixel wide map tile (regular tile size - 8 bytes)
;~ sta drawMapTileTransfer + 1

;~ jmp drawMapTileTransfer



;-------------------------------------------------------------------------------------------------------------------------------
; drawMapTile					draw map tile to screen, move to next tile position
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			tile img to be drawn (bits 7,6 not used)
;			drawMapTileAddr		current screen location for tile
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			drawMapTileAddr		points to next tile position on screen
;-------------------------------------------------------------------------------------------------------------------------------

.drawMapTile

; todo

	rts

;~ sta drawMapTileSaveA			; preserve registers
;~ sty drawMapTileSaveY

;~ and #%00111111				; remove wall flag bits 7,6

;~ .drawMapTileCalcAddr

;~ cmp #objectTileIndex			; if its an object tile then use drawObjectTile instead
;~ bcs drawObjectTile

;~ tay					; convert to mapTile index to address
;~ lda mapTileAddrLo, y
;~ sta drawMapTileRead + 1
;~ lda mapTileAddrHi, y
;~ sta drawMapTileRead + 2

;~ lda #mapTileBytes - 1			; regular 6 pixel map tile
;~ sta drawMapTileTransfer + 1

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; transfer map tile data to screen
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawMapTileTransfer

;~ ;	ldy #dummy8				; bytes to transfer (previously setup)

;~ .drawMapTileRead				; repeat

;~ ;	lda dummy16, y				; read byte from tile (address previously setup)

;~ .drawMapTileWrite

;~ ;	sta dummy16, y				; write byte to screen (address previously setup)

;~ .drawMapTileContinue

;~ dey					; until all bytes copied
;~ bpl drawMapTileRead

;~ .drawMapTileNext

;~ clc					; add tile bytes to screen address for next tile
;~ lda drawMapTileTransfer + 1
;~ adc #1
;~ adc drawMapTileWrite + 1
;~ sta drawMapTileWrite + 1
;~ bcc drawMapTileExit
;~ inc drawMapTileWrite + 2

;~ .drawMapTileExit

;~ ldy drawMapTileSaveY			; restore registers
;~ lda drawMapTileSaveA

;~ rts					; return

;~ drawMapTileAddr = drawMapTileWrite + 1



;-------------------------------------------------------------------------------------------------------------------------------
; drawObjectTile				draw 8 pixel wide object tile to screen, move to next tile position
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			tile img to be drawn
;			drawObjectTileAddr	current screen location for tile
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			destroyed
;			drawObjectTileAddr	points to next tile position on screen
;-------------------------------------------------------------------------------------------------------------------------------

.drawObjectTile

; todo

	rts

;~ sec					; subtract starting index so that tile is indexed from 0
;~ sbc #objectTileIndex

;~ tay					; convert to objectTile index to address
;~ lda objectTileAddrLo, y
;~ sta drawMapTileRead + 1
;~ lda objectTileAddrHi, y
;~ sta drawMapTileRead + 2

;~ sec					; offset drawMapTileAddress -1 column because object tiles are 8 pixels wide
;~ lda drawMapTileAddr
;~ sbc #8
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
;~ sbc #0
;~ sta drawMapTileAddr + 1

;~ lda #objectTileBytes - 1		; number of bytes to transfer from tile to screen
;~ sta drawMapTileTransfer + 1

;~ bne drawMapTileTransfer			; go draw the tile (bne used as branch always)



;-------------------------------------------------------------------------------------------------------------------------------
; drawUpperInfo				draws the boxes that surround the special, extra and multiplier
;						followed by the actual bonus bit tiles
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

bonusBitsSpecial	= %01111111		; bit mask for special bits on bonusBits + 1
bonusBitsExtra		= %11111000		; bit mask for extra bits on bonusBits + 0

;-------------------------------------------------------------------------------------------------------------------------------

.drawUpperInfo

	jsr drawString				; set screen address for top boxes
	bw screenAddr + 2 * chrRow
	equb mapTileBonusRL
	equb mapTileBonusRT,mapTileBonusRT,mapTileBonusRT,mapTileBonusRT,mapTileBonusRT,mapTileBonusRT,mapTileBonusRT
	equb mapTileBonusRYM
	equb mapTileBonusYT,mapTileBonusYT,mapTileBonusYT,mapTileBonusYT,mapTileBonusYT
	equb mapTileBonusYCM
	equb mapTileBonusCT,mapTileBonusCT,mapTileBonusCT,mapTileBonusCT,mapTileBonusCT,mapTileBonusCT,mapTileBonusCT
	equb mapTileBonusCR
	equb end

	jsr drawString				; set screen address for posts
	bw screenAddr + 3 * chrRow
	equb mapTileBonusRP
	equb "       "
	equb mapTileBonusRYP
	equb "     "
	equb mapTileBonusYCP
	equb " ",mapTileMh," ",mapTileMh," ",mapTileMh," "
	equb mapTileBonusCP
	equb end

; contine to drawUpperInfoBonus



;-------------------------------------------------------------------------------------------------------------------------------
; drawUpperInfoBonus			draws the bonus letters and multipliers in the correct colors from bonusBits flags
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		bonusBitsCopy		copy of bonus bits while processing letter colors
;-------------------------------------------------------------------------------------------------------------------------------

.drawUpperInfoBonus

	stx drawUpperInfoBonusSaveX		; preserve registers
	sty drawUpperInfoBonusSaveY

	lda bonusBits + 0			; copy bonus bits (shifting everything left one bit to drop the unused bit 15)
	asl a
	sta bonusBitsCopy + 0
	lda bonusBits + 1
	rol a
	sta bonusBitsCopy + 1

; test code - create random bits in bonus

	jsr random
	sta bonusBitsCopy
	jsr random
	sta bonusBitsCopy + 1

; test code end

;-------------------------------------------------------------------------------------------------------------------------------
; draw the SPECIAL tiles
;-------------------------------------------------------------------------------------------------------------------------------

	jsr drawString				; setup screen address for bonus bit display
	bw screenAddr + 1 + 3 * chrRow
	equb end

	ldx #0					; index 0 for special
	ldy #7					; 7 letters
	jsr drawUpperInfoText			; draw letters for bonus bits in special

	lda ppuData				; skip one chr position

;-------------------------------------------------------------------------------------------------------------------------------
; draw the EXTRA tiles
;-------------------------------------------------------------------------------------------------------------------------------

	ldy #5					; 5 letters
	jsr drawUpperInfoText			; draw letters for bonus bits in extra

;-------------------------------------------------------------------------------------------------------------------------------
; draw the Multiplier tiles
;-------------------------------------------------------------------------------------------------------------------------------

.drawUpperInfoBonusMultiplier

; test code set multiplier to random value 0 - 3
	jsr random
	and #3
	sta scoreMultiplier
; test code end

	jsr drawString				; set screen address multiplier
	bw screenAddr + 15 + 3 * chrRow
	equb end

	ldy #0					; check the multiplier starting at 0 and ending at 3

.drawUpperInfoBonusMultiplierLoop

	tya					; get multiplier value (0-3)
	clc
	adc #mapTileMH1				; if this is the current multiplier then display multiplier number highlighted
	cpy scoreMultiplier
	beq drawUpperInfoBonusMultiplierTile
	tya					; else display it in cyan
	clc
	adc #mapTileMC1

.drawUpperInfoBonusMultiplierTile

	sta ppuData

	lda ppuData				; advance screen position 1 character

.drawUpperInfoBonusMultiplierNext

	iny					; next digit

	cpy #4					; until all 4 done
	bne drawUpperInfoBonusMultiplierLoop

	ldy drawUpperInfoBonusSaveY		; restore registers
	ldx drawUpperInfoBonusSaveX		; preserve registers

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawUpperInfoText			draw the illuminated/non-illuminated SPECIAL and EXTRA tiles
;-------------------------------------------------------------------------------------------------------------------------------

.drawUpperInfoText

	lda upperBonusText1, x			; choose text chr from table
	bit bonusBitsCopy + 1
	bmi drawUpperInfoTextChr
	lda upperBonusText0, x

.drawUpperInfoTextChr

	sta ppuData				; write chr to screen

	asl bonusBitsCopy + 0			; shift to next bonus bit
	rol bonusBitsCopy + 1

	inx					; next letter
	dey
	bne drawUpperInfoText

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

.upperBonusText1				; red special and yellow extra when not illuminated

	equb mapTileSs, mapTileSp, mapTileSe, mapTileSc, mapTileSi, mapTileSa, mapTileSl
	equb mapTileEe, mapTileEx, mapTileEt, mapTileEr, mapTileEa

.upperBonusText0				; red special and yellow extra when illuminated

	equb mapTileSS, mapTileSP, mapTileSE, mapTileSC, mapTileSI, mapTileSA, mapTileSL
	equb mapTileEE, mapTileEX, mapTileET, mapTileER, mapTileEA



;-------------------------------------------------------------------------------------------------------------------------------
; drawLowerInfo					draws the lower info panel showing
;
;						ladybug sprite
;						2 digit lives value (no leading zero blanking)
;						bonus object sprite (vegetable/diamond)
;						4 digit bonus object score for vegetable (no leading zero blanking) or !!!! for diamond score
;						2 digit level number with 'L' prefix (no leading zero blanking)
;						7 digit score (with leading zero blanking)
;						7 digit highScore (with leading zero blanking)
;						then continue through to the next function to draw highScore name or game over (during demo game)
;						bonus object/score will be either a vegetable and vegetable score or a diamond with 4 hearts replacing the score
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawLowerInfo

; test code - a quick and dirty and extremely inefficient way to place a sprite !!!

	lda #<(27 * 8 - yscroll - 1)		; y position a ladybug sprite at the bottom left
	sta oamSprites + &f0
	sta oamSprites + &f4
	lda #<(28 * 8 - yscroll - 1)
	sta oamSprites + &f8
	sta oamSprites + &fc

	lda #12					; index
	sta oamSprites + &f1
	lda #13
	sta oamSprites + &f5
	lda #14
	sta oamSprites + &f9
	lda #15
	sta oamSprites + &fd

	lda #0					; attributes
	sta oamSprites + &f2
	sta oamSprites + &f6
	sta oamSprites + &fa
	sta oamSprites + &fe

	lda #<(0 - xscroll)			; x position
	sta oamSprites + &f3
	sta oamSprites + &fb
	lda #<(8 - xscroll)
	sta oamSprites + &f7
	sta oamSprites + &ff

; test code end

	jsr drawLowerInfoLives			; disable leading zero blanking and draw 2 digit lives value

	jsr drawLowerInfoShields		; draw the current shields


;~ jsr drawLowerInfoDiamond			; draw a diamond if enabled else draw a space (see loader.asm)

;~ lda #34						; draw vegetable image to the right of ladybug
;~ sta drawSpriteX
;~ lda #23 * 8 + 6
;~ sta drawSpriteY

;~ jsr drawBonusItemVegetable

						; leading zero blanking already disabled from drawing the lives

	jsr drawString				; position just to the right of the bonus item
	bw screenAddr + 6 + 27 * chrRow
	equb end

	lda centerScoreDraw			; draw 2 digit center score value + 00
	jsr drawDec
	lda #0
	jsr drawDec

	jsr drawString				; position for the level
	bw screenAddr + 12 + 27 * chrRow
	equb "L#"

						; leading zero blanking already disabled

	lda level				; draw 2 digits level number
	jsr drawDec

	jsr drawScore				; enable leading zero blanking and draw score

	jsr drawHighScore			; enable leading zero blanking and draw high score

; continue down to draw demo mode or highscore name



;-------------------------------------------------------------------------------------------------------------------------------
; drawDemoModeOrName				draw demo mode or high score name
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawDemoModeOrName

	lda demoMode				; if demo mode then draw " GAME OVER"
	beq drawHighScoreName

	jsr drawString
	bw screenAddr + 6 + 28 * chrRow
	equs " GAME OVER#"

	rts

.drawHighScoreName

	jsr drawString				; else draw high score name
	bw screenAddr + 6 + 28 * chrRow
	equb end

	lda #lo(highScoreTable + 3)
	sta drawTextAddr + 0
	lda #Hi(highScoreTable + 3)
	sta drawTextAddr + 1

	jmp drawText



;-------------------------------------------------------------------------------------------------------------------------------
; drawLowerInfoLives				; draw lives value
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawLowerInfoLives

	lda #>(screenAddr + 2 + 27 * chrRow)	; position just to the right of the ladybug in the lower info pane;
	sta ppuAddr
	lda #<(screenAddr + 2 + 27 * chrRow)
	sta ppuAddr

	lda #&ff				; disable leading zero blanking
	sta drawDigitBlanking

	lda lives				; draw 2 digit lives value
	jmp drawDec



;-------------------------------------------------------------------------------------------------------------------------------
; drawLowerInfoShields				; if shield > 0 then draw a skull + shield value else draw 2 spaces
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawLowerInfoShields

	lda #>(screenAddr + 2 + 28 * chrRow)	; position just to the right of the ladybug in the lower info pane;
	sta ppuAddr
	lda #<(screenAddr + 2 + 28 * chrRow)
	sta ppuAddr

	lda shield				; if shield > 0
	beq drawLowerInfoShieldsEmpty

	clc					; draw the number of shields
	adc #chr0
	sta ppuData

	lda #mapTileSkull			; draw a skull
	sta ppuData

	rts					; return

.drawLowerInfoShieldsEmpty

	lda #chrSpace				; shield empty so draw 2 spaces
	sta ppuData
	sta ppuData
	
	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawTileMap					copy the contents of the tileMap to the screen memory
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawTileMap

	lda #<tileMap				; point to maze in tileMap
	sta drawTileMapRead + 0
	lda #>tileMap
	sta drawTileMapRead + 1

	lda #<(screenAddr + 4 * chrRow)		; start at screen column 0 row 4
	sta drawTileMapWrite + 0
	lda #>(screenAddr + 4 * chrRow)
	sta drawTileMapWrite + 1

	ldx #23					; 23 rows to copy

.drawTileMapRowLoop

	lda drawTileMapWrite + 1		; set row screen address
	sta ppuAddr
	lda drawTileMapWrite + 0
	sta ppuAddr

	ldy #0					; initialize column index

.drawTileMapColumnLoop

	lda (drawTileMapRead), y		; get tile from tileMap

	bpl drawTileMapColumnTile		; if bit = 0 then draw it

	and #%00111111				; otherwise remove bits 7 and 6 then draw

.drawTileMapColumnTile
	sta ppuData

	iny					; repeat until column done
	cpy #23
	bne drawTileMapColumnLoop

	tya					; move to next row in tileMap
	clc
	adc drawTileMapRead + 0
	sta drawTileMapRead + 0
	bcc drawTileMapNext
	inc drawTileMapRead + 1

.drawTileMapNext

	lda #chrRow				; move to next row on screen
	clc
	adc drawTileMapWrite + 0
	sta drawTileMapWrite + 0
	bcc drawTileMapNextRow
	inc drawTileMapWrite + 1

.drawTileMapNextRow

	dex					; until all rows done
	bne drawTileMapRowLoop

	rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawBonusItemCenter				draw vegetable sprite in center bug box (if enabled)
;						or draw diamond sprite (if enabled and correct level)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawBonusItemCenter

; todo

	rts

;~ lda bonusItemActive			; if bonus item not active then return
;~ bne drawBonusItemCenterActive

;~ rts

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusItemCenterActive

;~ lda #centerBoxX				; else set screen position to center box
;~ sta drawSpriteX
;~ lda #centerBoxY + 2
;~ sta drawSpriteY

;~ lda bonusDiamondEnable			; if bonusDiamondEnable == true
;~ beq drawBonusItemVegetable

;~ lda level				; if level >= bonusDiamondLevel
;~ cmp #bonusDiamondLevel
;~ bcc drawBonusItemVegetable

;~ lda #centerDiamond			; then draw a diamond and return
;~ bne drawSprite10x10			; (bne used as branch always)

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusItemVegetable

;~ lda centerImage			; else get the vegetable img

;~ ; continue down to drawSprite10x10 to draw the vegetable



;-------------------------------------------------------------------------------------------------------------------------------
; draw a 10x10 image at supplied coordinates
;-------------------------------------------------------------------------------------------------------------------------------

.drawSprite10x10

; todo

	rts

;~ sta drawSpriteImg			; store image number for sprite to be drawn

;~ stx drawSpriteSaveX			; save registers
;~ sty drawSpriteSaveY

;~ lda #0					; draw column from 0
;~ sta drawSpriteColumnVinit + 1

;~ lda #sprite10x10Height			; set height for the 10x10 pixel sprite
;~ sta drawSpriteColumnVtest + 1
;~ sta drawSpriteColumnTileHeight + 1

;~ ;	lda #opcodeINX				; drawing normal so use INX instruction
;~ sta drawSpriteNextLineInstruction

;~ lda #sprite10x10Bytes			; store number of bytes for sprite in counter
;~ sta drawByteCount

;~ bne drawSpriteGetAddr			; draw the 10x10 pixel sprite (bne used as branch always)



;-------------------------------------------------------------------------------------------------------------------------------
; drawSprite					draw sprite on screen
; drawSpriteFlipped				draw sprite on screen vertically flipped
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	drawSpriteImg		sprite to be drawn
;			drawSpriteX		x position of sprite
;			drawSpriteY		y position of sprite
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		drawSpriteScreenAddr	calculated screen position
;-------------------------------------------------------------------------------------------------------------------------------
; additional info:	3 will be automatically added to spriteImg when the x position requires a pixel shifted image
;			to select the alternate 1 pixel shifted version of the sprite
;-------------------------------------------------------------------------------------------------------------------------------

.drawSprite

; todo

	rts

;~ stx drawSpriteSaveX			; save registers
;~ sty drawSpriteSaveY

;~ lda #0					; draw column from 0 to spriteTileHeight - 1
;~ sta drawSpriteColumnVinit + 1

;~ lda #spriteTileHeight			; done when = spriteTileHeight
;~ sta drawSpriteColumnVtest + 1

;~ sta drawSpriteColumnTileHeight + 1	; set tile height to spriteTileHeight

;~ ;	lda #opcodeINX				; drawing normal so use INX instruction
;~ sta drawSpriteNextLineInstruction

;~ lda #spriteTileBytes			; store number of bytes in sprite in counter
;~ sta drawByteCount

;~ bne drawSpriteGetAddr			; contine to drawSprite code

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; setup drawing vertically mirrored sprite (flipped)
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteFlipped

;~ stx drawSpriteSaveX			; save registers
;~ sty drawSpriteSaveY

;~ lda #spriteTileHeight - 1		; draw column from spriteTileHeight - 1 to 0
;~ sta drawSpriteColumnVinit + 1

;~ lda #&ff				; done when < 0
;~ sta drawSpriteColumnVtest + 1

;~ lda #spriteTileHeight			; set tile height to spriteTileHeight
;~ sta drawSpriteColumnTileHeight + 1

;~ ;	lda #opcodeDEX				; drawing mirrored so use DEX instruction
;~ sta drawSpriteNextLineInstruction

;~ lda #spriteTileBytes			; store number of bytes in sprite in counter
;~ sta drawByteCount

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; convert sprite x and y coordinates to screen address
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteGetAddr

;~ jsr spriteToScreen			; convert sprite XY to screen address

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; setup address of sprite data from table
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda drawSpriteImg			; get sprite data address from spriteImg address table

;~ tay
;~ lda spriteImgAddrLo, y
;~ sta drawSpriteRead + 1
;~ lda spriteImgAddrHi, y
;~ sta drawSpriteRead + 2

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; setup screen address and offset for drawing
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteColumn

;~ lda drawSpriteY				; set y index to lowest 3 bits of y position
;~ and #7
;~ tay

;~ lda drawSpriteScreenAddr		; setup screen address for writing
;~ sta drawSpriteWrite + 1
;~ lda drawSpriteScreenAddr + 1
;~ sta drawSpriteWrite + 2

;~ .drawSpriteColumnVinit

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; data value of following instruction modified by drawSprite/drawSpriteVflip/drawBonusItemCenter etc
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ ;	ldx #dummy8				; get initial vertical value

;~ .drawSpriteRead

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; sprite source address value of following intruction is setup by previous code
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ ;	lda dummy16, x				; read byte from sprite (address previously setup)

;~ .drawSpriteWrite

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; screen destination address value of following intruction is setup by previous code
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ ;	sta dummy16, y				; write byte to screen (address previously setup)

;~ .drawSpriteNextLine

;~ iny					; move to next line down on screen

;~ tya
;~ and #7					; check if row adjustment needed
;~ bne drawSpriteCount

;~ clc					; adjust screen address for next row
;~ lda drawSpriteWrite + 1
;~ adc #lo(chrRow)
;~ sta drawSpriteWrite + 1
;~ lda drawSpriteWrite + 2
;~ adc #hi(chrRow)
;~ sta drawSpriteWrite + 2

;~ ldy #0					; zero y index for start of next row

;~ .drawSpriteCount

;~ dec drawByteCount			; bump sprite byte counter
;~ beq drawSpriteExit			; exit if all bytes drawn

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; the following instruction is replaced with INX or DEX by drawSprite/drawSpriteVflip/drawBonusItemCenter for normal or mirrored drawing mode
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteNextLineInstruction

;~ nop

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; the value in the following instruction is replaced by drawSprite/drawSpriteVflip/drawBonusItemCenter
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteColumnVtest

;~ ;	cpx #dummy8
;~ bne drawSpriteRead			; if still processing column then continue reading and writing sprite data

;~ clc					; adjust sprite address for next column
;~ lda drawSpriteRead + 1

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; the value in the following instruction modified by drawSprite/drawSpriteVflip/drawBonusItemCenter
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawSpriteColumnTileHeight

;~ ;	adc #dummy8				; adjust sprite data address for next column
;~ sta drawSpriteRead + 1
;~ bcc drawSpriteColumnTileHeightNext
;~ inc drawSpriteRead + 2

;~ .drawSpriteColumnTileHeightNext

;~ clc					; adjust screen address for next column and loop back to do next column
;~ lda drawSpriteScreenAddr
;~ adc #8
;~ sta drawSpriteScreenAddr
;~ bcc drawSpriteColumn
;~ inc drawSpriteScreenAddr + 1
;~ bpl drawSpriteColumn

;~ .drawSpriteExit

;~ ldx drawSpriteSaveX			; restore registers
;~ ldy drawSpriteSaveY

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawDecMini					draw 2 digits of BCD mini chr tiles
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			value to display
;			drawChrMiniAddr		screen address to draw
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			y			preserved
;			drawChrMiniAddr		points to next mini chr tile position on screen
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		stack			1 byte stack space
;-------------------------------------------------------------------------------------------------------------------------------

.drawDecMini

; todo

	rts

;~ pha					; save value

;~ lsr a					; draw high nybble
;~ lsr a
;~ lsr a
;~ lsr a
;~ jsr drawChrMini

;~ pla					; get value

;~ and #%00001111				; draw low nybble

;~ ; continue on into drawChrMini for the low nybble



;-------------------------------------------------------------------------------------------------------------------------------
; drawChrMini					draw mini chr to screen, move to next chr position
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			chr to be drawn 0-9
;			drawChrMiniAddr		screen address for chr
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			drawChrMiniAddr		points to next chr position
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		drawChrSaveX		storage to preserve X
;			drawChrSaveY		storage to preserve Y
;-------------------------------------------------------------------------------------------------------------------------------

.drawChrMini

; todo

	rts

;~ stx drawChrSaveX			; save registers
;~ sty drawChrSaveY

;~ asl a					; tile address = A * 16 + miniFontBin
;~ asl a
;~ asl a
;~ asl a
;~ adc #lo(miniFontBin)			; (carry is clear here so no need for clc)
;~ sta drawChrMiniLoop + 1
;~ lda #0
;~ adc #hi(miniFontBin)
;~ sta drawChrMiniLoop + 2

;~ ldy #miniFontBytes - 1			; number of bytes to transfer

;~ .drawChrMiniLoop				; repeat

;~ ;	lda dummy16, y				; get byte from minifont (address previously setup)

;~ .drawChrMiniWrite

;~ ;	sta dummy16, y				; store it on screen (address previously setup)

;~ dey
;~ bpl drawChrMiniLoop			; until all bytes transferred

;~ lda #miniFontBytes			; move to next chr position
;~ clc
;~ adc drawChrMiniWrite + 1
;~ sta drawChrMiniWrite + 1
;~ bcc drawChrMiniExit
;~ inc drawChrMiniWrite + 2

;~ .drawChrMiniExit

;~ ldy drawChrSaveY			; restore registers
;~ ldx drawChrSaveX

;~ rts					; return

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; alias to draw address
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ drawChrMiniAddr = drawChrMiniWrite + 1




;-------------------------------------------------------------------------------------------------------------------------------
; drawMapTileAddrAdvance			advance the drawMapTileAddr by value in accumilator
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			value to add to drawMapTileAddr
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			drawMapTileAddr		advanced by value in A
;-------------------------------------------------------------------------------------------------------------------------------

.drawMapTileAddrAdvance

; todo

	rts

;~ clc					; add value in A to mapTileAddr
;~ adc drawMapTileAddr
;~ sta drawMapTileAddr
;~ bcc drawMapTileAddrAdvanceExit
;~ inc drawMapTileAddr + 1

;~ .drawMapTileAddrAdvanceExit

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawFlowers					draw two flowers at supplied row
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			vertical row for flowers
;-------------------------------------------------------------------------------------------------------------------------------

.drawFlowers

; todo

	rts

;~ pha					; save row position for 2nd flower
;~ tay

;~ lda screenRowLo, y			; calculate address
;~ clc
;~ adc #lo(1 * chrColumn)
;~ sta drawMapTileAddr + 0
;~ lda screenRowHi, y
;~ adc #hi(1 * chrColumn)
;~ sta drawMapTileAddr + 1

;~ jsr drawRandomFlower			; draw a random flower

;~ pla					; restore row position
;~ tay

;~ lda screenRowLo, y			; calculate address
;~ clc
;~ adc #lo(20 * chrColumn)
;~ sta drawMapTileAddr + 0
;~ lda screenRowHi, y
;~ adc #hi(20 * chrColumn)
;~ sta drawMapTileAddr + 1

;~ ; continue down to drawRandomFlower



;-------------------------------------------------------------------------------------------------------------------------------
; .drawRandomFlower				draw a single random flower at the current drawMapTileAddr
;-------------------------------------------------------------------------------------------------------------------------------

.drawRandomFlower

; todo

	rts

;~ jsr random				; pick random number 0,4,8,12
;~ and #%00001100

;~ tay					; use as index for flower tile table

;~ lda drawRandomFlowerTile + 0, y		; draw top left
;~ jsr drawExtraTile

;~ lda drawRandomFlowerTile + 1, y		; draw top right
;~ jsr drawExtraTile

;~ clc					; move to next row
;~ lda drawMapTileAddr
;~ adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
;~ adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

;~ lda drawRandomFlowerTile + 2, y		; draw bottom left
;~ jsr drawExtraTile

;~ lda drawRandomFlowerTile + 3, y		; draw bottom right
;~ jsr drawExtraTile

;~ clc					; move to next row
;~ lda drawMapTileAddr
;~ adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
;~ adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

;~ lda #extraTileLeafL			; draw leaves and return
;~ jsr drawExtraTile

;~ lda #extraTileLeafR
;~ jmp drawExtraTile

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawRandomFlowerTile				; top left, top right, bottom left, bottom right tiles for the 4 different flower types

;~ equb extraTileFlower0TL, extraTileFlower0TR, extraTileFlower0BL, extraTileFlower0BR
;~ equb extraTileFlower1TL, extraTileFlower1TR, extraTileFlower1BL, extraTileFlower1BR
;~ equb extraTileFlower2TL, extraTileFlower2TR, extraTileFlower2BL, extraTileFlower2BR
;~ equb extraTileFlower3TL, extraTileFlower3TR, extraTileFlower3BL, extraTileFlower3BR



;-------------------------------------------------------------------------------------------------------------------------------
; mainMenuDraw					draw everything on main menu screen
;-------------------------------------------------------------------------------------------------------------------------------

.mainMenuDraw

; todo

	rts

;~ lda #idleTimeDemo			; reset the idle timeout
;~ sta idleCounter

;~ jsr initMiddle				; initialize and draw empty playfield with timer, initialize all sprites as blanked and erased

;~ jsr mainMenuDrawLogo			; draw the ladybug logo

;~ lda #2					; draw two random flowers at screen row 2
;~ jsr drawFlowers

;~ jsr mainMenuDrawText			; draw the menu text

;~ jsr mainMenuDrawSettings		; draw the current settings

;~ jmp mainMenuDrawEnemies			; place 4 enemies on screen and return



;-------------------------------------------------------------------------------------------------------------------------------
; drawScoreTable				draw the high score table page and wait for start or esc to be pressed or idle timer timeout
;-------------------------------------------------------------------------------------------------------------------------------

.drawScoreTable

; todo

	rts

;~ lda #idleTimeScoreTable			; reset the idle timeout
;~ sta idleCounter

;~ lda #&ff				; make sure the next idle from the main menu is a demo game
;~ sta idleMode

;~ jsr initMiddle				; initialize and draw empty playfield with timer, initialize all sprites as blanked and erased

;~ jsr drawString				; draw 3 red hearts, "BEST PLAYERS" in skull color, 3 red hearts
;~ bw screenAddr + 2 + 8 + 1 * chrColumn + 3 * chrRow
;~ equs colorRed, chrHeart,chrHeart,chrHeart, colorSkull, " BEST PLAYERS ", colorRed, chrHeart,chrHeart,chrHeart, end

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr drawString				; position cursor for start of high score table
;~ bw screenAddr + 2 + 8 + 2 * chrColumn + 5 * chrRow
;~ equb end

;~ ldx #8					; 8 high scores and names to display

;~ lda #lo(highScoreTable)			; start at 1st entry
;~ sta highScorePtr
;~ lda #hi(highScoreTable)
;~ sta highScorePtr + 1

;~ .drawScoreTableLoop				; repeat

;~ jsr drawScoreTableBlanking		; draw score with leading zero blanking

;~ lda #' '				; space
;~ jsr drawChr

;~ .drawScoreTableName

;~ lda #pixelsSpecial0			; draw name
;~ sta drawChrColor
;~ lda highScorePtr
;~ clc
;~ adc #3
;~ sta drawTextAddr
;~ lda highScorePtr + 1
;~ sta drawTextAddr + 1
;~ jsr drawText

;~ lda drawScoreTableName + 1		; alternate name color
;~ eor #pixelsSpecial0 eor pixelsSpecial1
;~ sta drawScoreTableName + 1

;~ lda drawChrAddr				; advance two rows (46 characters) minus 18 characters (7 for score, 1 space, 10 for name)
;~ clc
;~ adc #lo((46 - 18) * chrColumn)
;~ sta drawChrAddr
;~ lda drawChrAddr + 1
;~ adc #hi((46 - 18) * chrColumn)
;~ sta drawChrAddr + 1

;~ lda highScorePtr			; advance 14 bytes to next high score entry (3 bytes score, 10 bytes name, 1 byte terminator)
;~ clc
;~ adc #14
;~ sta highScorePtr

;~ dex					; until all 8 entrys processed
;~ bne drawScoreTableLoop

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr drawString				; draw "> MENU <"
;~ bw screenAddr + 2 + 8 + 7 * chrColumn + 21 * chrRow
;~ ;	equs colorSpecial0, chrRight, colorSkull, " MENU ", colorSpecial0, chrLeft, end

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; do functions and wait for key release
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTableRelease

;~ lda idleCounter				; if idle counter timed out then return
;~ beq drawScoreTableExit

;~ jsr drawScoreTableFunctions		; update colors and scan keyboard

;~ bne drawScoreTableRelease		; if key pressed then wait for key release

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; do functions and wait for start/esc pressed
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTablePress

;~ jsr drawScoreTableFunctions		; update colors and scan keyboard

;~ cmp #keyBitStart			; if start or esc pressed then return
;~ beq drawScoreTableExit

;~ cmp #keyBitEsc
;~ beq drawScoreTableExit

;~ lda idleCounter				; else if idle counter timed out then return
;~ bne drawScoreTablePress			; else loop back and wait for key press

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTableExit

;~ jsr playSoundSilence			; kill any sounds playing

;~ lda idleCounter				; if idle counter timed out then return silently
;~ bne drawScoreTableExitSound

;~ rts

;~ .drawScoreTableExitSound

;~ lda #sfxTurnstile			; else play sound effect and return
;~ jmp playSound



;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; drawScoreTableBlanking			draw the score with leading zero blanking
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTableBlanking

;~ lda #0					; enable leading zero blanking
;~ sta drawScoreTableZero

;~ ldy #2					; index to score bytes

;~ .drawScoreTableBlankingColor

;~ lda #pixelsExtra0			; set score color
;~ sta drawChrColor

;~ .drawScoreTableBlankingPrint			; repeat

;~ lda (highScorePtr), y			; draw pair of digits
;~ pha
;~ lsr a
;~ lsr a
;~ lsr a
;~ lsr a
;~ jsr drawScoreTableBlankingDigit
;~ pla
;~ and #%00001111
;~ jsr drawScoreTableBlankingDigit

;~ dey					; until all pairs displayed
;~ bpl drawScoreTableBlankingPrint

;~ lda #'0'				; draw final 0 digit
;~ jsr drawChr

;~ lda drawScoreTableBlankingColor + 1	; alternate score color
;~ eor #pixelsExtra0 eor pixelsExtra1
;~ sta drawScoreTableBlankingColor + 1

;~ rts					; return



;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; drawScoreTableBlankingDigit			draw a single digit with leading zero blanking
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTableBlankingDigit

;~ bne drawScoreTableBlankingDigitNotZero	; if digit is a zero and if leading zero blanking is enabled
;~ bit drawScoreTableZero
;~ bmi drawScoreTableBlankingDigitNotZero

;~ lda #' '				; then draw a space and return
;~ jmp drawChr

;~ .drawScoreTableBlankingDigitNotZero

;~ ora #'0'				; else draw the digit
;~ jsr drawChr

;~ lda #&ff				; digit was drawn so disable leading zero blanking
;~ sta drawScoreTableZero

;~ rts					; return



;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; drawScoreTableFunctions			wait for interrupts, process sound, update colors, scan keyboard/joystick
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawScoreTableFunctions

;~ jsr waitNmi				; wait for nmi vblank interrupt

;~ jsr processSound			; process sound effects and music

;~ jsr skullColorUpdate			; update the skull palette color

;~ jsr bonusColorUpdate			; update the bonus letters palette colors

;~ jsr joystick				; read keyboard input and joystick (if enabled)

;~ lda playerInput				; return with input bits
;~ rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawLevelIntro
;-------------------------------------------------------------------------------------------------------------------------------

.drawLevelIntro

; todo

	rts

;~ lda #levelIntroTime			; set display time
;~ sta pauseCounter

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; initialize screen, sprites and palette
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr initMiddle				; initialize and draw empty playfield with timer, initialize all sprites as blanked and erased

;~ lda #palObject + palCyan		; set letters and hearts to cyan
;~ ;	sta ulaPalette

;~ jsr skullColorUpdate			; update the skull palette color (make sure skull is show as red when shield is enabled)

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the level text and number
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr drawString				; draw level text
;~ bw screenAddr + 2 + 8 + 7 * chrColumn + 4 * chrRow
;~ equs colorGreen, "LEVEL ", colorMagenta, end

;~ lda level				; draw 2 digit level number
;~ jsr drawDec

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the vegetable image and value
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda #72					; draw vegetable sprite
;~ sta drawSpriteX
;~ lda #5 * 8 + 2
;~ sta drawSpriteY
;~ jsr drawBonusItemVegetable

;~ jsr drawString				; draw vegetable score value in white
;~ bw screenAddr + 2 + 8 + 10 * chrColumn + 6 * chrRow
;~ equb colorWhite, end

;~ lda centerScore			; draw top 2 digits vegetable score
;~ jsr drawDec

;~ lda #&00				; draw 00
;~ jsr drawDec

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw vegetable name centered
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda #pixelsYellow			; set text color to yellow
;~ sta drawChrColor

;~ lda centerImage			; index = centerImage * 4
;~ asl a
;~ asl a
;~ tax

;~ lda vegetableAddr, x			; get vegetable name screen draw address
;~ sta drawChrAddr
;~ lda vegetableAddr + 1, x
;~ sta drawChrAddr + 1

;~ lda vegetableAddr + 2, x		; get vegetable name string address
;~ sta drawTextAddr
;~ lda vegetableAddr + 3, x
;~ sta drawTextAddr + 1

;~ jsr drawText				; draw the vegetable name string

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; calculate the address to center the skulls
;~ ;-------------------------------------------------------------------------------------------------------------------------------

						; start with center position

;~ lda #lo(screenAddr + 12 * chrColumn + 11 * chrRow)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 12 * chrColumn + 11 * chrRow)
;~ sta drawMapTileAddr + 1

;~ ldx levelSkulls				; get number of skulls

;~ .drawLevelIntroSkullAddr			; repeat

;~ sec					; for each skull subtract chrColumn from the address
;~ lda drawMapTileAddr
;~ sbc #chrColumn
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
;~ sbc #0
;~ sta drawMapTileAddr + 1

;~ dex					; until all skulls done
;~ bne drawLevelIntroSkullAddr

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the skulls
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ ldx levelSkulls				; get the number of skulls

;~ .drawLevelIntroSkullImg				; repeat

;~ lda #mapTileSkull			; draw the skull and leave a gap
;~ jsr drawMapTileSpace

;~ dex					; until all skulls done
;~ bne drawLevelIntroSkullImg

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the letters
;~ ;-------------------------------------------------------------------------------------------------------------------------------

						;~ ; set screen position

;~ lda #lo(screenAddr + 9 * chrColumn + 14 * chrRow)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 9 * chrColumn + 14 * chrRow)
;~ sta drawMapTileAddr + 1

;~ ldx #2					; start at last letter

;~ .drawLevelIntroLettersImg			; repeat

;~ lda levelLetters, x			; draw a letter from the list and leave a space
;~ jsr drawMapTileSpace

;~ dex					; until all letters done
;~ bpl drawLevelIntroLettersImg

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the hearts
;~ ;-------------------------------------------------------------------------------------------------------------------------------

						;~ ; set screen position

;~ lda #lo(screenAddr + 9 * chrColumn + 17 * chrRow)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 9 * chrColumn + 17 * chrRow)
;~ sta drawMapTileAddr + 1

;~ ldx #3					; 3 hearts to draw

;~ .drawLevelIntroHeartsImg			; repeat

;~ lda #mapTileHeart			; draw a heart and leave a space
;~ jsr drawMapTileSpace

;~ dex					; until all hearts done
;~ bne drawLevelIntroHeartsImg

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; if shield != 0 then draw "SHIELD " in red and number of shield rounds remaining in white
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda shield				; if shields available then
;~ beq drawLevelIntroGoodLuck

;~ jsr drawString				; draw "SHIELD " in red and number of shields in white
;~ bw screenAddr + 2 + 7 * chrColumn + 20 * chrRow
;~ equs colorRed, "SHIELD ", colorWhite, end

;~ lda shield
;~ jsr drawDec

;~ jmp drawLevelIntroWait

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; else draw draw "GOOD LUCK" in red
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawLevelIntroGoodLuck

;~ jsr drawString				; else draw "GOOD LUCK" in red
;~ bw screenAddr + 2 + 7 * chrColumn + 20 * chrRow
;~ equs colorRed, "GOOD LUCK", end

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; process sound and colors until level intro time expires
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawLevelIntroWait				; repeat

;~ jsr waitNmi				; wait for nmi vblank interrupt

;~ jsr processSound			; process sound effects and music

;~ jsr skullColorUpdate			; update the skull palette color

;~ jsr bonusColorUpdate			; update the bonus letters palette colors

;~ jsr drawScore				; draw score (1 digit per loop)

;~ lda pauseCounter			; until pause time expires
;~ bne drawLevelIntroWait

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawBonusGraphics				draw the bonus screen flowers from the list and also 3 skulls if its a special bonus
;-------------------------------------------------------------------------------------------------------------------------------

.drawBonusGraphicsList				; screen positions for 16 flowers

	equw screenAddr +  5 * chrRow +  1 * chrColumn
	equw screenAddr +  4 * chrRow +  3 * chrColumn
	equw screenAddr +  3 * chrRow +  7 * chrColumn
	equw screenAddr +  3 * chrRow +  9 * chrColumn
	equw screenAddr +  3 * chrRow + 12 * chrColumn
	equw screenAddr +  3 * chrRow + 14 * chrColumn
	equw screenAddr +  4 * chrRow + 18 * chrColumn
	equw screenAddr +  5 * chrRow + 20 * chrColumn
	equw screenAddr + 10 * chrRow +  1 * chrColumn
	equw screenAddr + 11 * chrRow +  3 * chrColumn
	equw screenAddr + 12 * chrRow +  7 * chrColumn
	equw screenAddr + 12 * chrRow +  9 * chrColumn
	equw screenAddr + 12 * chrRow + 12 * chrColumn
	equw screenAddr + 12 * chrRow + 14 * chrColumn
	equw screenAddr + 11 * chrRow + 18 * chrColumn
	equw screenAddr + 10 * chrRow + 20 * chrColumn

;-------------------------------------------------------------------------------------------------------------------------------
; draw 3 skulls if its a special bonus screen
;-------------------------------------------------------------------------------------------------------------------------------

.drawBonusGraphics

; todo

	rts

;~ lda bonusSpecialActive			; if special bonus is active then set skull palette to red and draw some skulls in ladybugs path
;~ beq drawBonusGraphicsFlowers

;~ lda #palSkull + palRed			; set skull palette to red
;~ ;	sta ulaPalette

;~ lda #lo(screenAddr + 9 * chrRow + 9 * chrColumn)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 9 * chrRow + 9 * chrColumn)
;~ sta drawMapTileAddr + 1

;~ ldx #3

;~ .drawBonusGraphicsSkulls

;~ lda #mapTileSkull			; draw a skull and leave a space
;~ jsr drawMapTileSpace

;~ dex
;~ bne drawBonusGraphicsSkulls

;~ lda #mapTileSkull			; and place them in the tile map so ladybug can pass over and redraw them
;~ sta tileMap + 8 * 23 + 9
;~ sta tileMap + 8 * 23 + 11
;~ sta tileMap + 8 * 23 + 13

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; draw the flowers (same for all bonus screens)
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusGraphicsFlowers

;~ ldx #0					; index into flower positions

;~ .drawBonusGraphicsLoop				; repeat

;~ lda drawBonusGraphicsList, x		; get low byte address from table
;~ sta drawMapTileAddr + 0
;~ inx

;~ lda drawBonusGraphicsList, x		; get high byte address from table
;~ sta drawMapTileAddr + 1
;~ inx

;~ jsr drawRandomFlower			; draw a single random flower

;~ cpx #16 * 2				; until all flowers drawn
;~ bne drawBonusGraphicsLoop

;~ .drawBonusGraphicsExit

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; drawBonusScreen
;-------------------------------------------------------------------------------------------------------------------------------

.drawBonusScreen

; todo

	rts

;~ lda #bonusTime				; set display time
;~ sta pauseCounter

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; initialize playfieldMiddle
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr initMiddle				; initialize and draw empty playfield with timer, initialize all sprites as blanked and erased

;~ jsr drawBonusGraphics			; draw the bonus screen graphics

;~ ldy #15					; draw congratulations on row 15
;~ jsr drawCongratulations

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; special bonus text, skulls, play special bonus music
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda bonusSpecialActive			; if special bonus active then draw special bonus text
;~ bne drawBonusScreenSpecialActive
;~ jmp drawBonusScreenExtra

;~ .drawBonusScreenSpecialActive

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 2 * chrColumn + 18 * chrRow
;~ equs colorMagenta, "YOU WIN ", colorWhite, end

;~ lda #(bonusSpecialScore and 15) + '0'
;~ jsr drawChr
;~ lda #&00
;~ jsr drawDec
;~ lda #&00
;~ jsr drawDec
;~ lda #'0'
;~ jsr drawChr

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 17 * chrColumn + 18 * chrRow
;~ equs colorMagenta, "PTS", end

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 4 * chrColumn + 20 * chrRow
;~ equs colorYellow, "AND", end

;~ if (bonusSpecialShield and 15) = 1

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 8 * chrColumn + 20 * chrRow
;~ equb colorWhite, end

;~ lda #(bonusSpecialShield and 15) + '0'
;~ jsr drawChr

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 10 * chrColumn + 20 * chrRow
;~ equs colorYellow, "SHIELD", end

;~ lda #lo(screenAddr + 8 + 17 * chrColumn + 20 * chrRow)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 8 + 17 * chrColumn + 20 * chrRow)
;~ sta drawMapTileAddr + 1

;~ lda #mapTileSkull
;~ jsr drawMapTile

;~ else

;~ jsr drawString
;~ bw screenAddr + 2 + 8 * chrColumn + 20 * chrRow
;~ equb colorWhite, end

;~ lda #(bonusSpecialShield and 15) + '0'
;~ jsr drawChr

;~ jsr drawString
;~ bw screenAddr + 2 + 10 * chrColumn + 20 * chrRow
;~ equs colorYellow, "SHIELDS", end

;~ lda #lo(screenAddr + 18 * chrColumn + 20 * chrRow)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 18 * chrColumn + 20 * chrRow)
;~ sta drawMapTileAddr + 1

;~ lda #mapTileSkull
;~ jsr drawMapTile

;~ endif

;~ .drawBonusScreenSpecialActiveExit

;~ lda #sfxMusicSpecial			; play special bonus music
;~ jsr playSound

;~ lda #animateLadybugBonusSpecial		; setup ladybug animation
;~ jmp drawBonusScreenAnimationSetup



;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; extra bonus text, play extra bonus music
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusScreenExtra

;~ lda bonusExtraActive			; if extra bonus active
;~ beq drawBonusScreenDiamond

;~ jsr drawString
;~ bw screenAddr + 2 + 7 * chrColumn + 18 * chrRow
;~ equs colorMagenta, "YOU WIN ", colorWhite, end

;~ lda #(bonusExtraLives and 15) + '0'
;~ jsr drawChr

;~ if (bonusExtraLives and 15) = 1

;~ jsr drawString
;~ bw screenAddr + 2 + 8 + 4 * chrColumn + 20 * chrRow
;~ equs colorYellow, "EXTRA LADY BUG", end

;~ else

;~ jsr drawString
;~ bw screenAddr + 2 + 4 * chrColumn + 20 * chrRow
;~ equs colorYellow, "EXTRA LADY BUGS", end

;~ endif

;~ lda #sfxMusicExtra			; play extra bonus music
;~ jsr playSound

;~ lda #animateLadybugBonusExtra		; setup ladybug animation
;~ jmp drawBonusScreenAnimationSetup

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; diamond bonus text, play extra bonus music
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusScreenDiamond

;~ lda bonusDiamondActive			; if diamond bonus active
;~ bne drawBonusScreenDiamondGraphics
;~ jmp drawBonusScreenExit

;~ .drawBonusScreenDiamondGraphics

;~ lda #lo(screenAddr + 8 * chrRow + 8 * chrColumn + 8)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 8 * chrRow + 8 * chrColumn + 8)
;~ sta drawMapTileAddr + 1

;~ ldx #extraTileDiamond

;~ .drawBonusScreenDiamondGraphicsLoop1

;~ txa
;~ jsr drawExtraTile			; draw tile from extra set

;~ inx
;~ cpx #extraTileDiamond + 6
;~ bne drawBonusScreenDiamondGraphicsLoop1

;~ lda #lo(screenAddr + 9 * chrRow + 8 * chrColumn + 8)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 9 * chrRow + 8 * chrColumn + 8)
;~ sta drawMapTileAddr + 1

;~ .drawBonusScreenDiamondGraphicsLoop2

;~ txa
;~ jsr drawExtraTile			; draw tile from extra set

;~ inx
;~ cpx #extraTileDiamond + 12
;~ bne drawBonusScreenDiamondGraphicsLoop2

;~ lda #lo(screenAddr + 10 * chrRow + 9 * chrColumn + 8)
;~ sta drawMapTileAddr
;~ lda #hi(screenAddr + 10 * chrRow + 9 * chrColumn + 8)
;~ sta drawMapTileAddr + 1

;~ .drawBonusScreenDiamondGraphicsLoop3

;~ txa
;~ jsr drawExtraTile			; draw tile from extra set

;~ inx
;~ cpx #extraTileDiamond + 16
;~ bne drawBonusScreenDiamondGraphicsLoop3

;~ jsr drawString
;~ bw screenAddr + 2 + 5 * chrColumn + 18 * chrRow
;~ equs colorYellow, "DIAMOND BONUS", end

;~ jsr drawString
;~ bw screenAddr + 2 + 2 * chrColumn + 20 * chrRow
;~ equs colorMagenta, "YOU WIN ", colorWhite, end

;~ lda #bonusDiamondScore
;~ jsr drawDec
;~ lda #&00
;~ jsr drawDec
;~ lda #&00
;~ jsr drawDec
;~ lda #'0'
;~ jsr drawChr

;~ jsr drawString
;~ bw screenAddr + 2 + 18 * chrColumn + 20 * chrRow
;~ equs colorMagenta, "PTS", end

;~ lda #sfxMusicExtra			; play extra bonus music
;~ jsr playSound

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; setup diamond animation for ladybug
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ lda #animateLadybugBonusDiamond		; initialize a ladybug animation

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; setup diamond/special/extra animation for ladybug
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusScreenAnimationSetup

;~ jsr animateLadybugInitialize

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; wait for vsync interrupt and process
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusScreenWaitVsync			; repeat

;~ jsr waitNmi				; wait for nmi vblank interrupt

;~ jsr animateLadybug			; update ladybug direction and frame counter

;~ jsr redrawSprites			; draw ladybug

;~ jsr moveSprites				; move ladybug

;~ ;-------------------------------------------------------------------------------------------------------------------------------
;~ ; wait for timer1 interrupt and process
;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ jsr processSound			; process sound effects and music

;~ jsr redrawSprites			; draw ladybug

;~ jsr animationFrameUpdate		; update the animtion frame number

;~ jsr bonusColorUpdate			; update the bonus letters palette colors

;~ jsr drawScore				; draw score (1 digit per loop)

;~ lda pauseCounter			; until pause time expires
;~ bne drawBonusScreenWaitVsync

;~ ;-------------------------------------------------------------------------------------------------------------------------------

;~ .drawBonusScreenExit

;~ rts					; return



;-------------------------------------------------------------------------------------------------------------------------------
; draw congratulations text on specified row
;-------------------------------------------------------------------------------------------------------------------------------

.drawCongratulations

; todo

	rts

;~ clc					; setup screen row / column to print text
;~ lda #lo(3 * chrColumn + 2 + 16)
;~ adc screenRowLo, y
;~ sta drawCongratulationsText + 0
;~ lda #hi(3 * chrColumn + 2 + 16)
;~ adc screenRowHi, y
;~ sta drawCongratulationsText + 1

;~ jsr drawString				; draw the congratulations

;~ .drawCongratulationsText

;~ ;	equw dummy16
;~ equs colorRed, "CONGRATULATIONS!", end

;~ rts



;-------------------------------------------------------------------------------------------------------------------------------
; drawString					draw text string
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	screenAddr, data	format is
;						2 bytes screen address
;						text string terminated with end constant "HELLO",end
;-------------------------------------------------------------------------------------------------------------------------------
; exit			PC			returns to address following string terminator
;			A			destroyed
;			X			preserved
;			y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawString

	sty drawStringSaveY			; preserve register

	pla					; pop return address and add 1 (6502 quirk) to get address of text
	clc
	adc #1
	sta drawTextAddr + 0
	pla
	adc #0
	sta drawTextAddr + 1

	ldy #0					; get screen address (big endian)
	lda (drawTextAddr), y
	sta ppuAddr
	iny
	lda (drawTextAddr), y
	sta ppuAddr

	tya					; add 2 (y + 1) to drawTextAddr to point to the text string
	sec
	adc drawTextAddr + 0
	sta drawTextAddr + 0
	bcc drawStringText
	inc drawTextAddr + 1

.drawStringText

	jsr drawText				; draw the text until &ff byte string terminator

	ldy drawStringSaveY			; restore register

	lda drawTextAddr + 1			; push string terminator address (return address - 1 as the 6502 adds 1 to the popped address)
	pha
	lda drawTextAddr + 0
	pha

	rts					; return terminator address + 1 to continue



;-------------------------------------------------------------------------------------------------------------------------------
; drawText					draw text string terminanated by end constant
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	drawTextAddr		points to first character of string
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.drawText

	stx drawTextSaveX			; preserve register
	sty drawTextSaveY			; preserve register

	ldy #0					; start at first text chr

.drawTextLoop

	lda (drawTextAddr), y			; get chr from text string

	cmp #end				; if string terminator (end) found
	beq drawTextAdjustAddr			; then exit

	sta ppuData				; else draw chr

	iny					; point to next chr and repeat
	bne drawTextLoop

.drawTextAdjustAddr

	tya					; add text length to addr
	clc
	adc drawTextAddr
	sta drawTextAddr
	bcc drawTextExit
	inc drawTextAddr + 1

.drawTextExit

	ldx drawTextSaveX			; restore register
	ldy drawTextSaveY			; restore register

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------
; pixel mask values for chr colors
;-------------------------------------------------------------------------------------------------------------------------------

.drawTextChrColor

; todo - to be removed

	equb pixelsBlack			; black
	equb pixelsRed				; red
	equb pixelsGreen			; green
	equb pixelsYellow			; yellow
	equb pixelsBlue				; blue
	equb pixelsMagenta			; magenta
	equb pixelsCyan				; cyan
	equb pixelsWhite			; white
	equb pixelsMultiplier0			; multiplier0
	equb pixelsMultiplier1			; multiplier1
	equb pixelsSpecial0			; special0
	equb pixelsSpecial1			; special1
	equb pixelsExtra0			; extra0
	equb pixelsExtra1			; extra1
	equb pixelsSkull			; skull
	equb pixelsObject			; object



;-------------------------------------------------------------------------------------------------------------------------------
; drawTurnstile					move ladybug forward 2 extra steps
;						draw a vertical or horizontal turnstile if required
;
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	drawTurnstileAddr	screen address for top left corner of 3x3 turnstile block or high byte >= &80 for no draw
;			drawTurnstileDir	direction to draw turnstile, 0=vertical
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.drawTurnstile

	lda drawTurnstileAddr + 1		; if draw required
	bpl drawTurnstileCheckDir
	rts

;-------------------------------------------------------------------------------------------------------------------------------

.drawTurnstileCheckDir

;~ sta drawMapTileAddr + 1			; then set drawTileAddr
	lda drawTurnstileAddr
;~ sta drawMapTileAddr

	lda #&ff				; mark as done after this draw is complete
	sta drawTurnstileAddr + 1

	ldx #0					; advance ladybug forward an extra 2 steps
	jsr moveSpritesStep
	jsr moveSpritesStep

	lda drawTurnstileDir			; check direction and draw vertical or horizontal
	bne drawTurnstileHorizontal

;-------------------------------------------------------------------------------------------------------------------------------

.drawTurnstileVertical

	clc					; tile offset 1,0
;~ lda drawMapTileAddr
	adc #lo(chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrColumn)
;~ sta drawMapTileAddr + 1

;todo	lda #mapTileTurnstileU			; draw up tile
;	jsr drawMapTile

	clc					; tile offset 0,1
;~ lda drawMapTileAddr
	adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

	lda #mapTileBlank			; draw blank tile
;	jsr drawMapTile

	lda #mapTileTurnstileCV			; draw center vertical tile
;	jsr drawMapTile

	lda #mapTileBlank			; draw blank tile
;	jsr drawMapTile

	clc					; tile offset 1,2
;~ lda drawMapTileAddr
	adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

;todo	lda #mapTileTurnstileD			; draw down tile
	jmp drawMapTile				; and exit

;-------------------------------------------------------------------------------------------------------------------------------

.drawTurnstileHorizontal

	clc					; tile offset 1,0
;~ lda drawMapTileAddr
	adc #lo(chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrColumn)
;~ sta drawMapTileAddr + 1

	lda #mapTileBlank			; draw blank
;	jsr drawMapTile

	clc					; tile offset 0,1
;~ lda drawMapTileAddr
	adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

;todo	lda #mapTileTurnstileL			; draw left tile
;	jsr drawMapTile

	lda #mapTileTurnstileCH			; draw center horizontal tile
;	jsr drawMapTile

;todo	lda #mapTileTurnstileR			; draw right tile
;	jsr drawMapTile

	clc					; tile offset 1,2
;~ lda drawMapTileAddr
	adc #lo(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr
;~ lda drawMapTileAddr + 1
	adc #hi(chrRow - 2 * chrColumn)
;~ sta drawMapTileAddr + 1

	lda #mapTileBlank			; draw blank tile
	jmp drawMapTile				; and exit



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
