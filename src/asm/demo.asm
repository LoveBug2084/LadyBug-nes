
;-------------------------------------------------------------------------------------------------------------------------------
; demo
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " demo.asm"
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; demo						move ladybug for demo mode
;						avoid skulls
;						turn towards dots/hearts/letters
;						23% chance turning towards an empty path
;-------------------------------------------------------------------------------------------------------------------------------

.demoDirBits					; used to simulate key presses, convert demo direction 0-3 to key bit

	equb joyUp, joyDown, joyLeft, joyRight

.demoMapDir

	equb 2, 94, 46, 50			; tileMap 2 tile offset from top left corner of 5x5 square for up, down, left, right

;~ .demoDirAvoidX

	;~ equb 0, 0, -demoCollisionRange, demoCollisionRange

;~ .demoDirAvoidY

	;~ equb -demoCollisionRange, demoCollisionRange, 0, 0

;-------------------------------------------------------------------------------------------------------------------------------

.demo

	lda demoMode				; if demo mode is enabled
	;~ bne demoAvoidEnemy
	bne demoCheckGrid

	rts

;-------------------------------------------------------------------------------------------------------------------------------

;~ .demoAvoidEnemy

	;~ lda #&ff				; set avoid direction as invalid
	;~ sta demoDirAvoid

	;~ inc demoEnemyIndex			; select next enemy
	;~ lda demoEnemyIndex
	;~ and #3
	;~ tax

	;~ lda spritesDir + 1, x			; if the enemy is blanked or not moving then skip it
	;~ and #spriteBlanking + moveStop
	;~ bne demoCheckGrid

	;~ ldy demoDir				; get current demo direction

	;~ lda demoDirAvoidX, y
	;~ clc
	;~ adc spritesX + 0, x			; calculate abs(ladybugX + demoDirAvoidX(y) - enemyX)
	;~ sec
	;~ sbc spritesX + 1
	;~ bcs demoAvoidEnemyX
	;~ eor #&ff
	;~ adc #1					; (carry is clear here so no need for clc)

;~ .demoAvoidEnemyX

	;~ sta moveSpritesDistanceX		; save x distance

	;~ lda demoDirAvoidY, y
	;~ clc
	;~ adc spritesY + 0, x			; calculate abs(ladybugY + demoDirAvoidY(y) - enemyY)
	;~ sec
	;~ sbc spritesY + 1
	;~ bcs demoAvoidEnemyY
	;~ eor #&ff
	;~ adc #1					; (carry is clear here so no need for clc)

;~ .demoAvoidEnemyY

	;~ sta moveSpritesDistanceY		; save Y distance

	;~ clc
	;~ adc moveSpritesDistanceX		; add X and Y distance
	;~ cmp #demoCollisionRange			; if combined distance is less than demoCollisionRange
	;~ bcs demoCheckGrid

	;~ lda demoDir				; save current direction to avoid
	;~ sta demoDirAvoid

	;~ sec					; set demoMapAddr to tileMapAddr - 24 to be able to search a 5x5 square for tiles
	;~ lda tileMapAddr + 0
	;~ sbc #24
	;~ sta demoMapAddr + 0
	;~ lda tileMapAddr + 1
	;~ sbc #0
	;~ sta demoMapAddr + 1

	;~ jmp demoRandomDirSkull			; and go choose a random direction

;-------------------------------------------------------------------------------------------------------------------------------

.demoCheckGrid

	lda ladybugUpdateGridX			; if ladybug is off grid then use current demo direction and return
	ora ladybugUpdateGridY
	bne demoSetDir

	sec					; set demoMapAddr to tileMapAddr - 24 to be able to search a 5x5 square for tiles
	lda tileMapAddr + 0
	sbc #24
	sta demoMapAddr + 0
	lda tileMapAddr + 1
	sbc #0
	sta demoMapAddr + 1

.demoCheckSides

	bit vsyncCounter			; choose to test side1/side2 or reversed side2/side1
	bmi demoCheckSidesReversed

	jsr demoCheckSide1			; check side 1 for tile
	bcs demoSetDir

	jsr demoCheckSide2			; check side 2 for tile
	bcs demoSetDir

	bcc demoCheckFront			; check front for tile

.demoCheckSidesReversed

	jsr demoCheckSide2			; check side 2 for tile
	bcs demoSetDir

	jsr demoCheckSide1			; check side 1 for tile
	bcs demoSetDir

.demoCheckFront

	ldx demoDir				; get current demo direction

	jsr ladybugUpdateCheckPath		; if 1 tile in front of ladybug is a wall
	beq demoRandomDir			; then choose a random direction (180's disabled unless in the center box)

	jsr demoCheckTileEdible			; check 2 tiles in front for dot/heart/letters
	bcs demoSetDir				; if tile found then continue going forward

.demoCheckSkull

	jsr demoCheckTileSkull			; if 2 tiles in front of ladybug is a skull
	beq demoRandomDirSkull			; then choose random direction (with 180's enabled)

.demoSetDir

	lda playerInput				; remove all inputs except select and combine with demo direction
	and #joySelect
	ldx demoDir
	ora demoDirBits, x
	sta playerInput

.demoExit

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

.demoCheckSide1

	lda demoDir				; get current demo direction

	eor #%10				; check side 1 of ladybug
	tax

	jsr ladybugUpdateCheckPath		; if 1 tile to the side is a solid wall
	beq demoCheckSideFalse			; then return false

	jsr demoCheckTileEdible			; check 2 tiles to the side for dot/heart/letters
	bcc demoCheckSideFalse			; then return false

	stx demoDir				; tile found so set turn direction
	rts					; return true

.demoCheckSideFalse

	clc					; return false
	rts

.demoCheckSide2

	lda demoDir				; get current demo direction

	eor #%11				; check side 2 of ladybug
	tax

	jsr ladybugUpdateCheckPath		; if 1 tile to the side is a solid wall
	beq demoCheckSideFalse			; then return false

	jsr demoCheckTileEdible			; check 2 tiles to the side for dot/heart/letters
	bcc demoCheckSideFalse			; then return false

	stx demoDir				; tile found so set turn direction
	rts					; return true

.demoRandomDir

	lda spritesX + 0			; if ladybug is in the center box
	cmp #centerBoxX
	bne demoRandomDirLoop
	lda spritesY + 0
	cmp #centerBoxY
	bne demoRandomDirLoop

	ldx #moveUp
	stx demoDir
	beq demoCheckSkull			; beq used as branch always

.demoRandomDirLoop

	jsr random				; pick a random direction that is not a solid wall
	and #%11

	cmp demoDir				; handle not picking 180 direction
	beq demoRandomDirLoop
	eor #1

	tax
	jsr ladybugUpdateCheckPath
	beq demoRandomDirLoop

	stx demoDir				; set chosen random direction
	jmp demoCheckSkull			; and check there is no skull in this direction

.demoRandomDirSkull

	jsr random				; pick a random direction
	and #%11

	;~ cmp demoDirAvoid			; if its the direction to avoid
	;~ beq demoRandomDirSkullAll		; then pick a random direction including the 180

	eor #1					; if its not 180 from the current direction
	cmp demoDir
	bne demoRandomDirSkullCheck		; then check its not a solid wall and use it

.demoRandomDirSkullAll

	jsr random				; otherwise pick another random all directions including the 180
	and #%11

.demoRandomDirSkullCheck

	eor #1
	tax
	jsr ladybugUpdateCheckPath
	beq demoRandomDirSkull

	stx demoDir				; set chosen random direction
	jmp demoCheckSkull			; and check there is no skull in this direction


;-------------------------------------------------------------------------------------------------------------------------------
; demoCheckTileSkull				check for skull tile in 2 tiles from ladybug position at supplied direction
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	X			direction 0-3
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			Z			= set (skull found), cleared (not found)
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------

.demoCheckTileSkull

	ldy demoMapDir, x			; set index to 2 tiles from ladybug
	lda (demoMapAddr), y			; check for skull tile and return with result
	cmp #mapTileSkull

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; demoCheckTileEdible				check for edible tiles 2 tiles from ladybug at supplied direction
;						returns carry set if found, clear if not found
;						also 23% chance of returning carry set if no tile found
;						(to add a bit of random walking to the mix)
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	X			direction 0-3
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			preserved
;			Y			preserved
;			C			set found, clear not found
;-------------------------------------------------------------------------------------------------------------------------------
; workspace		none
;-------------------------------------------------------------------------------------------------------------------------------

.demoCheckTileEdible

	ldy demoMapDir, x			; set index to 2 tiles from ladybug
	lda (demoMapAddr), y			; get tile

	cmp #mapTileBlank			; if its a blank tile then choose a 23% chance of exiting with true else exit with false
	beq demoCheckTileEdibleRandom

	cmp #mapTileSkull			; if its a skull tile then exit with false
	beq demoCheckTileEdibleFalse

.demoCheckTileEdibleTrue			; its neither a blank or a skull so it must be a dot/heart/letter so exit with true

	sec
	rts

.demoCheckTileEdibleFalse

	clc
	rts

.demoCheckTileEdibleRandom

	jsr random
	cmp #255-(0.23 * 256)
	rts

;-------------------------------------------------------------------------------------------------------------------------------

; extended 5x5 box offset dm demoMapAddr = tm tileMapAddr - 24
; --------------------------
; | dm |    | 02 |    |    |
; --------------------------
; |    | tm | 01 |    |    |
; --------------------------
; | 46 | 23 | LB | 25 | 50 |
; --------------------------
; |    |    | 47 |    |    |
; --------------------------
; |    |    | 94 |    |    |
; --------------------------



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
