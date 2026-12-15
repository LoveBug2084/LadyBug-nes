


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
; cnrom						select character rom bank and prevent bus conflict
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	A			animation frame number 0,1,2,3 which is converted to 0,1,2,1 bank number
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			preserved
;			X			destroyed
;			Y			preserved
;-------------------------------------------------------------------------------------------------------------------------------

.cnromTable

	equb 0,1,2,1

;-------------------------------------------------------------------------------------------------------------------------------

.cnrom

	tax					; get bank number from table
	lda cnromTable, x			; get animation frame 0,1,2,1 from table

	sta cnromTable, x			; store bank number (prevents bus conflict)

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
; inputScan					check up down left right start and esc keys
;						combine with joystickInput so either keyboard or joystick can control the game
;-------------------------------------------------------------------------------------------------------------------------------
; entry parameters	none
;-------------------------------------------------------------------------------------------------------------------------------
; exit			A			destroyed
;			X			destroyed
;			Y			destroyed
;			playerInput		bit 0=start 1=left 2=down 3=up 4=right 5=esc
;-------------------------------------------------------------------------------------------------------------------------------

.inputScan

	lda #0
	sta playerInput

	rts


;	lda #%01111111				; set port A bit 7 as input (from keyboard output)
;	sta via1PortDdrA

;	lda #sbKeyboard + sbLow			; keyboard output -enable low (connect keyboard output to port A bit 7)
;	sta via1PortB

;	lda #0					; clear player input flags
;	sta playerInput

;	lda #keyEsc				; read esc key into playerInput bits
;	jsr readKey

;	ldx #3					; read 4 user defined movement keys

.inputScanLoop					; repeat

;	inx					; change order from 3 2 1 0 to 0 3 2 1 so that key input order matches joystick order
;	txa
;	and #3
;	tay
;	dex

;	lda optionKeys, y			; read user defined key matrix code from optionKeys

;	jsr readKey				; read key into playerInput bits

;	dex					; until all 4 keys are read in
;	bpl inputScanLoop

;	lda #keyReturn				; read start key (return) into playerInput bits
;	jsr readKey

;	lda #sbKeyboard + sbHigh		; slow bus keyboard -enable high (disconnect keyboard output)
;	sta via1PortB

;	lda #%11111111				; set port A all bits output
;	sta via1PortDdrA

;	rts



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print
