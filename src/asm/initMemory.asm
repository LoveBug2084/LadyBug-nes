


;-------------------------------------------------------------------------------------------------------------------------------
; initMemory - run once at nes reset to initialize memory to sensible values
;-------------------------------------------------------------------------------------------------------------------------------

	print "----------------------------------------------------"
	print " initMemory.asm "
	print "----------------------------------------------------"
	print



;-------------------------------------------------------------------------------------------------------------------------------
; initial variable values
;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryVar
	skip 0

	copyblock pageZero, endOfInitializedVariables, initMemoryVar
	org initMemoryVar + endOfInitializedVariables

;-------------------------------------------------------------------------------------------------------------------------------
; initial high score table
;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryHighScoreTable

	equb 00,45,00				; 45000
	equs "UNIVERSALh#"

	equb 00,40,00				; 40000
	equs "ASTEROIDS #"

	equb 00,35,00				; 35000
	equs "CENTIPEDE #"

	equb 00,30,00				; 30000
	equs "GALAXIAN  #"

	equb 00,25,00				; 25000
	equs "DEFENDER  #"

	equb 00,20,00				; 20000
	equs "ROBOTRON  #"

	equb 00,15,00				; 15000
	equs "SCRAMBLE  #"

	equb 00,10,00				; 10000
	equs "GAUNTLET  #"

.initMemoryHighScoreTableEnd

;-------------------------------------------------------------------------------------------------------------------------------
; initMemory					; warm boot just copy variables, do not initialize randomSeed or high score table
;						; cold boot initialize everything
;-------------------------------------------------------------------------------------------------------------------------------

.initMemory					; copy the initial values to page zero veriables

	lda warmBoot + 0			; if warmboot detected
	cmp #<magicNumber
	bne coldBoot

	lda warmBoot + 1
	cmp #>magicNumber
	bne coldBoot

	ldx #endOfInitializedVariables - 3	; then initialize variables only

;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryCopy

	lda initMemoryVar, x
	sta pageZero, x

	dex
	bpl initMemoryCopy

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

.coldBoot					; cold boot, initialize high score table, randomSeed and variables

	ldx #initMemoryHighScoreTableEnd - initMemoryHighScoreTable - 1

.coldBootLoop

	lda initMemoryHighScoreTable, x
	sta highScoreTable, x

	dex
	bpl coldBootLoop

	ldx #endOfInitializedVariables - 1
	jmp initMemoryCopy



;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print

