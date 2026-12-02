


;-------------------------------------------------------------------------------------------------------------------------------
; test code - temporary code - fill tileMap with random numbers
;-------------------------------------------------------------------------------------------------------------------------------

.testCode

	ldx #0
	
.testCodeLoop

	;~ jsr random
	;~ sta tileMap, x
	;~ jsr random
	;~ sta tileMap + &100, x
	;~ jsr random
	;~ sta tileMap + &111, x
	
	;~ inx
	;~ bne testCodeLoop

	;~ rts

	lda map1, x
	sta tileMap, x
	lda map1 + &100, x
	sta tileMap + &100, x
	lda map1 + &111, x
	sta tileMap + &111, x
	
	inx
	bne testCodeLoop
	
	rts
