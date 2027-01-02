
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

	copyblock pageZero, zpInitializeEnd, initMemoryVar
	org initMemoryVar + zpInitializeEnd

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

	ldx #0					; index to zero page and rom

	ldy #zpInitializeEnd			; set total to all for cold boot

	lda warmBoot + 0			; but if warmboot detected
	cmp #<magicNumber
	bne initMemoryCopy

	lda warmBoot + 1
	cmp #>magicNumber
	bne initMemoryCopy

	ldy #zpInitializeEnd - 2		; then copy all but the last 2 bytes (randomSeed)

;-------------------------------------------------------------------------------------------------------------------------------

.initMemoryCopy

	lda initMemoryVar, x			; copy data from rom to zero page
	sta pageZero, x
	inx

	dey
	bne initMemoryCopy

	rts					; return

;-------------------------------------------------------------------------------------------------------------------------------

	print
	print
	print

