


;-------------------------------------------------------------------------------------------------------------------------------
; test code - temporary code
;-------------------------------------------------------------------------------------------------------------------------------

.testCode

	lda #&20				; display a random block of 23 x 23 tiles
	sta ppuAddr
	lda #&40
	sta ppuAddr
	
.testCodeRow

	ldy #23

.testCodeColumn

	ldx #23
	
.testCodeRandom

	jsr random
	sta ppuData

	dex
	bne testCodeRandom
	
	ldx #9

.testCodeSkip

	lda ppuData

	dex
	bne testCodeSkip
	
	dey
	bne testCodeColumn

	rts



