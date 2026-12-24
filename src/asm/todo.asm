;-------------------------------------------------------------------------------------------------------------------------------
; eraseSprite					erase the sprite block of 10x14 pixels on screen
;						redraw tile at the tail end of sprite from tile map (redraw background)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	X			sprite number (index into spritesErase table containing x, y, dir information)
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.eraseSpriteTileX

	equb 7, 7, 14, 0			; x offset for tile behind sprite

.eraseSpriteTileY

	equb 14, 0, 7, 7			; y offset for tile behind sprite

;-------------------------------------------------------------------------------------------------------------------------------

.eraseSprite

	stx eraseSpriteSaveX			; preserve registers
	sty eraseSpriteSaveY

	lda spritesEraseX, x			; erase 10x14 pixel area at sprite coordinates
	sta drawSpriteX
	lda spritesEraseY, x
	sta drawSpriteY
	jsr eraseBlock

	ldx eraseSpriteSaveX			; get saved sprite index

	lda spritesEraseDir, x			; if sprite was moving
	and #moveStop
	bne eraseSpriteExit

	lda spritesEraseDir, x			; get direction it was moving
	and #3
	tay

	lda spritesEraseX, x			; calculate the x offset of the tile behind the sprite
	clc
	adc eraseSpriteTileX, y
	sta spriteToAddrX

	lda spritesEraseY, x			; calculate the y offset of the tile behind the sprite
	clc
	adc eraseSpriteTileY, y
	sta spriteToAddrY

	jsr spriteToAddr			; get screenAddr and tileMapAddr for tile behind the sprite

	ldy #0					; get tile from map and if its not a blank tile
	lda (tileMapAddr), y
	cmp #mapTileBlank
	beq eraseSpriteAdjustAddress

;	jsr drawMapTile				; then redraw it on screen
	jmp eraseSpriteCheckLeft

.eraseSpriteAdjustAddress

	lda #chrColumn				; else just advance the screen address without drawing the tile
;	jsr drawMapTileAddrAdvance

;-------------------------------------------------------------------------------------------------------------------------------

.eraseSpriteCheckLeft

	lda spritesEraseDir, x			; if sprite was moving left
	and #3
	cmp #moveLeft
	bne eraseSpriteCheckUp

	ldy #1					; then check the next tile to the right
	lda (tileMapAddr), y

	bmi eraseSpriteExit			; if its a maze tile then return

	cmp #objectTileIndex			; if its not an object then then return
	bcc eraseSpriteExit

;	jsr drawMapTile				; else draw the object tile to prevent cropping a column on objects caused by the previous tile draw

.eraseSpriteExit

	ldy eraseSpriteSaveY			; restore registers
	ldx eraseSpriteSaveX

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

.eraseSpriteCheckUp

	lda spritesEraseDir, x			; if sprite was moving up
	and #3
	cmp #moveUp
	bne eraseSpriteExit

	lda spritesEraseY, x			; and if sprite isnt on the bottom row
	cmp #20 * 8
	bcs eraseSpriteExit

	ldy #23					; then check tile below
	lda (tileMapAddr), y

	bmi eraseSpriteExit			; if its a maze tile then return

	cmp #objectTileIndex			; if its an object tile
	bcc eraseSpriteExit

	;~ lda drawMapTileAddr			; adjust screen address to 1 tile below
	adc #lo(chrRow - chrColumn - 1)		; (carry is set here so use value - 1)
	;~ sta drawMapTileAddr
	;~ lda drawMapTileAddr + 1
	adc #hi(chrRow - chrColumn - 1)
	;~ sta drawMapTileAddr + 1

	;~ lda (tileMapAddr), y			; draw tile to prevent cropping the top of the object tile
	;~ jsr drawMapTile

	jmp eraseSpriteExit			; restore registers and return



;-------------------------------------------------------------------------------------------------------------------------------
; eraseBlock					erase a 10x14 block of pixels
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	spriteX			sprite coordinates for erasure
;			spriteY
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;-------------------------------------------------------------------------------------------------------------------------------

.eraseBlock

; todo - this will be deleted
	rts

	;~ jsr spriteToScreen			; convert sprite xy to screen address

	;~ lda drawSpriteY				; setup screen address
	;~ and #7
	;~ ora drawSpriteScreenAddr
	;~ sta drawSpriteScreenAddr
	;~ sta eraseBlockWrite + 1
	;~ lda drawSpriteScreenAddr + 1
	;~ sta eraseBlockWrite + 2

	;~ lda #spriteTileBytes			; store total number of bytes in sprite
	;~ sta eraseBlockBytes

;~ .eraseBlockColumn

	;~ ldy #spriteTileHeight			; y = sprite height for this pixel column

	;~ lda drawSpriteScreenAddr		; x = 7 - row adjust counter
	;~ and #7
	;~ eor #7
	;~ tax

	;~ lda #pixelsBlack			; fill byte = black

;~ .eraseBlockWrite				; repeat

;~ ;	sta dummy16				; write to screen (address previously setup)

	;~ dec eraseBlockBytes			; if all bytes written then return
	;~ beq eraseBlockExit

	;~ inc eraseBlockWrite + 1			; inc screen write address
	;~ bne eraseBlockNext
	;~ inc eraseBlockWrite + 2

;~ .eraseBlockNext

	;~ dex					; check if we need to adjust for next row
	;~ bpl eraseBlockContinue

	;~ clc					; adjust write address to next row
	;~ lda #lo(chrRow - 8)
	;~ adc eraseBlockWrite + 1
	;~ sta eraseBlockWrite + 1
	;~ lda #hi(chrRow - 8)
	;~ adc eraseBlockWrite + 2
	;~ sta eraseBlockWrite + 2

	;~ ldx #7					; reset row adjust counter

	;~ lda #pixelsBlack			; reload A with black

;~ .eraseBlockContinue

	;~ dey					; until column done
	;~ bne eraseBlockWrite

	;~ clc					; adjust write address to next column
	;~ lda drawSpriteScreenAddr
	;~ adc #8
	;~ sta drawSpriteScreenAddr
	;~ sta eraseBlockWrite + 1
	;~ lda drawSpriteScreenAddr + 1
	;~ adc #0
	;~ sta drawSpriteScreenAddr + 1
	;~ sta eraseBlockWrite + 2

	;~ bne eraseBlockColumn			; and do it again (bne used as branch always, high byte of addr is never 0)

;~ .eraseBlockExit

	;~ rts					; return



