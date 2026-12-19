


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
;			Y			destroyed
;			playerInput		bits 7 a, 6 b, 5 select, 4 start, 3 up, 2 down, 1 left, 0 right
;-------------------------------------------------------------------------------------------------------------------------------

.readJoypad

	ldx #9					; strobe high
	sta joypad1

	dex					; strobe low
	sta joypad1

.readJoypadLoop

	lda joypad1				; shift bit in from joypad

	lsr a					; and shift it out to playerInput
	rol playerInput
	
	dex					; repeat this until all 8 bits are shifted in
	bpl readJoypadLoop

	rts



;-------------------------------------------------------------------------------------------------------------------------------
; testSprites					place all enemy sprites on screen to check animation
;
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A
;			X
;			Y
;-------------------------------------------------------------------------------------------------------------------------------

.testSprites

	ldy #16 - 1				; start at y pos = 16

.testSpritesLoop

	jsr random				; pick a random sprite 0-35
	cmp #36
	bcs testSpritesLoop

	asl a
	asl a

	pha

	tya
	sta spriteTable + 0, x			; sprite y position
	sta spriteTable + 4, x
	clc
	adc #8
	sta spriteTable + 8, x
	sta spriteTable + 12, x

	pla

	sta spriteTable + 1, x			; sprite tile index
	clc
	adc #1
	sta spriteTable + 5, x
	clc
	adc #1
	sta spriteTable + 9, x
	clc
	adc #1
	sta spriteTable + 13, x

	jsr random				; sprite attributes
	and #3
	sta spriteTable + 2, x
	sta spriteTable + 6, x
	sta spriteTable + 10, x
	sta spriteTable + 14, x

	lda #16					; sprite x position
	sta spriteTable + 3, x
	sta spriteTable + 11, x
	lda #24
	sta spriteTable + 7, x
	sta spriteTable + 15, x

	txa
	clc
	adc #16
	tax

	tya
	clc
	adc #16
	tay

	cpy #13 * 16 - 1
	bcc testSpritesLoop

	rts




	lda #0					; start with the first sprite




;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
